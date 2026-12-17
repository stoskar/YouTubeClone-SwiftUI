//
//  SearchViewModelTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 17/12/26.
//

import Foundation
import Testing
@testable import Youtube_clone

struct SearchViewModelTests {
    private let videos = [
        TestData.video(id: "a", title: "Auto Layout Basics", channelName: "Figma"),
        TestData.video(id: "b", title: "SwiftUI Stacks", channelName: "Swift Studio"),
        TestData.video(id: "c", title: "Prototyping Tips", channelName: "Figma"),
    ]

    private static let exampleRecents = ["swiftui animation", "figma auto layout", "ios 27 features"]

    /// `debounce: .zero` makes `queryChanged()` finish at once, so tests never wait.
    private func loadedViewModel(
        debounce: Duration = .zero,
        recentStore: FakeRecentSearchStore = FakeRecentSearchStore(Self.exampleRecents)
    ) async -> SearchViewModel {
        let viewModel = SearchViewModel(
            videoService: FakeVideoService(videos: videos),
            recentStore: recentStore,
            debounce: debounce
        )
        await viewModel.load()
        return viewModel
    }

    /// Types into the field and lets the (zero) debounce run, like the View's `.task(id:)`.
    private func type(_ text: String, into viewModel: SearchViewModel) async {
        viewModel.query = text
        await viewModel.queryChanged()
    }

    // MARK: - Searching

    @Test func startsShowingRecents() async {
        let viewModel = await loadedViewModel()

        #expect(viewModel.isShowingRecents)
        #expect(viewModel.results.isEmpty)
        #expect(!viewModel.recentSearches.isEmpty)
    }

    @Test(arguments: [("FIGMA", ["a", "c"]), ("layout", ["a"]), ("swift", ["b"])])
    func matchesTitleOrChannelIgnoringCase(query: String, expectedIDs: [String]) async {
        let viewModel = await loadedViewModel()

        await type(query, into: viewModel)

        #expect(viewModel.results.map(\.id) == expectedIDs)
    }

    @Test func trimsSpaces() async {
        let viewModel = await loadedViewModel()

        await type("  figma  ", into: viewModel)
        #expect(viewModel.searchedQuery == "figma")
        #expect(viewModel.results.count == 2)

        await type("   ", into: viewModel)
        #expect(viewModel.isShowingRecents)
    }

    @Test func noResultsOnlyAfterSearching() async {
        let viewModel = await loadedViewModel()

        viewModel.query = "zzz"
        #expect(!viewModel.showsNoResults) // still inside the pause

        await viewModel.queryChanged()
        #expect(viewModel.showsNoResults)
    }

    // MARK: - Debounce

    @Test func debounceWaitsBeforeSearching() async {
        let viewModel = await loadedViewModel()

        viewModel.query = "figma"

        #expect(viewModel.isSearching)
        #expect(viewModel.results.isEmpty)
    }

    @Test func cancelledKeystrokeDoesNotSearch() async {
        let viewModel = await loadedViewModel(debounce: .seconds(60))
        viewModel.query = "figma"

        // What .task(id:) does when another key is pressed: cancel the waiting call.
        let pending = Task { await viewModel.queryChanged() }
        pending.cancel()
        await pending.value

        #expect(viewModel.searchedQuery.isEmpty)
        #expect(viewModel.isSearching)
    }

    @Test func clearResetsInstantly() async {
        let viewModel = await loadedViewModel()
        await type("figma", into: viewModel)

        viewModel.clearQuery()

        #expect(viewModel.query.isEmpty)
        #expect(viewModel.searchedQuery.isEmpty)
        #expect(viewModel.isShowingRecents)
    }

    // MARK: - Recent searches

    @Test func submitSearchesAndRemembers() async {
        let viewModel = await loadedViewModel(debounce: .seconds(60))
        viewModel.query = "prototyping"

        viewModel.submit()

        #expect(viewModel.results.map(\.id) == ["c"])
        #expect(viewModel.recentSearches.first == "prototyping")
    }

