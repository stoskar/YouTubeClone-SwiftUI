//
//  VideoDetailViewModelTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct VideoDetailViewModelTests {
    private let video = TestData.video(id: "v", channelName: "Figma")

    @Test func subscribedChannelShowsSubscribed() async {
        let viewModel = VideoDetailViewModel(
            video: video,
            channelService: FakeChannelService(channels: [TestData.channel(name: "Figma")])
        )

        await viewModel.load()

        #expect(viewModel.isSubscribed)
        #expect(viewModel.subscribeButtonTitle == "Subscribed")
    }

    @Test func failedChannelLoadKeepsNotSubscribed() async {
        let viewModel = VideoDetailViewModel(video: video, channelService: FakeChannelService(shouldFail: true))

        await viewModel.load()

        #expect(!viewModel.isSubscribed)
        #expect(viewModel.subscribeButtonTitle == "Subscribe")
    }

    @Test func metadataCombinesViewsAndAge() {
        let viewModel = VideoDetailViewModel(video: video, channelService: FakeChannelService())

        #expect(viewModel.metadataText == "1K views · 1 day ago")
    }

    @Test func tappingSubscribeToggles() {
        let viewModel = VideoDetailViewModel(video: video, channelService: FakeChannelService())

        viewModel.toggleSubscribe()

        #expect(viewModel.isSubscribed)
    }

    @Test func openAndCloseChannel() {
        let viewModel = VideoDetailViewModel(video: video, channelService: FakeChannelService())

        viewModel.openChannel()
        #expect(viewModel.isShowingChannel)

        viewModel.closeChannel()
        #expect(!viewModel.isShowingChannel)
    }
}
