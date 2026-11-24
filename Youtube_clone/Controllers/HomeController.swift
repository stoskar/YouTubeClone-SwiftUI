//
//  HomeController.swift
//  Youtube_clone
//
//  Created by sachin on 23/11/26.
//

import Foundation
import Observation

@Observable
final class HomeController {
    private(set) var videos: [Video] = []
    private(set) var shorts: [Short] = []
    private(set) var errorMessage: String?
    private(set) var selectedCategory = HomeController.allCategory
    var selectedVideo: Video?

    static let allCategory = "All"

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

    func didSelectCategory(_ category: String) {
        selectedCategory = category
    }

    func loadContent() {
        do {
            videos = try loadJSON("videos")
            shorts = try loadJSON("shorts")
            errorMessage = nil
        } catch {
            errorMessage = "Could not load content: \(error.localizedDescription)"
        }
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
