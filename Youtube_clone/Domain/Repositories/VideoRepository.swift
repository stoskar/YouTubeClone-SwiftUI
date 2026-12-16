//
//  VideoRepository.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Repository pattern: the Domain says *what* data it needs, in its own entities.
/// It never knows whether the answer comes from JSON, a database or the YouTube API.
/// The Data layer provides the implementation (dependency inversion).
protocol VideoRepository {
    func fetchVideos() async throws -> [Video]
    func fetchShorts() async throws -> [Short]
}
