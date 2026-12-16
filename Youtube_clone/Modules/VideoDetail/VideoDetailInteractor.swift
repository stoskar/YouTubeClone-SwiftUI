//
//  VideoDetailInteractor.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

final class VideoDetailInteractor: VideoDetailInteractorInputProtocol {
    weak var presenter: VideoDetailInteractorOutputProtocol?
    private let video: Video
    private let channelService: ChannelService

    init(video: Video, channelService: ChannelService = MockChannelService()) {
        self.video = video
        self.channelService = channelService
    }

    /// Am I subscribed to the channel that posted this video?
    /// If the channels can't be read, report nothing and keep "not subscribed".
    func fetchSubscriptionState() async {
        guard let channels = try? await channelService.fetchSubscribedChannels() else { return }
        presenter?.didFetchSubscriptionState(isSubscribed: channels.contains { $0.name == video.channelName })
    }
}
