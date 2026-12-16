//
//  SubscriptionsFeature.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

enum SubscriptionFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case today = "Today"
    case continueWatching = "Continue watching"
    case unwatched = "Unwatched"

    var id: String { rawValue }
}

// MARK: - State

struct SubscriptionsState {
    var channels: [Channel] = []
    var subscribedVideos: [Video] = []
    var selectedFilter: SubscriptionFilter = .all
    var isLoading = false
    var errorMessage: String?

    // MARK: Selectors

    var filteredVideos: [Video] {
        switch selectedFilter {
        case .all:
            subscribedVideos
        case .today:
            subscribedVideos.filter { $0.uploadedToday }
        case .continueWatching:
            subscribedVideos.filter { $0.watchProgress > 0 && $0.watchProgress < 1 }
        case .unwatched:
            subscribedVideos.filter { $0.watchProgress == 0 }
        }
    }

    var showsEmptyState: Bool {
        !isLoading && errorMessage == nil && filteredVideos.isEmpty
    }
}

// MARK: - Actions

enum SubscriptionsAction {
    case onAppear
    case subscriptionsLoaded(Result<SubscriptionsFeed, Error>)
    case filterSelected(SubscriptionFilter)
}

struct SubscriptionsFeed {
    let channels: [Channel]
    let videos: [Video]
}

// MARK: - Reducer

func subscriptionsReducer(
    state: inout SubscriptionsState,
    action: SubscriptionsAction,
    environment: AppEnvironment
) -> Effect<SubscriptionsAction> {
    switch action {
    case .onAppear:
        guard state.channels.isEmpty else { return .none }
        state.isLoading = true
        return .run {
            do {
                async let loadedChannels = environment.channelService.fetchSubscribedChannels()
                async let loadedVideos = environment.videoService.fetchVideos()
                let channels = try await loadedChannels
                let channelNames = Set(channels.map(\.name))
                let videos = try await loadedVideos.filter { channelNames.contains($0.channelName) }
                return .subscriptionsLoaded(.success(SubscriptionsFeed(channels: channels, videos: videos)))
            } catch {
                return .subscriptionsLoaded(.failure(error))
            }
        }

    case .subscriptionsLoaded(.success(let feed)):
        state.isLoading = false
        state.channels = feed.channels
        state.subscribedVideos = feed.videos
        state.errorMessage = nil
        return .none

    case .subscriptionsLoaded(.failure(let error)):
        state.isLoading = false
        state.errorMessage = "Could not load subscriptions: \(error.localizedDescription)"
        return .none

    case .filterSelected(let filter):
        state.selectedFilter = filter
        return .none
    }
}
