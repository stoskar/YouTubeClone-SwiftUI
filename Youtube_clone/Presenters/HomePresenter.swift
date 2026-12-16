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
    func displayShorts(_ shorts: [Short])
    func displayError(_ message: String?)
}

/// A plain class: not @Observable. It keeps the data, decides what to show,
/// then pushes the result to the view by calling the protocol's methods.
final class HomePresenter {
    /// weak: the view owns the Presenter, so a strong reference back would be a retain cycle.
    private weak var view: HomeViewProtocol?
    private let videoService: VideoService

    private var videos: [Video] = []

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

            view?.displayVideos(videos)
            view?.displayShorts(shorts)
            view?.displayError(nil)
        } catch {
            view?.displayError("Could not load content: \(error.localizedDescription)")
        }
    }
}
