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

    private let videoService: VideoService
    private let playlistService: PlaylistService

    init(
        videoService: VideoService = MockVideoService(),
        playlistService: PlaylistService = MockPlaylistService()
    ) {
        self.videoService = videoService
        self.playlistService = playlistService
    }

    /// Ready-to-show text for the Shorts history card.
    var watchedShortsText: String {
        "\(watchedShortsCount) watched"
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            async let loadedVideos = videoService.fetchVideos()
            async let loadedShorts = videoService.fetchShorts()
            async let loadedPlaylists = playlistService.fetchPlaylists()
            historyVideos = try await loadedVideos.filter { $0.watchProgress > 0 }
            watchedShortsCount = try await loadedShorts.count
            playlists = try await loadedPlaylists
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
