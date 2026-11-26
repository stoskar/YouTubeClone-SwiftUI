//
//  ShortsController.swift
//  Youtube_clone
//
//  Created by sachin on 23/11/26.
//

import Foundation
import Observation

@Observable
final class ShortsController {
    private(set) var shorts: [Short] = []
    private(set) var errorMessage: String?
    private(set) var likedShortIDs: Set<String> = []
    private(set) var dislikedShortIDs: Set<String> = []
    private(set) var subscribedHandles: Set<String> = []
    let startShortID: String?

    init(startShortID: String? = nil) {
        self.startShortID = startShortID
    }

    func isLiked(_ short: Short) -> Bool {
        likedShortIDs.contains(short.id)
    }

    func isDisliked(_ short: Short) -> Bool {
        dislikedShortIDs.contains(short.id)
    }

    func isSubscribed(_ short: Short) -> Bool {
        subscribedHandles.contains(short.channelHandle)
    }

    func likeCount(for short: Short) -> Int {
        short.likeCount + (isLiked(short) ? 1 : 0)
    }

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

    func loadShorts() {
        guard let url = Bundle.main.url(forResource: "shorts", withExtension: "json") else {
            errorMessage = "shorts.json not found in the app bundle"
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let loaded = try JSONDecoder().decode([Short].self, from: data)
            shorts = startingAtSelectedShort(loaded)
            errorMessage = nil
        } catch {
            errorMessage = "Could not load shorts: \(error.localizedDescription)"
        }
    }

    private func startingAtSelectedShort(_ shorts: [Short]) -> [Short] {
        guard let startShortID,
              let index = shorts.firstIndex(where: { $0.id == startShortID }) else {
            return shorts
        }
        return Array(shorts[index...] + shorts[..<index])
    }
}
