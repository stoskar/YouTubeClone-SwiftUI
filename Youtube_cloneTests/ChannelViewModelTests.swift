//
//  ChannelViewModelTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 21/12/26.
//

import Testing
@testable import Youtube_clone

/// The channel page has two data sources, so each test gets two fakes and controls them separately.
struct ChannelViewModelTests {
    private let videos = [
        TestData.video(id: "a", channelName: "Figma"),
        TestData.video(id: "b", channelName: "Swift Studio"),
        TestData.video(id: "c", channelName: "Figma"),
    ]

    private func loadedViewModel(
        channelName: String = "Figma",
        videoService: FakeVideoService? = nil,
        channelService: FakeChannelService = FakeChannelService(channels: [TestData.channel(name: "Figma")])
    ) async -> ChannelViewModel {
        let viewModel = ChannelViewModel(
            channelName: channelName,
            videoService: videoService ?? FakeVideoService(videos: videos),
            channelService: channelService
        )
        await viewModel.load()
        return viewModel
    }

    // MARK: - Content

    @Test func showsOnlyThisChannelsVideos() async {
        let viewModel = await loadedViewModel()

        #expect(viewModel.videos.map(\.id) == ["a", "c"])
    }

    @Test(arguments: [("Figma", "@figma"), ("Swift Studio", "@swiftstudio"), ("Code  Corner", "@codecorner")])
    func handleRemovesSpacesAndCapitals(channelName: String, expected: String) {
        let viewModel = ChannelViewModel(channelName: channelName, videoService: FakeVideoService(), channelService: FakeChannelService())

        #expect(viewModel.handle == expected)
    }

    @Test(arguments: [(0, "0 videos"), (1, "1 video"), (2, "2 videos")])
    func videoCountText(count: Int, expected: String) async {
        let ownVideos = (0..<count).map { TestData.video(id: "v\($0)", channelName: "Figma") }

        let viewModel = await loadedViewModel(videoService: FakeVideoService(videos: ownVideos))

        #expect(viewModel.videoCountText == expected)
    }

    // MARK: - Subscribe

    @Test func subscribedChannelStartsSubscribed() async {
        let viewModel = await loadedViewModel()

        #expect(viewModel.isSubscribed)
        #expect(viewModel.subscribeButtonTitle == "Subscribed")
    }

    @Test func unsubscribedChannelStartsNotSubscribed() async {
        let viewModel = await loadedViewModel(channelName: "Travel Daily")

        #expect(!viewModel.isSubscribed)
        #expect(viewModel.subscribeButtonTitle == "Subscribe")
    }

    @Test func tappingSubscribeToggles() async {
        let viewModel = await loadedViewModel(channelName: "Travel Daily")

        viewModel.toggleSubscribe()
        #expect(viewModel.subscribeButtonTitle == "Subscribed")

        viewModel.toggleSubscribe()
        #expect(viewModel.subscribeButtonTitle == "Subscribe")
    }

    // MARK: - Failures: each service fails differently

    @Test func failedVideosShowAnErrorButStillCheckSubscription() async {
        let viewModel = await loadedViewModel(videoService: FakeVideoService(shouldFail: true))

        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.videos.isEmpty)
        #expect(viewModel.isSubscribed)
    }

    @Test func failedSubscriptionsAreQuiet() async {
        let viewModel = await loadedViewModel(channelService: FakeChannelService(shouldFail: true))

        #expect(viewModel.videos.count == 2)
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.subscribeButtonTitle == "Subscribe")
    }

    @Test func isNotLoadingAfterLoad() async {
        let viewModel = await loadedViewModel()

        #expect(!viewModel.isLoading)
    }
}
