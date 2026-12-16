//
//  FetchShortsUseCase.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct FetchShortsUseCase {
    private let videoRepository: VideoRepository

    init(videoRepository: VideoRepository) {
        self.videoRepository = videoRepository
    }

    /// Loads the shorts, rotated so the one tapped on Home (if any) comes first.
    func execute(startingAt startShortID: String? = nil) async throws -> [Short] {
        let shorts = try await videoRepository.fetchShorts()
        guard let startShortID,
              let index = shorts.firstIndex(where: { $0.id == startShortID }) else {
            return shorts
        }
        return Array(shorts[index...] + shorts[..<index])
    }
}
