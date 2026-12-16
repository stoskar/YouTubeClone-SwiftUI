//
//  LibraryViewState.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

/// The passive view for LibraryPresenter: stores what it's told, decides nothing.
@Observable
final class LibraryViewState: LibraryViewProtocol {
    private(set) var isLoading = false
    private(set) var historyVideos: [Video] = []
    private(set) var shortsSubtitle = ""
    private(set) var playlists: [PlaylistItem] = []
    private(set) var errorMessage: String?
    var selectedVideo: Video?

    func displayLoading(_ isLoading: Bool) {
        self.isLoading = isLoading
    }

    func displayHistory(_ videos: [Video], shortsSubtitle: String) {
        historyVideos = videos
        self.shortsSubtitle = shortsSubtitle
    }

    func displayPlaylists(_ items: [PlaylistItem]) {
        playlists = items
    }

    func displayError(_ message: String?) {
        errorMessage = message
    }

    func showVideoDetail(_ video: Video) {
        selectedVideo = video
    }

    func hideVideoDetail() {
        selectedVideo = nil
    }
}
