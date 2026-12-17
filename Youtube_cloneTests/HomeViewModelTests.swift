//
//  HomeViewModelTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// MVVM: the ViewModel takes its service in init, so each test passes a fake
/// with exactly the data it needs. Tests read the ViewModel's properties directly.
struct HomeViewModelTests {
    private let videos = [
        TestData.video(id: "a", category: "Design"),
        TestData.video(id: "b", category: "iOS"),
        TestData.video(id: "c", category: "Design"),
    ]

    @Test func loadFillsVideosAndShorts() async {
        let viewModel = HomeViewModel(videoService: FakeVideoService(videos: videos, shorts: [TestData.short(id: "s")]))

        await viewModel.load()

        #expect(viewModel.videos.count == 3)
        #expect(viewModel.shorts.count == 1)
        #expect(viewModel.errorMessage == nil)
        #expect(!viewModel.isLoading)
    }

    @Test func failedLoadShowsAnError() async {
        let viewModel = HomeViewModel(videoService: FakeVideoService(shouldFail: true))

        await viewModel.load()

        #expect(viewModel.videos.isEmpty)
        #expect(viewModel.errorMessage != nil)
    }

    @Test func categoriesAreUniqueInFirstSeenOrder() async {
        let viewModel = HomeViewModel(videoService: FakeVideoService(videos: videos))

        await viewModel.load()

        #expect(viewModel.categories == ["All", "Design", "iOS"])
    }

    @Test func selectingACategoryFiltersTheFeed() async {
        let viewModel = HomeViewModel(videoService: FakeVideoService(videos: videos))
        await viewModel.load()

        viewModel.selectCategory("Design")

        #expect(viewModel.filteredVideos.map(\.id) == ["a", "c"])
    }

    @Test func selectingAndClosingAVideoUpdatesSelection() {
        let viewModel = HomeViewModel(videoService: FakeVideoService())
        let video = TestData.video(id: "a")

        viewModel.selectVideo(video)
        #expect(viewModel.selectedVideo?.id == "a")

        viewModel.closeVideo()
        #expect(viewModel.selectedVideo == nil)
    }
}
