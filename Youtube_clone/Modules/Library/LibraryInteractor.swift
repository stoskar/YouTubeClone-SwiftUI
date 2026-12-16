//
//  LibraryInteractor.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

final class LibraryInteractor: LibraryInteractorInputProtocol {
    weak var presenter: LibraryInteractorOutputProtocol?
    private let videoService: VideoService
    private let playlistService: PlaylistService

    init(
        videoService: VideoService = MockVideoService(),
        playlistService: PlaylistService = MockPlaylistService()
    ) {
        self.videoService = videoService
        self.playlistService = playlistService
    }

    /// Business rule: a video is in your history once you've watched any part of it.
    func fetchLibrary() async {
        do {
            async let videos = videoService.fetchVideos()
            async let shorts = videoService.fetchShorts()
            async let playlists = playlistService.fetchPlaylists()
            try await presenter?.didFetchLibrary(
                history: videos.filter { $0.watchProgress > 0 },
                watchedShortsCount: shorts.count,
                playlists: playlists
            )
        } catch {
            presenter?.didFailToFetchLibrary(error)
        }
    }
}
