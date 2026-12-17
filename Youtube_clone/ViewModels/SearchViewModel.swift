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

    /// Newest first. `didSet` saves every change, so no action can forget to.
    private(set) var recentSearches: [String] {
        didSet { recentStore.save(recentSearches) }
    }

    private static let maxRecents = 10

    /// Navigation is state too: when this is set, the View shows the detail screen.
    var selectedVideo: Video?

    private let videoService: VideoService
    private let recentStore: RecentSearchStore
    private let debounce: Duration

    /// `debounce` is how long typing must pause before searching; tests pass a tiny value.
    init(
        videoService: VideoService = MockVideoService(),
        recentStore: RecentSearchStore = UserDefaultsRecentSearchStore(),
        debounce: Duration = .milliseconds(300)
    ) {
        self.videoService = videoService
        self.recentStore = recentStore
        self.debounce = debounce
        // didSet doesn't run inside init, so loading here doesn't save straight back.
        self.recentSearches = recentStore.load()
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

    /// Keyboard "Search" button: skip the debounce and remember the term.
    func submit() {
        searchedQuery = trimmedQuery
        remember(trimmedQuery)
    }

    /// Tapping a recent row searches it at once.
    func selectRecent(_ term: String) {
        query = term
        searchedQuery = term
        remember(term)
    }

    /// The ↖ arrow: fill the field so it can be edited; the debounce does the rest.
    func fillQuery(with term: String) {
        query = term
    }

    /// Swipe-to-delete. (`remove(atOffsets:)` lives in SwiftUI, which a ViewModel doesn't import,
    /// so remove from the highest index down to keep the lower ones valid.)
    /// Opening a result also remembers the search: acting on a search is what makes it count.
    func selectVideo(_ video: Video) {
        remember(searchedQuery)
        selectedVideo = video
    }

    func closeVideo() {
        selectedVideo = nil
    }

    func removeRecents(at offsets: IndexSet) {
        for index in offsets.sorted(by: >) {
            recentSearches.remove(at: index)
        }
    }

    /// Newest first, no duplicates (ignoring case), at most `maxRecents`.
    private func remember(_ term: String) {
        guard !term.isEmpty else { return }
        recentSearches.removeAll { $0.caseInsensitiveCompare(term) == .orderedSame }
        recentSearches.insert(term, at: 0)
        recentSearches = Array(recentSearches.prefix(Self.maxRecents))
    }
}
