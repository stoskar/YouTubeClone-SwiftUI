//
//  VideoDetailPresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

protocol VideoDetailViewProtocol: AnyObject {
    func displayMetadata(_ text: String)
    func displaySubscription(isSubscribed: Bool, buttonTitle: String)
}

final class VideoDetailPresenter {
    private weak var view: VideoDetailViewProtocol?
    private let video: Video
    private let channelService: ChannelService

    private var isSubscribed = false

    init(view: VideoDetailViewProtocol, video: Video, channelService: ChannelService = MockChannelService()) {
        self.view = view
        self.video = video
        self.channelService = channelService
    }

    // MARK: - Events from the view

    /// Called straight away, so the first frame already has its text.
    func prepareView() {
        view?.displayMetadata("\(video.views) · \(video.uploadedAgo)")
        showSubscription()
    }

    func viewDidLoad() async {
        // If the channels can't be read, keep the default "not subscribed".
        guard let channels = try? await channelService.fetchSubscribedChannels() else { return }
        isSubscribed = channels.contains { $0.name == video.channelName }
        showSubscription()
    }

    func didTapSubscribe() {
        isSubscribed.toggle()
        showSubscription()
    }

    // MARK: - Presentation logic

    private func showSubscription() {
        view?.displaySubscription(
            isSubscribed: isSubscribed,
            buttonTitle: isSubscribed ? "Subscribed" : "Subscribe"
        )
    }
}
