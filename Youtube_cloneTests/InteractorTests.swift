//
//  InteractorTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// VIPER: an Interactor is tested with a fake service in and a spy output out.
/// No view, no presenter, no formatting: only data and business rules.
struct InteractorTests {
    @Test func homeReportsTheFeed() async {
        let output = SpyHomeOutput()
        let interactor = HomeInteractor(videoService: FakeVideoService(
            videos: [TestData.video(id: "v")],
            shorts: [TestData.short(id: "s")]
        ))
        interactor.presenter = output

        await interactor.fetchFeed()

        #expect(output.videos?.map(\.id) == ["v"])
        #expect(output.shorts?.map(\.id) == ["s"])
        #expect(output.error == nil)
    }

    @Test func homeReportsFailure() async {
        let output = SpyHomeOutput()
        let interactor = HomeInteractor(videoService: FakeVideoService(shouldFail: true))
        interactor.presenter = output

        await interactor.fetchFeed()

        #expect(output.videos == nil)
        #expect(output.error is TestError)
    }

    @Test func shortsStartAtTheTappedShort() async {
        let output = SpyShortsOutput()
        let interactor = ShortsInteractor(
            startShortID: "s3",
            videoService: FakeVideoService(shorts: ["s1", "s2", "s3"].map { TestData.short(id: $0) })
        )
        interactor.presenter = output

        await interactor.fetchShorts()

        #expect(output.shorts?.map(\.id) == ["s3", "s1", "s2"])
    }

    @Test func subscriptionsKeepOnlySubscribedChannels() async {
        let output = SpySubscriptionsOutput()
        let interactor = SubscriptionsInteractor(
            videoService: FakeVideoService(videos: [
                TestData.video(id: "mine", channelName: "Figma"),
                TestData.video(id: "other", channelName: "Elsewhere"),
            ]),
            channelService: FakeChannelService(channels: [TestData.channel(name: "Figma")])
        )
        interactor.presenter = output

        await interactor.fetchSubscriptions()

        #expect(output.videos?.map(\.id) == ["mine"])
    }

    @Test func libraryHistoryHoldsOnlyWatchedVideos() async {
        let output = SpyLibraryOutput()
        let interactor = LibraryInteractor(
            videoService: FakeVideoService(
                videos: [TestData.video(id: "seen", watchProgress: 0.1), TestData.video(id: "new")],
                shorts: [TestData.short(id: "s")]
            ),
            playlistService: FakePlaylistService(playlists: [TestData.playlist(id: "p", videoCount: 2)])
        )
        interactor.presenter = output

        await interactor.fetchLibrary()

        #expect(output.history?.map(\.id) == ["seen"])
        #expect(output.watchedShortsCount == 1)
        #expect(output.playlists?.count == 1)
    }

    @Test func accountReportsUserOrFailure() async {
        let output = SpyAccountOutput()
        let interactor = AccountInteractor(userService: FakeUserService())
        interactor.presenter = output
        await interactor.fetchCurrentUser()
        #expect(output.user?.name == "Test User")

        let failingOutput = SpyAccountOutput()
        let failingInteractor = AccountInteractor(userService: FakeUserService(shouldFail: true))
        failingInteractor.presenter = failingOutput
        await failingInteractor.fetchCurrentUser()
        #expect(failingOutput.error != nil)
    }

    @Test func videoDetailReportsSubscriptionOrStaysQuietOnFailure() async {
        let video = TestData.video(id: "v", channelName: "Figma")

        let output = SpyVideoDetailOutput()
        let interactor = VideoDetailInteractor(video: video, channelService: FakeChannelService(channels: [TestData.channel(name: "Figma")]))
        interactor.presenter = output
        await interactor.fetchSubscriptionState()
        #expect(output.isSubscribed == true)

        let quietOutput = SpyVideoDetailOutput()
        let failingInteractor = VideoDetailInteractor(video: video, channelService: FakeChannelService(shouldFail: true))
        failingInteractor.presenter = quietOutput
        await failingInteractor.fetchSubscriptionState()
        #expect(quietOutput.isSubscribed == nil)
    }
}
