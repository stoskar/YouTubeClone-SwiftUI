//
//  SubscriptionsController.swift
//  Youtube_clone
//
//  Created by sachin on 23/11/26.
//

import Foundation
import Observation

enum SubscriptionFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case today = "Today"
    case continueWatching = "Continue watching"
    case unwatched = "Unwatched"

    var id: String { rawValue }
}

@Observable
final class SubscriptionsController {
    private(set) var channels: [Channel] = []
    private(set) var subscribedVideos: [Video] = []
    private(set) var selectedFilter: SubscriptionFilter = .all
    private(set) var errorMessage: String?
    var selectedVideo: Video?

    var filteredVideos: [Video] {
        switch selectedFilter {
        case .all:
            subscribedVideos
        case .today:
            subscribedVideos.filter { $0.uploadedToday }
        case .continueWatching:
            subscribedVideos.filter { $0.watchProgress > 0 && $0.watchProgress < 1 }
        case .unwatched:
            subscribedVideos.filter { $0.watchProgress == 0 }
        }
    }

    func loadContent() {
        do {
            channels = try loadJSON("channels")
            let allVideos: [Video] = try loadJSON("videos")
            let channelNames = Set(channels.map(\.name))
            subscribedVideos = allVideos.filter { channelNames.contains($0.channelName) }
            errorMessage = nil
        } catch {
            errorMessage = "Could not load subscriptions: \(error.localizedDescription)"
        }
    }

    func didSelectFilter(_ filter: SubscriptionFilter) {
        selectedFilter = filter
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
