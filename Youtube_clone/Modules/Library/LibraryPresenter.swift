//
//  LibraryPresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

final class LibraryPresenter {
    private weak var view: LibraryViewProtocol?
    private let interactor: LibraryInteractorInputProtocol
    private let router: LibraryRouterProtocol

    init(view: LibraryViewProtocol, interactor: LibraryInteractorInputProtocol, router: LibraryRouterProtocol) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }
}

// MARK: - View → Presenter

extension LibraryPresenter: LibraryPresenterProtocol {
    func viewDidLoad() async {
        view?.displayLoading(true)
        await interactor.fetchLibrary()
    }

    func didSelectVideo(_ video: Video) {
        view?.showVideoDetail(video)
    }

    func didCloseVideo() {
        view?.hideVideoDetail()
    }
}

// MARK: - Interactor → Presenter

extension LibraryPresenter: LibraryInteractorOutputProtocol {
    func didFetchLibrary(history: [Video], watchedShortsCount: Int, playlists: [Playlist]) {
        view?.displayLoading(false)
        view?.displayHistory(history, shortsSubtitle: "\(watchedShortsCount) watched")
        view?.displayPlaylists(playlists.map(makeItem))
        view?.displayError(nil)
    }

    func didFailToFetchLibrary(_ error: Error) {
        view?.displayLoading(false)
        view?.displayError("Could not load library: \(error.localizedDescription)")
    }
}

// MARK: - Presentation logic

private extension LibraryPresenter {
    func makeItem(for playlist: Playlist) -> PlaylistItem {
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
