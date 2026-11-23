//
//  LibraryController.swift
//  Youtube_clone
//
//  Created by sachin on 23/11/26.
//

import Foundation
import Observation

@Observable
final class LibraryController {
    private(set) var historyVideos: [Video] = []
    private(set) var watchedShortsCount = 0
    private(set) var playlists: [Playlist] = []
    private(set) var errorMessage: String?
    var selectedVideo: Video?

    func loadContent() {
        do {
            let videos: [Video] = try loadJSON("videos")
            let shorts: [Short] = try loadJSON("shorts")
            historyVideos = videos.filter { $0.watchProgress > 0 }
            watchedShortsCount = shorts.count
            playlists = try loadJSON("playlists")
            errorMessage = nil
        } catch {
            errorMessage = "Could not load library: \(error.localizedDescription)"
        }
    }

    func subtitle(for playlist: Playlist) -> String {
        if playlist.isPrivate {
            return "Private"
        }
        let count = playlist.videoIDs.count
        return count == 1 ? "1 video" : "\(count) videos"
    }

    func didSelectVideo(_ video: Video) {
        selectedVideo = video
    }

    func didCloseVideo() {
        selectedVideo = nil
    }

    private func loadJSON<T: Decodable>(_ fileName: String) throws -> [T] {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([T].self, from: data)
    }
}
