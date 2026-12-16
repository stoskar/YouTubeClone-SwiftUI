//
//  HomePresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// The "P" in VIPER: the middle of the module.
/// Hears from the View, asks the Interactor, decides what the View shows.
final class HomePresenter {
    private weak var view: HomeViewProtocol?
    private let interactor: HomeInteractorInputProtocol
    private let router: HomeRouterProtocol

    private var videos: [Video] = []

    init(view: HomeViewProtocol, interactor: HomeInteractorInputProtocol, router: HomeRouterProtocol) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }
}

// MARK: - View → Presenter

extension HomePresenter: HomePresenterProtocol {
    func viewDidLoad() async {
        view?.displayLoading(true)
        await interactor.fetchFeed()
    }
}

// MARK: - Interactor → Presenter

extension HomePresenter: HomeInteractorOutputProtocol {
    func didFetchFeed(videos: [Video], shorts: [Short]) {
        self.videos = videos
        view?.displayLoading(false)
        view?.displayVideos(videos)
        view?.displayShorts(shorts)
        view?.displayError(nil)
    }

    func didFailToFetchFeed(_ error: Error) {
        view?.displayLoading(false)
        view?.displayError("Could not load content: \(error.localizedDescription)")
    }
}
