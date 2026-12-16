//
//  SubscriptionsViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

@Observable
final class SubscriptionsViewModel {
    private(set) var channels: [Channel] = []
    private(set) var subscribedVideos: [Video] = []
    private(set) var selectedFilter: SubscriptionFilter = .all
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var selectedVideo: Video?

    private let fetchSubscriptions: FetchSubscriptionsUseCase
    private let filterSubscriptionVideos: FilterSubscriptionVideosUseCase

    init(
        fetchSubscriptions: FetchSubscriptionsUseCase,
        filterSubscriptionVideos: FilterSubscriptionVideosUseCase
    ) {
        self.fetchSubscriptions = fetchSubscriptions
        self.filterSubscriptionVideos = filterSubscriptionVideos
    }

    var filteredVideos: [Video] {
        filterSubscriptionVideos.execute(subscribedVideos, filter: selectedFilter)
    }

    var showsEmptyState: Bool {
        !isLoading && errorMessage == nil && filteredVideos.isEmpty
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let feed = try await fetchSubscriptions.execute()
            channels = feed.channels
            subscribedVideos = feed.videos
            errorMessage = nil
        } catch {
            errorMessage = "Could not load subscriptions: \(error.localizedDescription)"
        }
    }

    func selectFilter(_ filter: SubscriptionFilter) {
        selectedFilter = filter
    }

    func selectVideo(_ video: Video) {
        selectedVideo = video
    }

    func closeVideo() {
        selectedVideo = nil
    }
}
