//
//  LibraryViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

@Observable
final class LibraryViewModel {
    private(set) var historyVideos: [Video] = []
    private(set) var watchedShortsCount = 0
    private(set) var playlists: [Playlist] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var selectedVideo: Video?

    private let fetchLibrary: FetchLibraryUseCase

    init(fetchLibrary: FetchLibraryUseCase) {
        self.fetchLibrary = fetchLibrary
    }

    var watchedShortsText: String {
        "\(watchedShortsCount) watched"
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let library = try await fetchLibrary.execute()
            historyVideos = library.historyVideos
            watchedShortsCount = library.watchedShortsCount
            playlists = library.playlists
            errorMessage = nil
        } catch {
            errorMessage = "Could not load library: \(error.localizedDescription)"
        }
    }

    func subtitle(for playlist: Playlist) -> String {
        if playlist.isPrivate {
            return "Private"
        }
        let count = playlist.videoIDs.count
        return count == 1 ? "1 video" : "\(count) videos"
    }

    func selectVideo(_ video: Video) {
        selectedVideo = video
    }

    func closeVideo() {
        selectedVideo = nil
    }
}
