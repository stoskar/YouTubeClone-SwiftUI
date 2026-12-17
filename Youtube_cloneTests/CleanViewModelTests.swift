//
//  CleanViewModelTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// ViewModels only hold presentation logic now. The composition root makes it easy
/// to build them on fake repositories: swap the repository, keep everything else real.
struct CleanViewModelTests {
    private func dependencies(
        videos: [Video] = [],
        shorts: [Short] = [],
        channels: [Channel] = [],
        user: User = TestData.user(),
        failing: Bool = false
    ) -> AppDependencies {
        AppDependencies(
            videoRepository: FakeVideoRepository(videos: videos, shorts: shorts, shouldFail: failing),
            channelRepository: FakeChannelRepository(channels: channels, shouldFail: failing),
            playlistRepository: FakePlaylistRepository(),
            userRepository: FakeUserRepository(user: user, shouldFail: failing)
        )
    }

    @Test func homeLoadsAndFiltersThroughRealUseCases() async {
        let viewModel = dependencies(videos: [
            TestData.video(id: "a", category: "Design"),
            TestData.video(id: "b", category: "iOS"),
        ]).makeHomeViewModel()

        await viewModel.load()
        viewModel.selectCategory("iOS")

        #expect(viewModel.categories == ["All", "Design", "iOS"])
        #expect(viewModel.filteredVideos.map(\.id) == ["b"])
    }

    @Test func homeShowsAnErrorWhenTheRepositoryFails() async {
        let viewModel = dependencies(failing: true).makeHomeViewModel()

        await viewModel.load()

        #expect(viewModel.errorMessage != nil)
    }

    @Test func shortsUseTheDomainReactionRule() async throws {
        let short = TestData.short(id: "s", likeCount: 999)
        let viewModel = dependencies(shorts: [short]).makeShortsViewModel()
        await viewModel.load()

        viewModel.toggleDislike(short)
        viewModel.toggleLike(short)

        #expect(viewModel.isLiked(short))
        #expect(!viewModel.isDisliked(short))
        #expect(viewModel.likeText(for: short) == "1K")
    }

    @Test(arguments: [(0, "No subscribers"), (1, "1 subscriber"), (1_500, "1.5K subscribers")])
    func accountFormatsSubscribers(count: Int, expected: String) async {
        let viewModel = dependencies(user: TestData.user(subscriberCount: count)).makeAccountViewModel()

        await viewModel.load()

        #expect(viewModel.subscriberText == expected)
    }

    @Test func videoDetailStartsSubscribedForAKnownChannel() async {
        let viewModel = dependencies(channels: [TestData.channel(name: "Figma")])
            .makeVideoDetailViewModel(video: TestData.video(id: "v", channelName: "Figma"))

        await viewModel.load()

        #expect(viewModel.subscribeButtonTitle == "Subscribed")
    }
}
