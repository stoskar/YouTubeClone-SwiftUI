//
//  HomeInteractor.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// The "I" in VIPER: the module's business logic and data access.
/// It never formats text and never touches the view; it reports back through the output protocol.
final class HomeInteractor: HomeInteractorInputProtocol {
    /// weak: the Presenter owns the Interactor, so a strong reference back would be a cycle.
    weak var presenter: HomeInteractorOutputProtocol?
    private let videoService: VideoService

    init(videoService: VideoService = MockVideoService()) {
        self.videoService = videoService
    }

    func fetchFeed() async {
        do {
            async let videos = videoService.fetchVideos()
            async let shorts = videoService.fetchShorts()
            try await presenter?.didFetchFeed(videos: videos, shorts: shorts)
        } catch {
            presenter?.didFailToFetchFeed(error)
        }
    }
}
