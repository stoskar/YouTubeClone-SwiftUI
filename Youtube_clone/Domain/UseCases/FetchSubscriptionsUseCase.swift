//
//  FetchSubscriptionsUseCase.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct SubscriptionsFeed {
    let channels: [Channel]
    let videos: [Video]
}

/// Uses two repositories and applies the rule that joins them:
/// "only videos from channels I subscribe to".
struct FetchSubscriptionsUseCase {
    private let videoRepository: VideoRepository
    private let channelRepository: ChannelRepository

    init(videoRepository: VideoRepository, channelRepository: ChannelRepository) {
        self.videoRepository = videoRepository
        self.channelRepository = channelRepository
    }

    func execute() async throws -> SubscriptionsFeed {
        async let loadedChannels = channelRepository.fetchSubscribedChannels()
        async let loadedVideos = videoRepository.fetchVideos()
        let channels = try await loadedChannels
        let channelNames = Set(channels.map(\.name))
        let videos = try await loadedVideos.filter { channelNames.contains($0.channelName) }
        return SubscriptionsFeed(channels: channels, videos: videos)
    }
}
