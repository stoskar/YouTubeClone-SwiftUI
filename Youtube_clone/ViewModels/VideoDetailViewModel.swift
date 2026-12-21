//
//  VideoDetailViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

@Observable
final class VideoDetailViewModel {
    let video: Video
    private(set) var isSubscribed = false

    /// When true, the View shows this video's channel page.
    var isShowingChannel = false

    private let channelService: ChannelService

    init(video: Video, channelService: ChannelService = MockChannelService()) {
        self.video = video
        self.channelService = channelService
    }

    var metadataText: String {
        "\(video.views) · \(video.uploadedAgo)"
    }

    var subscribeButtonTitle: String {
        isSubscribed ? "Subscribed" : "Subscribe"
    }

    func load() async {
        // If the channels can't be read, keep the default "not subscribed".
        guard let channels = try? await channelService.fetchSubscribedChannels() else { return }
        isSubscribed = channels.contains { $0.name == video.channelName }
    }

    func toggleSubscribe() {
        isSubscribed.toggle()
    }

    func openChannel() {
        isShowingChannel = true
    }

    func closeChannel() {
        isShowingChannel = false
    }
}
