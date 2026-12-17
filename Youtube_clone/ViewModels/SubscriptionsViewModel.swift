//
//  SubscriptionsViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

enum SubscriptionFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case today = "Today"
    case continueWatching = "Continue watching"
    case unwatched = "Unwatched"

    var id: String { rawValue }
}

@Observable
final class SubscriptionsViewModel {
    private(set) var channels: [Channel] = []
    private(set) var subscribedVideos: [Video] = []
    private(set) var selectedFilter: SubscriptionFilter = .all
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var selectedVideo: Video?

    /// When set, the View shows that channel's page.
    var selectedChannel: Channel?

    private let videoService: VideoService
    private let channelService: ChannelService

    /// Two dependencies: one for videos, one for channels. Each can be swapped on its own.
    init(
        videoService: VideoService = MockVideoService(),
        channelService: ChannelService = MockChannelService()
    ) {
        self.videoService = videoService
        self.channelService = channelService
    }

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

    /// The View asks one yes/no question instead of working the rule out itself.
    var showsEmptyState: Bool {
        !isLoading && errorMessage == nil && filteredVideos.isEmpty
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            async let loadedChannels = channelService.fetchSubscribedChannels()
            async let loadedVideos = videoService.fetchVideos()
            channels = try await loadedChannels
            let channelNames = Set(channels.map(\.name))
            subscribedVideos = try await loadedVideos.filter { channelNames.contains($0.channelName) }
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

    func selectChannel(_ channel: Channel) {
        selectedChannel = channel
    }

    func closeChannel() {
        selectedChannel = nil
    }
}
