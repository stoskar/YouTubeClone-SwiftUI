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

    /// What the results are based on. Only catches up with `query` after a pause in typing.
    private(set) var searchedQuery = ""

    private(set) var videos: [Video] = []
    private(set) var errorMessage: String?

    // Still fixed for now; step 6 makes these real.
    private(set) var recentSearches = ["swiftui animation", "figma auto layout", "ios 27 features"]

    private let videoService: VideoService
    private let debounce: Duration

    /// `debounce` is how long typing must pause before searching; tests pass a tiny value.
    init(videoService: VideoService = MockVideoService(), debounce: Duration = .milliseconds(300)) {
        self.videoService = videoService
        self.debounce = debounce
    }

    /// The query without spaces at either end, so "  swift " searches for "swift".
    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespaces)
    }

    /// True while there's nothing to search for: the View shows recent searches.
    var isShowingRecents: Bool {
        trimmedQuery.isEmpty
    }

    /// The typed text hasn't been searched yet (we're inside the debounce pause).
    var isSearching: Bool {
        trimmedQuery != searchedQuery
    }

    /// Videos whose title or channel contains the searched text, ignoring case and accents.
    var results: [Video] {
        guard !searchedQuery.isEmpty else { return [] }
        return videos.filter {
            $0.title.localizedStandardContains(searchedQuery)
                || $0.channelName.localizedStandardContains(searchedQuery)
        }
    }

    /// Something was searched but nothing matched. Hidden while waiting, so it never flashes.
    var showsNoResults: Bool {
        !isShowingRecents && !isSearching && results.isEmpty
    }

    func load() async {
        do {
            videos = try await videoService.fetchVideos()
            errorMessage = nil
        } catch {
            errorMessage = "Could not load videos: \(error.localizedDescription)"
        }
    }

    /// Called on every change to `query`. The View runs it with `.task(id:)`, which cancels
    /// the previous call, so only the last keystroke survives the pause.
    func queryChanged() async {
        do {
            try await Task.sleep(for: debounce)
        } catch {
            return // cancelled by a newer keystroke
        }
        searchedQuery = trimmedQuery
    }

    func clearQuery() {
        query = ""
        searchedQuery = ""
    }
}
