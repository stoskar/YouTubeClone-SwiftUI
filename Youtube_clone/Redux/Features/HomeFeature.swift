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
    var selectedCategory = HomeState.allCategory

    static let allCategory = "All"

    // Selectors: values worked out from the state, never stored twice.

    var categories: [String] {
        var seen: Set<String> = []
        let unique = videos.map(\.category).filter { seen.insert($0).inserted }
        return [Self.allCategory] + unique
    }

    var filteredVideos: [Video] {
        if selectedCategory == Self.allCategory {
            return videos
        }
        return videos.filter { $0.category == selectedCategory }
    }
}

// MARK: - Actions

/// Everything that can happen on Home: user events and effect results.
enum HomeAction {
    case onAppear
    case feedLoaded(Result<HomeFeed, Error>)
    case categorySelected(String)
    /// Handled by appReducer: it changes the tab and the Shorts state, not Home's.
    case shortTapped(Short)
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

    case .categorySelected(let category):
        state.selectedCategory = category
        return .none

    case .shortTapped:
        return .none
    }
}
