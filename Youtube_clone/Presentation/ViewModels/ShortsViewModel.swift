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
    private(set) var reactions: [String: ShortReaction] = [:]
    private(set) var subscribedHandles: Set<String> = []

    private let startShortID: String?
    private let fetchShorts: FetchShortsUseCase

    init(startShortID: String?, fetchShorts: FetchShortsUseCase) {
        self.startShortID = startShortID
        self.fetchShorts = fetchShorts
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            shorts = try await fetchShorts.execute(startingAt: startShortID)
            errorMessage = nil
        } catch {
            errorMessage = "Could not load shorts: \(error.localizedDescription)"
        }
    }

    // MARK: - State the View reads

    func isLiked(_ short: Short) -> Bool {
        reaction(for: short) == .liked
    }

    func isDisliked(_ short: Short) -> Bool {
        reaction(for: short) == .disliked
    }

    func isSubscribed(_ short: Short) -> Bool {
        subscribedHandles.contains(short.channelHandle)
    }

    /// Formatting for display is a Presentation job, so it stays here, not in the Domain.
    func likeText(for short: Short) -> String {
        compact(short.likeCount + (isLiked(short) ? 1 : 0))
    }

    func commentText(for short: Short) -> String {
        compact(short.commentCount)
    }

    // MARK: - Actions the View sends

    func toggleLike(_ short: Short) {
        reactions[short.id] = reaction(for: short).togglingLike()
    }

    func toggleDislike(_ short: Short) {
        reactions[short.id] = reaction(for: short).togglingDislike()
    }

    func toggleSubscribe(_ short: Short) {
        if isSubscribed(short) {
            subscribedHandles.remove(short.channelHandle)
        } else {
            subscribedHandles.insert(short.channelHandle)
        }
    }

    // MARK: - Helpers

    private func reaction(for short: Short) -> ShortReaction {
        reactions[short.id] ?? .none
    }

    private func compact(_ number: Int) -> String {
        number.formatted(.number.notation(.compactName))
    }
}
