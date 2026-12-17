//
//  VideoDetailPresenterTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct VideoDetailPresenterTests {
    private let video = TestData.video(id: "v", channelName: "Figma")

    @Test func prepareViewPushesMetadataAndDefaultSubscription() {
        let view = SpyVideoDetailView()
        let presenter = VideoDetailPresenter(view: view, video: video, channelService: FakeChannelService())

        presenter.prepareView()

        #expect(view.metadata == "1K views · 1 day ago")
        #expect(view.isSubscribed == false)
        #expect(view.buttonTitle == "Subscribe")
    }

    @Test func subscribedChannelIsDisplayedAsSubscribed() async {
        let view = SpyVideoDetailView()
        let presenter = VideoDetailPresenter(
            view: view,
            video: video,
            channelService: FakeChannelService(channels: [TestData.channel(name: "Figma")])
        )

        await presenter.viewDidLoad()

        #expect(view.isSubscribed == true)
        #expect(view.buttonTitle == "Subscribed")
    }

    @Test func failedChannelLoadPushesNothing() async {
        let view = SpyVideoDetailView()
        let presenter = VideoDetailPresenter(view: view, video: video, channelService: FakeChannelService(shouldFail: true))

        await presenter.viewDidLoad()

        #expect(view.isSubscribed == nil)
    }

    @Test func tappingSubscribeTogglesTheButton() {
        let view = SpyVideoDetailView()
        let presenter = VideoDetailPresenter(view: view, video: video, channelService: FakeChannelService())

        presenter.didTapSubscribe()

        #expect(view.buttonTitle == "Subscribed")
    }
}
