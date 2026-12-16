//
//  VideoDetailPresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

final class VideoDetailPresenter {
    private weak var view: VideoDetailViewProtocol?
    private let interactor: VideoDetailInteractorInputProtocol
    private let router: VideoDetailRouterProtocol
    private let video: Video

    private var isSubscribed = false

    init(
        view: VideoDetailViewProtocol,
        interactor: VideoDetailInteractorInputProtocol,
        router: VideoDetailRouterProtocol,
        video: Video
    ) {
        self.view = view
        self.interactor = interactor
        self.router = router
        self.video = video
    }
}

// MARK: - View → Presenter

extension VideoDetailPresenter: VideoDetailPresenterProtocol {
    /// Called straight away, so the first frame already has its text.
    func prepareView() {
        view?.displayMetadata("\(video.views) · \(video.uploadedAgo)")
        showSubscription()
    }

    func viewDidLoad() async {
        await interactor.fetchSubscriptionState()
    }

    func didTapSubscribe() {
        isSubscribed.toggle()
        showSubscription()
    }
}

// MARK: - Interactor → Presenter

extension VideoDetailPresenter: VideoDetailInteractorOutputProtocol {
    func didFetchSubscriptionState(isSubscribed: Bool) {
        self.isSubscribed = isSubscribed
        showSubscription()
    }
}

// MARK: - Presentation logic

private extension VideoDetailPresenter {
    func showSubscription() {
        view?.displaySubscription(
            isSubscribed: isSubscribed,
            buttonTitle: isSubscribed ? "Subscribed" : "Subscribe"
        )
    }
}
