//
//  SelectorTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// Selectors are computed properties on plain state values:
/// build a state by hand, read the selector. Nothing else needed.
struct SelectorTests {
    @Test func homeCategoriesAndFilteredVideos() {
        var state = HomeState()
        state.videos = [
            TestData.video(id: "a", category: "Design"),
            TestData.video(id: "b", category: "iOS"),
            TestData.video(id: "c", category: "Design"),
        ]
        state.selectedCategory = "Design"

        #expect(state.categories == ["All", "Design", "iOS"])
        #expect(state.filteredVideos.map(\.id) == ["a", "c"])
    }

    @Test func shortsAreOrderedFromTheTappedShort() {
        var state = ShortsState()
        state.shorts = ["s1", "s2", "s3"].map { TestData.short(id: $0) }
        state.startShortID = "s2"

        #expect(state.orderedShorts.map(\.id) == ["s2", "s3", "s1"])
    }

    @Test func shortLikeTextCountsYourLike() {
        var state = ShortsState()
        let short = TestData.short(id: "s", likeCount: 999)
        #expect(state.likeText(for: short) == "999")

        state.likedShortIDs = ["s"]

        #expect(state.likeText(for: short) == "1K")
        #expect(state.commentText(for: short) == "1.5K")
    }

    @Test(arguments: [
        (SubscriptionFilter.today, ["today"]),
        (.continueWatching, ["half"]),
        (.unwatched, ["today"]),
    ])
    func subscriptionFilters(filter: SubscriptionFilter, expectedIDs: [String]) {
        var state = SubscriptionsState()
        state.subscribedVideos = [
            TestData.video(id: "today", uploadedToday: true),
            TestData.video(id: "half", watchProgress: 0.5),
            TestData.video(id: "done", watchProgress: 1),
        ]
        state.selectedFilter = filter

        #expect(state.filteredVideos.map(\.id) == expectedIDs)
    }

    @Test func emptyStateHidesWhileLoadingOrOnError() {
        var state = SubscriptionsState()
        #expect(state.showsEmptyState)

        state.isLoading = true
        #expect(!state.showsEmptyState)

        state.isLoading = false
        state.errorMessage = "Oops"
        #expect(!state.showsEmptyState)
    }

    @Test(arguments: [(true, 4, "Private"), (false, 1, "1 video"), (false, 3, "3 videos")])
    func playlistSubtitle(isPrivate: Bool, videoCount: Int, expected: String) {
        let playlist = TestData.playlist(id: "p", videoCount: videoCount, isPrivate: isPrivate)

        #expect(LibraryState().subtitle(for: playlist) == expected)
    }

    @Test(arguments: [(0, "No subscribers"), (1, "1 subscriber"), (1_500, "1.5K subscribers")])
    func subscriberText(count: Int, expected: String) {
        var state = AccountState()
        state.user = TestData.user(subscriberCount: count)

        #expect(state.subscriberText == expected)
    }

    @Test func subscribeButtonTitle() {
        var state = VideoDetailState()
        #expect(state.subscribeButtonTitle == "Subscribe")

        state.isSubscribed = true
        #expect(state.subscribeButtonTitle == "Subscribed")
    }
}
