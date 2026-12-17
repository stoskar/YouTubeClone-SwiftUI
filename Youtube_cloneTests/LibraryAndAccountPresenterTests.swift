//
//  LibraryAndAccountPresenterTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct LibraryPresenterTests {
    @Test func viewDidLoadDisplaysHistoryAndPlaylistItems() async {
        let view = SpyLibraryView()
        let presenter = LibraryPresenter(
            view: view,
            videoService: FakeVideoService(
                videos: [TestData.video(id: "seen", watchProgress: 0.3), TestData.video(id: "new")],
                shorts: [TestData.short(id: "s1"), TestData.short(id: "s2")]
            ),
            playlistService: FakePlaylistService(playlists: [
                TestData.playlist(id: "private", videoCount: 4, isPrivate: true),
                TestData.playlist(id: "one", videoCount: 1),
                TestData.playlist(id: "three", videoCount: 3),
            ])
        )

        await presenter.viewDidLoad()

        #expect(view.history.map(\.id) == ["seen"])
        #expect(view.shortsSubtitle == "2 watched")
        #expect(view.playlists.map(\.subtitle) == ["Private", "1 video", "3 videos"])
        #expect(view.playlists.map(\.videoCount) == [4, 1, 3])
    }
}

struct AccountPresenterTests {
    @Test(arguments: [(0, "No subscribers"), (1, "1 subscriber"), (1_500, "1.5K subscribers")])
    func displaysFormattedSubscriberText(count: Int, expected: String) async {
        let view = SpyAccountView()
        let presenter = AccountPresenter(view: view, userService: FakeUserService(user: TestData.user(subscriberCount: count)))

        await presenter.viewDidLoad()

        #expect(view.user?.name == "Test User")
        #expect(view.subscriberText == expected)
    }

    @Test func failedLoadDisplaysAnError() async {
        let view = SpyAccountView()
        let presenter = AccountPresenter(view: view, userService: FakeUserService(shouldFail: true))

        await presenter.viewDidLoad()

        #expect(view.user == nil)
        #expect(view.errorMessage != nil)
    }

    @Test func profileTapShowsAndCloseHidesTheSwitcher() {
        let view = SpyAccountView()
        let presenter = AccountPresenter(view: view, userService: FakeUserService())

        presenter.didTapProfile()
        #expect(view.isShowingSwitcher)

        presenter.didCloseSwitcher()
        #expect(!view.isShowingSwitcher)
    }
}
