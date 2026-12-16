//
//  FetchHomeFeedUseCase.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct HomeFeed {
    let videos: [Video]
    let shorts: [Short]
}

/// A use case is one thing the user can do, named after it.
/// ViewModels call use cases; only use cases talk to repositories.
struct FetchHomeFeedUseCase {
    private let videoRepository: VideoRepository

    init(videoRepository: VideoRepository) {
        self.videoRepository = videoRepository
    }

    func execute() async throws -> HomeFeed {
        async let videos = videoRepository.fetchVideos()
        async let shorts = videoRepository.fetchShorts()
        return try await HomeFeed(videos: videos, shorts: shorts)
    }
}
