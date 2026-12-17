//
//  SearchViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 17/12/26.
//

import Foundation
import Observation

/// Holds the search text and works out the results. No SwiftUI here.
@Observable
final class SearchViewModel {
    /// Not private(set): the text field writes to it through a binding.
    var query = ""

    private(set) var videos: [Video] = []
    private(set) var errorMessage: String?

    // Still fixed for now; step 6 makes these real.
    private(set) var recentSearches = ["swiftui animation", "figma auto layout", "ios 27 features"]

    private let videoService: VideoService

    init(videoService: VideoService = MockVideoService()) {
        self.videoService = videoService
    }

    /// The query without spaces at either end, so "  swift " searches for "swift".
    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespaces)
    }

    /// True while there's nothing to search for: the View shows recent searches.
    var isShowingRecents: Bool {
        trimmedQuery.isEmpty
    }

    /// Videos whose title or channel contains the query, ignoring case and accents.
    var results: [Video] {
        guard !isShowingRecents else { return [] }
        return videos.filter {
            $0.title.localizedStandardContains(trimmedQuery)
                || $0.channelName.localizedStandardContains(trimmedQuery)
        }
    }

    /// Something was typed but nothing matched.
    var showsNoResults: Bool {
        !isShowingRecents && results.isEmpty
    }

    func load() async {
        do {
            videos = try await videoService.fetchVideos()
            errorMessage = nil
        } catch {
            errorMessage = "Could not load videos: \(error.localizedDescription)"
        }
    }

    func clearQuery() {
        query = ""
    }
}
