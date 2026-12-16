//
//  VideoDetailControllerTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct VideoDetailControllerTests {
    private func video(channelName: String) -> Video {
        Video(
            id: "v",
            title: "Test",
            channelName: channelName,
            views: "1K views",
            uploadedAgo: "1 day ago",
            duration: "1:00",
            category: "Test",
            uploadedToday: false,
            watchProgress: 0
        )
    }

    @Test func subscribedChannelStartsSubscribed() {
        let controller = VideoDetailController(video: video(channelName: "Figma"))

        controller.loadSubscriptionState()

        #expect(controller.isSubscribed)
    }

    @Test func unknownChannelStartsNotSubscribed() {
        let controller = VideoDetailController(video: video(channelName: "Travel Daily"))

        controller.loadSubscriptionState()

        #expect(!controller.isSubscribed)
    }

    @Test func tappingSubscribeToggles() {
        let controller = VideoDetailController(video: video(channelName: "Travel Daily"))

        controller.didTapSubscribe()

        #expect(controller.isSubscribed)
    }
}
