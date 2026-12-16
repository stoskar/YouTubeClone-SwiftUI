//
//  HomeViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

/// Presentation layer. It knows use cases, never repositories or JSON.
@Observable
final class HomeViewModel {
    private(set) var videos: [Video] = []
    private(set) var shorts: [Short] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var selectedCategory = FilterVideosByCategoryUseCase.allCategory
    var selectedVideo: Video?

    private let fetchHomeFeed: FetchHomeFeedUseCase
    private let filterVideosByCategory: FilterVideosByCategoryUseCase

    /// No default values: AppDependencies (the composition root) builds and passes them.
    init(fetchHomeFeed: FetchHomeFeedUseCase, filterVideosByCategory: FilterVideosByCategoryUseCase) {
        self.fetchHomeFeed = fetchHomeFeed
        self.filterVideosByCategory = filterVideosByCategory
    }

    var categories: [String] {
        filterVideosByCategory.categories(in: videos)
    }

    var filteredVideos: [Video] {
        filterVideosByCategory.execute(videos, category: selectedCategory)
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let feed = try await fetchHomeFeed.execute()
            videos = feed.videos
            shorts = feed.shorts
            errorMessage = nil
        } catch {
            errorMessage = "Could not load content: \(error.localizedDescription)"
        }
    }

    func selectCategory(_ category: String) {
        selectedCategory = category
    }

    func selectVideo(_ video: Video) {
        selectedVideo = video
    }

    func closeVideo() {
        selectedVideo = nil
    }
}
