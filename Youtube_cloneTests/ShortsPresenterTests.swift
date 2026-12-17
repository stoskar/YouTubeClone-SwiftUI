//
//  ShortsPresenterTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct ShortsPresenterTests {
    private let shorts = ["s1", "s2", "s3"].map { TestData.short(id: $0) }

    @Test func tappedShortIsDisplayedFirst() async {
        let view = SpyShortsView()
        let presenter = ShortsPresenter(view: view, startShortID: "s3", videoService: FakeVideoService(shorts: shorts))

        await presenter.viewDidLoad()

        #expect(view.items.map(\.id) == ["s3", "s1", "s2"])
    }

    @Test func likingPushesUpdatedItemWithFormattedCount() async throws {
        let view = SpyShortsView()
        let presenter = ShortsPresenter(view: view, videoService: FakeVideoService(shorts: shorts))
        await presenter.viewDidLoad()

        presenter.didTapLike(shorts[0])

        let item = try #require(view.items.first)
        #expect(item.isLiked)
        #expect(item.likeText == "1K")
        #expect(item.commentText == "1.5K")
    }

    @Test func dislikingAfterLikingClearsTheLike() async throws {
        let view = SpyShortsView()
        let presenter = ShortsPresenter(view: view, videoService: FakeVideoService(shorts: shorts))
        await presenter.viewDidLoad()

        presenter.didTapLike(shorts[0])
        presenter.didTapDislike(shorts[0])

        let item = try #require(view.items.first)
        #expect(item.isDisliked)
        #expect(!item.isLiked)
    }

    @Test func subscribingMarksEveryShortFromThatChannel() async {
        let view = SpyShortsView()
        let sameChannel = [TestData.short(id: "a", channelHandle: "@one"), TestData.short(id: "b", channelHandle: "@one")]
        let presenter = ShortsPresenter(view: view, videoService: FakeVideoService(shorts: sameChannel))
        await presenter.viewDidLoad()

        presenter.didTapSubscribe(sameChannel[0])

        #expect(view.items.allSatisfy { $0.isSubscribed })
    }
}
