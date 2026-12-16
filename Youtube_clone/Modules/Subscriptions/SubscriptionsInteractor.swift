//
//  SubscriptionsInteractor.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

final class SubscriptionsInteractor: SubscriptionsInteractorInputProtocol {
    weak var presenter: SubscriptionsInteractorOutputProtocol?
    private let videoService: VideoService
    private let channelService: ChannelService

    init(
        videoService: VideoService = MockVideoService(),
        channelService: ChannelService = MockChannelService()
    ) {
        self.videoService = videoService
        self.channelService = channelService
    }

    /// Business rule: only videos from channels I subscribe to.
    func fetchSubscriptions() async {
        do {
            async let loadedChannels = channelService.fetchSubscribedChannels()
            async let loadedVideos = videoService.fetchVideos()
            let channels = try await loadedChannels
            let channelNames = Set(channels.map(\.name))
            let videos = try await loadedVideos.filter { channelNames.contains($0.channelName) }
            presenter?.didFetchSubscriptions(channels: channels, videos: videos)
        } catch {
            presenter?.didFailToFetchSubscriptions(error)
        }
    }
}
