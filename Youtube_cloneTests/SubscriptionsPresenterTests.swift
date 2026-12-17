//
//  SubscriptionsPresenterTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct SubscriptionsPresenterTests {
    private let videos = [
        TestData.video(id: "today", channelName: "Figma", uploadedToday: true),
        TestData.video(id: "half", channelName: "Figma", watchProgress: 0.5),
        TestData.video(id: "other", channelName: "Not Subscribed"),
    ]

    private func loadedPresenter(view: SpySubscriptionsView) async -> SubscriptionsPresenter {
        let presenter = SubscriptionsPresenter(
            view: view,
            videoService: FakeVideoService(videos: videos),
            channelService: FakeChannelService(channels: [TestData.channel(name: "Figma")])
        )
        await presenter.viewDidLoad()
        return presenter
    }

    @Test func viewDidLoadDisplaysOnlySubscribedVideos() async {
        let view = SpySubscriptionsView()

        _ = await loadedPresenter(view: view)

        #expect(view.channels.map(\.name) == ["Figma"])
        #expect(view.selectedFilter == .all)
        #expect(view.videos.map(\.id) == ["today", "half"])
        #expect(view.emptyMessage == nil)
    }

    @Test func selectingAFilterPushesFilterAndVideos() async {
        let view = SpySubscriptionsView()
        let presenter = await loadedPresenter(view: view)

        presenter.didSelectFilter(.continueWatching)

        #expect(view.selectedFilter == .continueWatching)
        #expect(view.videos.map(\.id) == ["half"])
    }

    @Test func emptyResultSendsAnEmptyMessage() async {
        let view = SpySubscriptionsView()
        let presenter = SubscriptionsPresenter(
            view: view,
            videoService: FakeVideoService(videos: [TestData.video(id: "x", channelName: "Figma")]),
            channelService: FakeChannelService(channels: [TestData.channel(name: "Figma")])
        )
        await presenter.viewDidLoad()

        presenter.didSelectFilter(.today)

        #expect(view.videos.isEmpty)
        #expect(view.emptyMessage == "No videos here yet")
    }

    @Test func failedLoadDisplaysAnError() async {
        let view = SpySubscriptionsView()
        let presenter = SubscriptionsPresenter(
            view: view,
            videoService: FakeVideoService(),
            channelService: FakeChannelService(shouldFail: true)
        )

        await presenter.viewDidLoad()

        #expect(view.errorMessage != nil)
    }
}
