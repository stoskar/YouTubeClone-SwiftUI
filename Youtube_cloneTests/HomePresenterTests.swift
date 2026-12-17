//
//  HomePresenterTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// MVP: a test gives the Presenter a fake service and a spy view,
/// then checks which display… calls the Presenter made.
struct HomePresenterTests {
    private let videos = [
        TestData.video(id: "a", category: "Design"),
        TestData.video(id: "b", category: "iOS"),
        TestData.video(id: "c", category: "Design"),
    ]

    @Test func viewDidLoadDisplaysFeedCategoriesAndShorts() async {
        let view = SpyHomeView()
        let presenter = HomePresenter(view: view, videoService: FakeVideoService(videos: videos, shorts: [TestData.short(id: "s")]))

        await presenter.viewDidLoad()

        #expect(view.loadingStates == [true, false])
        #expect(view.videos?.map(\.id) == ["a", "b", "c"])
        #expect(view.categories == ["All", "Design", "iOS"])
        #expect(view.selectedCategory == "All")
        #expect(view.shorts?.count == 1)
        #expect(view.errorMessage == .some(nil))
    }

    @Test func failedLoadDisplaysAnError() async {
        let view = SpyHomeView()
        let presenter = HomePresenter(view: view, videoService: FakeVideoService(shouldFail: true))

        await presenter.viewDidLoad()

        #expect(view.videos == nil)
        #expect(view.errorMessage??.isEmpty == false)
    }

    @Test func selectingACategoryPushesTheFilteredFeed() async {
        let view = SpyHomeView()
        let presenter = HomePresenter(view: view, videoService: FakeVideoService(videos: videos))
        await presenter.viewDidLoad()

        presenter.didSelectCategory("Design")

        #expect(view.videos?.map(\.id) == ["a", "c"])
        #expect(view.selectedCategory == "Design")
    }

    @Test func selectingAndClosingAVideoTellsTheView() {
        let view = SpyHomeView()
        let presenter = HomePresenter(view: view, videoService: FakeVideoService())

        presenter.didSelectVideo(videos[0])
        #expect(view.shownVideo?.id == "a")

        presenter.didCloseVideo()
        #expect(view.didHideVideo)
    }
}
