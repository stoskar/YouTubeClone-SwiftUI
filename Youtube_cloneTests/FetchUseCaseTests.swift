//
//  FetchUseCaseTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// Use cases that read data get a fake repository, so the rule they apply
/// is tested without touching JSON files.
struct FetchUseCaseTests {
    @Test func homeFeedReturnsVideosAndShorts() async throws {
        let useCase = FetchHomeFeedUseCase(videoRepository: FakeVideoRepository(
            videos: [TestData.video(id: "v")],
            shorts: [TestData.short(id: "s")]
        ))

        let feed = try await useCase.execute()

        #expect(feed.videos.map(\.id) == ["v"])
        #expect(feed.shorts.map(\.id) == ["s"])
    }

    @Test func homeFeedPassesRepositoryErrorsOn() async {
        let useCase = FetchHomeFeedUseCase(videoRepository: FakeVideoRepository(shouldFail: true))

        await #expect(throws: TestError.self) {
            try await useCase.execute()
        }
    }

    @Test func shortsStartAtTheTappedShort() async throws {
        let useCase = FetchShortsUseCase(videoRepository: FakeVideoRepository(
            shorts: ["s1", "s2", "s3"].map { TestData.short(id: $0) }
        ))

        let shorts = try await useCase.execute(startingAt: "s2")

        #expect(shorts.map(\.id) == ["s2", "s3", "s1"])
    }

    @Test func subscriptionsKeepOnlyVideosFromSubscribedChannels() async throws {
        let useCase = FetchSubscriptionsUseCase(
            videoRepository: FakeVideoRepository(videos: [
                TestData.video(id: "mine", channelName: "Figma"),
                TestData.video(id: "other", channelName: "Elsewhere"),
            ]),
            channelRepository: FakeChannelRepository(channels: [TestData.channel(name: "Figma")])
        )

        let feed = try await useCase.execute()

        #expect(feed.channels.map(\.name) == ["Figma"])
        #expect(feed.videos.map(\.id) == ["mine"])
    }

    @Test func libraryHistoryHoldsOnlyWatchedVideos() async throws {
        let useCase = FetchLibraryUseCase(
            videoRepository: FakeVideoRepository(
                videos: [TestData.video(id: "seen", watchProgress: 0.2), TestData.video(id: "new")],
                shorts: [TestData.short(id: "s1"), TestData.short(id: "s2")]
            ),
            playlistRepository: FakePlaylistRepository(playlists: [TestData.playlist(id: "p", videoCount: 1)])
        )

        let library = try await useCase.execute()

        #expect(library.historyVideos.map(\.id) == ["seen"])
        #expect(library.watchedShortsCount == 2)
        #expect(library.playlists.count == 1)
    }

    @Test(arguments: [("Figma", true), ("Elsewhere", false)])
    func checkSubscription(channelName: String, expected: Bool) async throws {
        let useCase = CheckSubscriptionUseCase(
            channelRepository: FakeChannelRepository(channels: [TestData.channel(name: "Figma")])
        )

        let isSubscribed = try await useCase.execute(for: TestData.video(id: "v", channelName: channelName))

        #expect(isSubscribed == expected)
    }
}
