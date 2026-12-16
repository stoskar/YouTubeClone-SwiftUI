//
//  HomeViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

/// Holds everything the Home screen shows. No SwiftUI here:
/// the ViewModel only knows about data, never about views.
@Observable
final class HomeViewModel {
    private(set) var videos: [Video] = []
    private(set) var shorts: [Short] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?

    /// Navigation is state too: when this is set, the View shows the detail screen.
    var selectedVideo: Video?

    private let videoService: VideoService

    /// Dependency Injection: the service comes in from outside.
    /// The app uses the mock by default; a test or the real API can pass another one.
    init(videoService: VideoService = MockVideoService()) {
        self.videoService = videoService
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            // async let starts both requests at the same time, then waits for both.
            async let loadedVideos = videoService.fetchVideos()
            async let loadedShorts = videoService.fetchShorts()
            videos = try await loadedVideos
            shorts = try await loadedShorts
            errorMessage = nil
        } catch {
            errorMessage = "Could not load content: \(error.localizedDescription)"
        }
    }

    func selectVideo(_ video: Video) {
        selectedVideo = video
    }

    func closeVideo() {
        selectedVideo = nil
    }
}
