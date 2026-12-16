//
//  SubscriptionsControllerTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct SubscriptionsControllerTests {
    private func loadedController() -> SubscriptionsController {
        let controller = SubscriptionsController()
        controller.loadContent()
        return controller
    }

    @Test func onlyVideosFromSubscribedChannelsAreShown() {
        let controller = loadedController()

        #expect(controller.channels.count == 5)
        // v009 is from "Travel Daily", which isn't in channels.json.
        #expect(!controller.subscribedVideos.contains { $0.id == "v009" })
        #expect(controller.subscribedVideos.count == 8)
    }

    @Test(arguments: [
        (SubscriptionFilter.all, ["v001", "v002", "v003", "v004", "v005", "v006", "v007", "v008"]),
        (.today, ["v006", "v007"]),
        (.continueWatching, ["v001", "v007", "v008"]),
        (.unwatched, ["v003", "v004", "v005", "v006"]),
    ])
    func filterShowsTheRightVideos(filter: SubscriptionFilter, expectedIDs: [String]) {
        let controller = loadedController()

        controller.didSelectFilter(filter)

        #expect(controller.filteredVideos.map(\.id) == expectedIDs)
    }
}
