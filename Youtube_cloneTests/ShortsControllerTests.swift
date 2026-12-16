//
//  ShortsControllerTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct ShortsControllerTests {
    private func loadedController(startShortID: String? = nil) -> ShortsController {
        let controller = ShortsController(startShortID: startShortID)
        controller.loadShorts()
        return controller
    }

    @Test func tappedShortPlaysFirstAndTheRestFollowInOrder() {
        let controller = loadedController(startShortID: "s003")

        #expect(controller.shorts.map(\.id) == ["s003", "s004", "s005", "s001", "s002"])
    }

    @Test func unknownStartShortKeepsTheOriginalOrder() {
        let controller = loadedController(startShortID: "missing")

        #expect(controller.shorts.map(\.id) == ["s001", "s002", "s003", "s004", "s005"])
    }

    @Test func likingAddsOneToTheCountAndClearsDislike() throws {
        let controller = loadedController()
        let short = try #require(controller.shorts.first)
        controller.toggleDislike(short)

        controller.toggleLike(short)

        #expect(controller.isLiked(short))
        #expect(!controller.isDisliked(short))
        #expect(controller.likeCount(for: short) == short.likeCount + 1)
    }

    @Test func likingTwiceRemovesTheLike() throws {
        let controller = loadedController()
        let short = try #require(controller.shorts.first)

        controller.toggleLike(short)
        controller.toggleLike(short)

        #expect(!controller.isLiked(short))
        #expect(controller.likeCount(for: short) == short.likeCount)
    }

    @Test func dislikingClearsLike() throws {
        let controller = loadedController()
        let short = try #require(controller.shorts.first)
        controller.toggleLike(short)

        controller.toggleDislike(short)

        #expect(controller.isDisliked(short))
        #expect(!controller.isLiked(short))
    }

    @Test func subscribeToggles() throws {
        let controller = loadedController()
        let short = try #require(controller.shorts.first)

        controller.toggleSubscribe(short)
        #expect(controller.isSubscribed(short))

        controller.toggleSubscribe(short)
        #expect(!controller.isSubscribed(short))
    }
}
