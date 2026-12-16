//
//  LibraryFeature.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

// MARK: - State

struct LibraryState {
    var historyVideos: [Video] = []
    var watchedShortsCount = 0
    var playlists: [Playlist] = []
    var isLoading = false
    var errorMessage: String?
    var hasLoaded = false

    // MARK: Selectors

    var watchedShortsText: String {
        "\(watchedShortsCount) watched"
    }

    func subtitle(for playlist: Playlist) -> String {
        if playlist.isPrivate {
            return "Private"
        }
        let count = playlist.videoIDs.count
        return count == 1 ? "1 video" : "\(count) videos"
    }
}

// MARK: - Actions

enum LibraryAction {
    case onAppear
    case libraryLoaded(Result<LibraryContent, Error>)
}

struct LibraryContent {
    let historyVideos: [Video]
    let watchedShortsCount: Int
    let playlists: [Playlist]
}

// MARK: - Reducer

func libraryReducer(state: inout LibraryState, action: LibraryAction, environment: AppEnvironment) -> Effect<LibraryAction> {
    switch action {
    case .onAppear:
        // History can legitimately be empty, so track loading with a flag instead.
        guard !state.hasLoaded else { return .none }
        state.isLoading = true
        return .run {
            do {
                async let videos = environment.videoService.fetchVideos()
                async let shorts = environment.videoService.fetchShorts()
                async let playlists = environment.playlistService.fetchPlaylists()
                // Rule: a video is in your history once you've watched any part of it.
                let content = try await LibraryContent(
                    historyVideos: videos.filter { $0.watchProgress > 0 },
                    watchedShortsCount: shorts.count,
                    playlists: playlists
                )
                return .libraryLoaded(.success(content))
            } catch {
                return .libraryLoaded(.failure(error))
            }
        }

    case .libraryLoaded(.success(let content)):
        state.isLoading = false
        state.hasLoaded = true
        state.historyVideos = content.historyVideos
        state.watchedShortsCount = content.watchedShortsCount
        state.playlists = content.playlists
        state.errorMessage = nil
        return .none

    case .libraryLoaded(.failure(let error)):
        state.isLoading = false
        state.errorMessage = "Could not load library: \(error.localizedDescription)"
        return .none
    }
}
