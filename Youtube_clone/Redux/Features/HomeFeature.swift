//
//  HomeFeature.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

// MARK: - State

/// Everything the Home screen shows, as plain data.
struct HomeState {
    var videos: [Video] = []
    var shorts: [Short] = []
    var isLoading = false
    var errorMessage: String?
}

// MARK: - Actions

/// Everything that can happen on Home: user events and effect results.
enum HomeAction {
    case onAppear
    case feedLoaded(Result<HomeFeed, Error>)
}

struct HomeFeed {
    let videos: [Video]
    let shorts: [Short]
}

// MARK: - Reducer

func homeReducer(state: inout HomeState, action: HomeAction, environment: AppEnvironment) -> Effect<HomeAction> {
    switch action {
    case .onAppear:
        // The store outlives the view, so switching tabs back doesn't reload.
        guard state.videos.isEmpty else { return .none }
        state.isLoading = true
        return .run {
            do {
                async let videos = environment.videoService.fetchVideos()
                async let shorts = environment.videoService.fetchShorts()
                return try await .feedLoaded(.success(HomeFeed(videos: videos, shorts: shorts)))
            } catch {
                return .feedLoaded(.failure(error))
            }
        }

    case .feedLoaded(.success(let feed)):
        state.isLoading = false
        state.videos = feed.videos
        state.shorts = feed.shorts
        state.errorMessage = nil
        return .none

    case .feedLoaded(.failure(let error)):
        state.isLoading = false
        state.errorMessage = "Could not load content: \(error.localizedDescription)"
        return .none
    }
}