    @Test func recentsHaveNoDuplicatesIgnoringCase() async {
        let viewModel = await loadedViewModel()
        let countBefore = viewModel.recentSearches.count

        viewModel.query = "Figma Auto Layout"
        viewModel.submit()

        #expect(viewModel.recentSearches.first == "Figma Auto Layout")
        #expect(viewModel.recentSearches.count == countBefore)
    }

    @Test func recentsKeepAtMostTen() async {
        let viewModel = await loadedViewModel()

        for number in 1...12 {
            viewModel.query = "search \(number)"
            viewModel.submit()
        }

        #expect(viewModel.recentSearches.count == 10)
        #expect(viewModel.recentSearches.first == "search 12")
        #expect(viewModel.recentSearches.last == "search 3")
    }

    @Test func selectRecentSearchesAtOnce() async {
        let viewModel = await loadedViewModel(debounce: .seconds(60))

        viewModel.selectRecent("figma")

        #expect(viewModel.query == "figma")
        #expect(viewModel.results.count == 2)
        #expect(viewModel.recentSearches.first == "figma")
    }

    @Test func fillQueryDoesNotSearch() async {
        let viewModel = await loadedViewModel(debounce: .seconds(60))
        let recentsBefore = viewModel.recentSearches

        viewModel.fillQuery(with: "figma")

        #expect(viewModel.query == "figma")
        #expect(viewModel.searchedQuery.isEmpty)
        #expect(viewModel.recentSearches == recentsBefore)
    }

    @Test func removeRecentsAtSeveralOffsets() async {
        let viewModel = await loadedViewModel()
        let recents = viewModel.recentSearches // three examples

        viewModel.removeRecents(at: IndexSet([0, 2]))

        #expect(viewModel.recentSearches == [recents[1]])
    }

    // MARK: - Saving recent searches

    @Test func recentsLoadFromTheStore() async {
        let viewModel = await loadedViewModel(recentStore: FakeRecentSearchStore(["saved earlier"]))

        #expect(viewModel.recentSearches == ["saved earlier"])
    }

    @Test func loadingDoesNotSaveStraightBack() async {
        let store = FakeRecentSearchStore(["saved earlier"])

        _ = await loadedViewModel(recentStore: store)

        #expect(store.saved.isEmpty)
    }

    @Test func changesAreSaved() async {
        let store = FakeRecentSearchStore(["old"])
        let viewModel = await loadedViewModel(recentStore: store)

        viewModel.query = "figma"
        viewModel.submit()
        #expect(store.stored == ["figma", "old"])

        viewModel.removeRecents(at: IndexSet([1]))
        #expect(store.stored == ["figma"])
    }

    @Test func userDefaultsStoreRoundTrip() throws {
        // A throwaway settings file, so the test never touches the app's real UserDefaults.
        let suiteName = "SearchViewModelTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let store = UserDefaultsRecentSearchStore(defaults: defaults)

        #expect(store.load().isEmpty)

        store.save(["figma", "swiftui"])

        #expect(UserDefaultsRecentSearchStore(defaults: defaults).load() == ["figma", "swiftui"])
    }

    // MARK: - Opening a result

    @Test func selectingAResultOpensItAndRemembersTheSearch() async {
        let viewModel = await loadedViewModel()
        await type("figma", into: viewModel)

        viewModel.selectVideo(videos[0])

        #expect(viewModel.selectedVideo?.id == "a")
        #expect(viewModel.recentSearches.first == "figma")
    }

    @Test func closingTheVideoClearsTheSelection() async {
        let viewModel = await loadedViewModel()
        viewModel.selectVideo(videos[0])

        viewModel.closeVideo()

        #expect(viewModel.selectedVideo == nil)
    }

    // MARK: - Loading

    @Test func failedLoadShowsError() async {
        let viewModel = SearchViewModel(
            videoService: FakeVideoService(shouldFail: true),
            recentStore: FakeRecentSearchStore(),
            debounce: .zero
        )

        await viewModel.load()

        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.videos.isEmpty)
    }
}
