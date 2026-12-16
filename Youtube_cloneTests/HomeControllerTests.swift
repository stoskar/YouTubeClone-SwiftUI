//
//  HomeControllerTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// MVC: HomeController reads videos.json from the bundle itself and has no way
/// to take fake data, so these tests depend on the real mock files.
/// Change the JSON and they break: that is the cost of not injecting dependencies.
struct HomeControllerTests {
    private func loadedController() -> HomeController {
        let controller = HomeController()
        controller.loadContent()
        return controller
    }

    @Test func loadContentFillsVideosAndShorts() {
        let controller = loadedController()

        #expect(controller.videos.count == 9)
        #expect(controller.shorts.count == 5)
        #expect(controller.errorMessage == nil)
    }

    @Test func categoriesStartWithAllAndHaveNoDuplicates() {
        let controller = loadedController()

        #expect(controller.categories == ["All", "Design", "SwiftUI", "iOS", "Art", "Travel"])
    }

    @Test func selectingACategoryFiltersTheFeed() {
        let controller = loadedController()

        controller.didSelectCategory("Design")

        #expect(controller.filteredVideos.map(\.id) == ["v001", "v005", "v006"])
    }

    @Test func selectingAllShowsEveryVideo() {
        let controller = loadedController()
        controller.didSelectCategory("Design")

        controller.didSelectCategory("All")

        #expect(controller.filteredVideos.count == controller.videos.count)
    }

    @Test func selectingAndClosingAVideoUpdatesSelection() throws {
        let controller = loadedController()
        let video = try #require(controller.videos.first)

        controller.didSelectVideo(video)
        #expect(controller.selectedVideo?.id == video.id)

        controller.didCloseVideo()
        #expect(controller.selectedVideo == nil)
    }
}
