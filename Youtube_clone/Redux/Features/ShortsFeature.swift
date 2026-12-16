//
//  ShortsFeature.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

// MARK: - State

struct ShortsState {
    var shorts: [Short] = []
    var isLoading = false
    var errorMessage: String?
    /// Set when a short is tapped on Home, so the feed starts there.
    var startShortID: String?
    var likedShortIDs: Set<String> = []
    var dislikedShortIDs: Set<String> = []
    var subscribedHandles: Set<String> = []

    // MARK: Selectors

    /// The feed in play order: rotated so the tapped short comes first.
    var orderedShorts: [Short] {
        guard let startShortID,
              let index = shorts.firstIndex(where: { $0.id == startShortID }) else {
            return shorts
        }
        return Array(shorts[index...] + shorts[..<index])
    }

    func isLiked(_ short: Short) -> Bool { likedShortIDs.contains(short.id) }
    func isDisliked(_ short: Short) -> Bool { dislikedShortIDs.contains(short.id) }
    func isSubscribed(_ short: Short) -> Bool { subscribedHandles.contains(short.channelHandle) }

    func likeText(for short: Short) -> String {
        (short.likeCount + (isLiked(short) ? 1 : 0)).formatted(.number.notation(.compactName))
    }

    func commentText(for short: Short) -> String {
        short.commentCount.formatted(.number.notation(.compactName))
    }
}

// MARK: - Actions

enum ShortsAction {
    case onAppear
    case shortsLoaded(Result<[Short], Error>)
    case likeTapped(Short)
    case dislikeTapped(Short)
    case subscribeTapped(Short)
}

// MARK: - Reducer

func shortsReducer(state: inout ShortsState, action: ShortsAction, environment: AppEnvironment) -> Effect<ShortsAction> {
    switch action {
    case .onAppear:
        guard state.shorts.isEmpty else { return .none }
        state.isLoading = true
        return .run {
            do {
                return try await .shortsLoaded(.success(environment.videoService.fetchShorts()))
            } catch {
                return .shortsLoaded(.failure(error))
            }
        }

    case .shortsLoaded(.success(let shorts)):
        state.isLoading = false
        state.shorts = shorts
        state.errorMessage = nil
        return .none

    case .shortsLoaded(.failure(let error)):
        state.isLoading = false
        state.errorMessage = "Could not load shorts: \(error.localizedDescription)"
        return .none

    case .likeTapped(let short):
        if state.likedShortIDs.contains(short.id) {
            state.likedShortIDs.remove(short.id)
        } else {
            state.likedShortIDs.insert(short.id)
            state.dislikedShortIDs.remove(short.id)
        }
        return .none

    case .dislikeTapped(let short):
        if state.dislikedShortIDs.contains(short.id) {
            state.dislikedShortIDs.remove(short.id)
        } else {
            state.dislikedShortIDs.insert(short.id)
            state.likedShortIDs.remove(short.id)
        }
        return .none

    case .subscribeTapped(let short):
        if state.subscribedHandles.contains(short.channelHandle) {
            state.subscribedHandles.remove(short.channelHandle)
        } else {
            state.subscribedHandles.insert(short.channelHandle)
        }
        return .none
    }
}
