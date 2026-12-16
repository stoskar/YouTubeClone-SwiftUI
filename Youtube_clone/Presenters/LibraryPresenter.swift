//
//  LibraryPresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Display model for one playlist card: subtitle already worked out.
struct PlaylistItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let videoCount: Int
    let isLikedVideos: Bool
}

protocol LibraryViewProtocol: AnyObject {
    func displayLoading(_ isLoading: Bool)
    func displayHistory(_ videos: [Video], shortsSubtitle: String)
    func displayPlaylists(_ items: [PlaylistItem])
    func displayError(_ message: String?)
    func showVideoDetail(_ video: Video)
    func hideVideoDetail()
}

final class LibraryPresenter {
    private weak var view: LibraryViewProtocol?
    private let videoService: VideoService
    private let playlistService: PlaylistService

    init(
        view: LibraryViewProtocol,
        videoService: VideoService = MockVideoService(),
        playlistService: PlaylistService = MockPlaylistService()
    ) {
        self.view = view
        self.videoService = videoService
        self.playlistService = playlistService
    }

    // MARK: - Events from the view

    func viewDidLoad() async {
        view?.displayLoading(true)
        defer { view?.displayLoading(false) }

        do {
            async let loadedVideos = videoService.fetchVideos()
            async let loadedShorts = videoService.fetchShorts()
            async let loadedPlaylists = playlistService.fetchPlaylists()

            let history = try await loadedVideos.filter { $0.watchProgress > 0 }
            let watchedShorts = try await loadedShorts.count
            let playlists = try await loadedPlaylists

            view?.displayHistory(history, shortsSubtitle: "\(watchedShorts) watched")
            view?.displayPlaylists(playlists.map(makeItem))
            view?.displayError(nil)
        } catch {
            view?.displayError("Could not load library: \(error.localizedDescription)")
        }
    }

    func didSelectVideo(_ video: Video) {
        view?.showVideoDetail(video)
    }

    func didCloseVideo() {
        view?.hideVideoDetail()
    }

    // MARK: - Presentation logic

    private func makeItem(for playlist: Playlist) -> PlaylistItem {
        let count = playlist.videoIDs.count
        let subtitle = if playlist.isPrivate {
            "Private"
        } else {
            count == 1 ? "1 video" : "\(count) videos"
        }
        return PlaylistItem(
            id: playlist.id,
            title: playlist.title,
            subtitle: subtitle,
            videoCount: count,
            isLikedVideos: playlist.isLikedVideos
        )
    }
}
