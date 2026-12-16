//
//  VideoService.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// The contract a ViewModel depends on: "something that can give me videos and shorts".
protocol VideoService {
    func fetchVideos() async throws -> [Video]
    func fetchShorts() async throws -> [Short]
}

/// Fulfils the contract by reading the bundled mock JSON.
/// A real YouTube API service can replace it later without touching any ViewModel.
struct MockVideoService: VideoService {
    private let loader = JSONFileLoader()

    func fetchVideos() async throws -> [Video] {
        try loader.load("videos")
    }

    func fetchShorts() async throws -> [Short] {
        try loader.load("shorts")
    }
}
