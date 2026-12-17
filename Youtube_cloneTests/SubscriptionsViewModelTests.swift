//
//  SubscriptionsViewModelTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct SubscriptionsViewModelTests {
    private let videos = [
        TestData.video(id: "today", channelName: "Figma", uploadedToday: true),
        TestData.video(id: "half", channelName: "Figma", watchProgress: 0.5),
        TestData.video(id: "done", channelName: "Figma", watchProgress: 1),
        TestData.video(id: "other", channelName: "Not Subscribed"),
    ]

    private func loadedViewModel() async -> SubscriptionsViewModel {
        let viewModel = SubscriptionsViewModel(
            videoService: FakeVideoService(videos: videos),
            channelService: FakeChannelService(channels: [TestData.channel(name: "Figma")])
        )
        await viewModel.load()
        return viewModel
    }

    @Test func onlySubscribedChannelsAreShown() async {
        let viewModel = await loadedViewModel()

        #expect(viewModel.subscribedVideos.map(\.id) == ["today", "half", "done"])
    }

    @Test(arguments: [
        (SubscriptionFilter.today, ["today"]),
        (.continueWatching, ["half"]),
        (.unwatched, ["today"]),
    ])
    func filterShowsTheRightVideos(filter: SubscriptionFilter, expectedIDs: [String]) async {
        let viewModel = await loadedViewModel()

        viewModel.selectFilter(filter)

        #expect(viewModel.filteredVideos.map(\.id) == expectedIDs)
    }

    @Test func emptyFilterResultShowsEmptyState() async {
        let viewModel = SubscriptionsViewModel(
            videoService: FakeVideoService(videos: [TestData.video(id: "x", channelName: "Figma")]),
            channelService: FakeChannelService(channels: [TestData.channel(name: "Figma")])
        )
        await viewModel.load()

        viewModel.selectFilter(.today)

        #expect(viewModel.showsEmptyState)
    }

    @Test func failedLoadShowsAnErrorAndNoEmptyState() async {
        let viewModel = SubscriptionsViewModel(
            videoService: FakeVideoService(),
            channelService: FakeChannelService(shouldFail: true)
        )

        await viewModel.load()

        #expect(viewModel.errorMessage != nil)
        #expect(!viewModel.showsEmptyState)
    }

    @Test func selectAndCloseChannel() async {
        let viewModel = await loadedViewModel()
        let channel = TestData.channel(name: "Figma")

        viewModel.selectChannel(channel)
        #expect(viewModel.selectedChannel?.name == "Figma")

        viewModel.closeChannel()
        #expect(viewModel.selectedChannel == nil)
    }
}
