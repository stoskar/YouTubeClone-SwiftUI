//
//  SubscriptionsPresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

final class SubscriptionsPresenter {
    private weak var view: SubscriptionsViewProtocol?
    private let interactor: SubscriptionsInteractorInputProtocol
    private let router: SubscriptionsRouterProtocol

    private var subscribedVideos: [Video] = []
    private var selectedFilter: SubscriptionFilter = .all

    init(
        view: SubscriptionsViewProtocol,
        interactor: SubscriptionsInteractorInputProtocol,
        router: SubscriptionsRouterProtocol
    ) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }
}

// MARK: - View → Presenter

extension SubscriptionsPresenter: SubscriptionsPresenterProtocol {
    func viewDidLoad() async {
        view?.displayLoading(true)
        await interactor.fetchSubscriptions()
    }

    func didSelectFilter(_ filter: SubscriptionFilter) {
        selectedFilter = filter
        view?.displaySelectedFilter(filter)
        showFilteredVideos()
    }

    func didSelectVideo(_ video: Video) {
        view?.showVideoDetail(video)
    }

    func didCloseVideo() {
        view?.hideVideoDetail()
    }
}

// MARK: - Interactor → Presenter

extension SubscriptionsPresenter: SubscriptionsInteractorOutputProtocol {
    func didFetchSubscriptions(channels: [Channel], videos: [Video]) {
        subscribedVideos = videos
        view?.displayLoading(false)
        view?.displayChannels(channels)
        view?.displaySelectedFilter(selectedFilter)
        showFilteredVideos()
        view?.displayError(nil)
    }

    func didFailToFetchSubscriptions(_ error: Error) {
        view?.displayLoading(false)
        view?.displayError("Could not load subscriptions: \(error.localizedDescription)")
    }
}

// MARK: - Presentation logic

private extension SubscriptionsPresenter {
    func showFilteredVideos() {
        let videos: [Video] = switch selectedFilter {
        case .all:
            subscribedVideos
        case .today:
            subscribedVideos.filter { $0.uploadedToday }
        case .continueWatching:
            subscribedVideos.filter { $0.watchProgress > 0 && $0.watchProgress < 1 }
        case .unwatched:
            subscribedVideos.filter { $0.watchProgress == 0 }
        }
        view?.displayVideos(videos, emptyMessage: videos.isEmpty ? "No videos here yet" : nil)
    }
}
