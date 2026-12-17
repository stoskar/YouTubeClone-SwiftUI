//
//  ChannelViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 17/12/26.
//

import Foundation
import Observation

/// Everything one channel page shows. Keyed by name, because that's how videos link to channels.
@Observable
final class ChannelViewModel {
    let channelName: String

    private(set) var videos: [Video] = []
    private(set) var isSubscribed = false
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    private let videoService: VideoService
    private let channelService: ChannelService

    init(
        channelName: String,
        videoService: VideoService = MockVideoService(),
        channelService: ChannelService = MockChannelService()
    ) {
        self.channelName = channelName
        self.videoService = videoService
        self.channelService = channelService
    }

    /// "Swift Studio" → "@swiftstudio"
    var handle: String {
        "@" + channelName.lowercased().filter { !$0.isWhitespace }
    }

    /// "1 video", "3 videos"
    var videoCountText: String {
        videos.count == 1 ? "1 video" : "\(videos.count) videos"
    }

    var subscribeButtonTitle: String {
        isSubscribed ? "Subscribed" : "Subscribe"
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        // Both requests start together; neither waits for the other.
        async let allVideos = videoService.fetchVideos()
        async let subscribed = channelService.fetchSubscribedChannels()

        do {
            videos = try await allVideos.filter { $0.channelName == channelName }
            errorMessage = nil
        } catch {
            errorMessage = "Could not load videos: \(error.localizedDescription)"
        }

        // Subscriptions failing only means we show "Subscribe": not worth an error.
        if let channels = try? await subscribed {
            isSubscribed = channels.contains { $0.name == channelName }
        }
    }

    func toggleSubscribe() {
        isSubscribed.toggle()
    }
}
