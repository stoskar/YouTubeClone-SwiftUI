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
    private var selectedCategory = HomePresenter.allCategory

    static let allCategory = "All"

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

    func didSelectCategory(_ category: String) {
        selectedCategory = category
        showFilteredFeed()
    }

    func didSelectVideo(_ video: Video) {
        view?.showVideoDetail(video)
    }

    func didCloseVideo() {
        view?.hideVideoDetail()
    }

    func didTapShort(_ short: Short) {
        router.openShort(short)
    }
}

// MARK: - Interactor → Presenter

extension HomePresenter: HomeInteractorOutputProtocol {
    func didFetchFeed(videos: [Video], shorts: [Short]) {
        self.videos = videos
        view?.displayLoading(false)
        showFilteredFeed()
        view?.displayShorts(shorts)
        view?.displayError(nil)
    }

    func didFailToFetchFeed(_ error: Error) {
        view?.displayLoading(false)
        view?.displayError("Could not load content: \(error.localizedDescription)")
    }
}

// MARK: - Presentation logic

private extension HomePresenter {
    /// Works out the chips and the filtered feed, then pushes both to the view.
    func showFilteredFeed() {
        var seen: Set<String> = []
        let unique = videos.map(\.category).filter { seen.insert($0).inserted }
        view?.displayCategories([Self.allCategory] + unique, selected: selectedCategory)

        if selectedCategory == Self.allCategory {
            view?.displayVideos(videos)
        } else {
            view?.displayVideos(videos.filter { $0.category == selectedCategory })
        }
    }
}
