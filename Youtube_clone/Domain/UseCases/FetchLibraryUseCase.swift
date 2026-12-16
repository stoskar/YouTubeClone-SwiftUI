//
//  FetchLibraryUseCase.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct Library {
    let historyVideos: [Video]
    let watchedShortsCount: Int
    let playlists: [Playlist]
}

struct FetchLibraryUseCase {
    private let videoRepository: VideoRepository
    private let playlistRepository: PlaylistRepository

    init(videoRepository: VideoRepository, playlistRepository: PlaylistRepository) {
        self.videoRepository = videoRepository
        self.playlistRepository = playlistRepository
    }

    /// Rule: a video is in your history once you've watched any part of it.
    func execute() async throws -> Library {
        async let videos = videoRepository.fetchVideos()
        async let shorts = videoRepository.fetchShorts()
        async let playlists = playlistRepository.fetchPlaylists()
        return try await Library(
            historyVideos: videos.filter { $0.watchProgress > 0 },
            watchedShortsCount: shorts.count,
            playlists: playlists
        )
    }
}
