//
//  LibraryContract.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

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

protocol LibraryPresenterProtocol: AnyObject {
    func viewDidLoad() async
    func didSelectVideo(_ video: Video)
    func didCloseVideo()
}

protocol LibraryInteractorInputProtocol: AnyObject {
    func fetchLibrary() async
}

protocol LibraryInteractorOutputProtocol: AnyObject {
    func didFetchLibrary(history: [Video], watchedShortsCount: Int, playlists: [Playlist])
    func didFailToFetchLibrary(_ error: Error)
}

protocol LibraryRouterProtocol: AnyObject {
    func makeVideoDetailView(for video: Video, onClose: @escaping () -> Void) -> AnyView
}
