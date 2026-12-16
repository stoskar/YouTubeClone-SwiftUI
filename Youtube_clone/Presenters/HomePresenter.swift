//
//  HomePresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Everything the Presenter can tell the Home screen to do.
/// The Presenter only talks to this protocol, never to SwiftUI.
protocol HomeViewProtocol: AnyObject {
    func displayLoading(_ isLoading: Bool)
    func displayVideos(_ videos: [Video])
    func displayCategories(_ categories: [String], selected: String)
    func displayShorts(_ shorts: [Short])
    func displayError(_ message: String?)
    func showVideoDetail(_ video: Video)
    func hideVideoDetail()
}

/// A plain class: not @Observable. It keeps the data, decides what to show,
/// then pushes the result to the view by calling the protocol's methods.
final class HomePresenter {
    /// weak: the view owns the Presenter, so a strong reference back would be a retain cycle.
    private weak var view: HomeViewProtocol?
    private let videoService: VideoService

    private var videos: [Video] = []
    private var selectedCategory = HomePresenter.allCategory

    static let allCategory = "All"

    init(view: HomeViewProtocol, videoService: VideoService = MockVideoService()) {
        self.view = view
        self.videoService = videoService
    }

    // MARK: - Events from the view

    func viewDidLoad() async {
        view?.displayLoading(true)
        defer { view?.displayLoading(false) }

        do {
            async let loadedVideos = videoService.fetchVideos()
            async let loadedShorts = videoService.fetchShorts()
            videos = try await loadedVideos
            let shorts = try await loadedShorts

            showFilteredFeed()
            view?.displayShorts(shorts)
            view?.displayError(nil)
        } catch {
            view?.displayError("Could not load content: \(error.localizedDescription)")
        }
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

    // MARK: - Presentation logic

    /// Works out the chips and the filtered feed, then pushes both to the view.
    private func showFilteredFeed() {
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
