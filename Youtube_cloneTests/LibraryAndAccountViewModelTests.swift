//
//  LibraryAndAccountViewModelTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct LibraryViewModelTests {
    @Test func historyHoldsOnlyWatchedVideos() async {
        let viewModel = LibraryViewModel(
            videoService: FakeVideoService(
                videos: [TestData.video(id: "seen", watchProgress: 0.3), TestData.video(id: "new")],
                shorts: [TestData.short(id: "s1"), TestData.short(id: "s2")]
            ),
            playlistService: FakePlaylistService(playlists: [TestData.playlist(id: "p", videoCount: 2)])
        )

        await viewModel.load()

        #expect(viewModel.historyVideos.map(\.id) == ["seen"])
        #expect(viewModel.watchedShortsText == "2 watched")
        #expect(viewModel.playlists.count == 1)
    }

    @Test(arguments: [(true, 4, "Private"), (false, 1, "1 video"), (false, 3, "3 videos")])
    func playlistSubtitle(isPrivate: Bool, videoCount: Int, expected: String) {
        let viewModel = LibraryViewModel(videoService: FakeVideoService(), playlistService: FakePlaylistService())
        let playlist = TestData.playlist(id: "p", videoCount: videoCount, isPrivate: isPrivate)

        #expect(viewModel.subtitle(for: playlist) == expected)
    }
}

struct AccountViewModelTests {
    @Test(arguments: [(0, "No subscribers"), (1, "1 subscriber"), (1_500, "1.5K subscribers")])
    func subscriberText(count: Int, expected: String) async {
        let viewModel = AccountViewModel(userService: FakeUserService(user: TestData.user(subscriberCount: count)))

        await viewModel.load()

        #expect(viewModel.subscriberText == expected)
    }

    @Test func loadedUserFillsNameAndHandle() async {
        let viewModel = AccountViewModel(userService: FakeUserService())

        await viewModel.load()

        #expect(viewModel.nameText == "Test User")
        #expect(viewModel.handleText == "@test")
    }

    @Test func failedLoadShowsAnError() async {
        let viewModel = AccountViewModel(userService: FakeUserService(shouldFail: true))

        await viewModel.load()

        #expect(viewModel.errorMessage != nil)
        #expect(viewModel.nameText == "")
    }
}
