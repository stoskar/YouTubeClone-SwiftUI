//
//  DomainRuleTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

// Clean Architecture's payoff: business rules live in the Domain as pure code.
// These tests need no fakes, no async and no UI: input in, answer out.

struct ShortReactionTests {
    @Test(arguments: [
        (ShortReaction.none, ShortReaction.liked),
        (.liked, .none),
        (.disliked, .liked),
    ])
    func togglingLike(from start: ShortReaction, to expected: ShortReaction) {
        #expect(start.togglingLike() == expected)
    }

    @Test(arguments: [
        (ShortReaction.none, ShortReaction.disliked),
        (.disliked, .none),
        (.liked, .disliked),
    ])
    func togglingDislike(from start: ShortReaction, to expected: ShortReaction) {
        #expect(start.togglingDislike() == expected)
    }
}

struct FilterVideosByCategoryUseCaseTests {
    private let useCase = FilterVideosByCategoryUseCase()
    private let videos = [
        TestData.video(id: "a", category: "Design"),
        TestData.video(id: "b", category: "iOS"),
        TestData.video(id: "c", category: "Design"),
    ]

    @Test func categoriesStartWithAllAndAreUnique() {
        #expect(useCase.categories(in: videos) == ["All", "Design", "iOS"])
    }

    @Test func noVideosStillOffersAll() {
        #expect(useCase.categories(in: []) == ["All"])
    }

    @Test func filteringByCategoryKeepsOnlyMatches() {
        #expect(useCase.execute(videos, category: "Design").map(\.id) == ["a", "c"])
    }

    @Test func allKeepsEverything() {
        #expect(useCase.execute(videos, category: FilterVideosByCategoryUseCase.allCategory).count == 3)
    }
}

struct FilterSubscriptionVideosUseCaseTests {
    private let videos = [
        TestData.video(id: "today", uploadedToday: true),
        TestData.video(id: "half", watchProgress: 0.5),
        TestData.video(id: "done", watchProgress: 1),
    ]

    @Test(arguments: [
        (SubscriptionFilter.all, ["today", "half", "done"]),
        (.today, ["today"]),
        (.continueWatching, ["half"]),
        (.unwatched, ["today"]),
    ])
    func filterRules(filter: SubscriptionFilter, expectedIDs: [String]) {
        #expect(FilterSubscriptionVideosUseCase().execute(videos, filter: filter).map(\.id) == expectedIDs)
    }
}
