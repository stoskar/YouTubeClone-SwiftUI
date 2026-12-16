//
//  ShortsViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

@Observable
final class ShortsViewModel {
    private(set) var shorts: [Short] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var likedShortIDs: Set<String> = []
    private(set) var dislikedShortIDs: Set<String> = []
    private(set) var subscribedHandles: Set<String> = []

    private let startShortID: String?
    private let videoService: VideoService

    init(startShortID: String? = nil, videoService: VideoService = MockVideoService()) {
        self.startShortID = startShortID
        self.videoService = videoService
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let loaded = try await videoService.fetchShorts()
            shorts = startingAtSelectedShort(loaded)
            errorMessage = nil
        } catch {
            errorMessage = "Could not load shorts: \(error.localizedDescription)"
        }
    }

    // MARK: - State the View reads

    func isLiked(_ short: Short) -> Bool {
        likedShortIDs.contains(short.id)
    }

    func isDisliked(_ short: Short) -> Bool {
        dislikedShortIDs.contains(short.id)
    }

    func isSubscribed(_ short: Short) -> Bool {
        subscribedHandles.contains(short.channelHandle)
    }

    /// Ready-to-show text, e.g. "24K". In MVVM the ViewModel formats; the View just displays.
    func likeText(for short: Short) -> String {
        compact(short.likeCount + (isLiked(short) ? 1 : 0))
    }

    func commentText(for short: Short) -> String {
        compact(short.commentCount)
    }

    // MARK: - Actions the View sends

    func toggleLike(_ short: Short) {
        if isLiked(short) {
            likedShortIDs.remove(short.id)
        } else {
            likedShortIDs.insert(short.id)
            dislikedShortIDs.remove(short.id)
        }
    }

    func toggleDislike(_ short: Short) {
        if isDisliked(short) {
            dislikedShortIDs.remove(short.id)
        } else {
            dislikedShortIDs.insert(short.id)
            likedShortIDs.remove(short.id)
        }
    }

    func toggleSubscribe(_ short: Short) {
        if isSubscribed(short) {
            subscribedHandles.remove(short.channelHandle)
        } else {
            subscribedHandles.insert(short.channelHandle)
        }
    }

    // MARK: - Helpers

    /// Rotates the list so the short tapped on Home plays first.
    private func startingAtSelectedShort(_ shorts: [Short]) -> [Short] {
        guard let startShortID,
              let index = shorts.firstIndex(where: { $0.id == startShortID }) else {
            return shorts
        }
        return Array(shorts[index...] + shorts[..<index])
    }

    private func compact(_ number: Int) -> String {
        number.formatted(.number.notation(.compactName))
    }
}
