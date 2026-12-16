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

    private let fetchHomeFeed: FetchHomeFeedUseCase

    /// No default value: AppDependencies (the composition root) builds and passes it.
    init(fetchHomeFeed: FetchHomeFeedUseCase) {
        self.fetchHomeFeed = fetchHomeFeed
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
}
