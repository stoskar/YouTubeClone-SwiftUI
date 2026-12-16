//
//  LibraryAndAccountControllerTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct LibraryControllerTests {
    @Test func historyHoldsOnlyWatchedVideos() {
        let controller = LibraryController()

        controller.loadContent()

        #expect(controller.historyVideos.map(\.id) == ["v001", "v002", "v007", "v008"])
        #expect(controller.watchedShortsCount == 5)
        #expect(controller.playlists.count == 4)
    }

    @Test(arguments: [
        (true, 4, "Private"),
        (false, 1, "1 video"),
        (false, 3, "3 videos"),
    ])
    func playlistSubtitle(isPrivate: Bool, videoCount: Int, expected: String) {
        let playlist = Playlist(
            id: "p",
            title: "Test",
            videoIDs: Array(repeating: "v", count: videoCount),
            isPrivate: isPrivate,
            isLikedVideos: false
        )

        #expect(LibraryController().subtitle(for: playlist) == expected)
    }
}

struct AccountControllerTests {
    @Test func loadUserReadsTheMockAccount() {
        let controller = AccountController()

        controller.loadUser()

        #expect(controller.user?.name == "Kola Bear")
        #expect(controller.subscriberText == "No subscribers")
    }

    @Test func subscriberTextIsEmptyBeforeLoading() {
        #expect(AccountController().subscriberText == "")
    }

    @Test func profileTapOpensAndCloseHidesTheSwitcher() {
        let controller = AccountController()

        controller.didTapProfile()
        #expect(controller.isShowingSwitcher)

        controller.didCloseSwitcher()
        #expect(!controller.isShowingSwitcher)
    }
}
