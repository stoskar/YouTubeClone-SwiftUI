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
    private(set) var isLoading = false
    private(set) var errorMessage: String?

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
            videos = try await videoService.fetchVideos()
            errorMessage = nil
        } catch {
            errorMessage = "Could not load videos: \(error.localizedDescription)"
        }
    }
}
