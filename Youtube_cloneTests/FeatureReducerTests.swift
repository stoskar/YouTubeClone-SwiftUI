//
//  FeatureReducerTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// Redux: a reducer is a plain function. Give it a state and an action, check the new state.
/// When it returns an effect, run the effect with fake services and check the action it sends back.
struct HomeReducerTests {
    @Test func onAppearStartsLoadingAndTheEffectReturnsTheFeed() async throws {
        var state = HomeState()
        let environment = AppEnvironment.fake(videos: [TestData.video(id: "v")], shorts: [TestData.short(id: "s")])

        let effect = homeReducer(state: &state, action: .onAppear, environment: environment)

        #expect(state.isLoading)
        let next = try #require(await effect.runForTest())
        guard case .feedLoaded(.success(let feed)) = next else {
            Issue.record("Expected .feedLoaded(.success), got \(next)")
            return
        }
        #expect(feed.videos.map(\.id) == ["v"])
        #expect(feed.shorts.map(\.id) == ["s"])
    }

    @Test func onAppearDoesNothingWhenAlreadyLoaded() {
        var state = HomeState()
        state.videos = [TestData.video(id: "v")]

        let effect = homeReducer(state: &state, action: .onAppear, environment: .fake())

        #expect(effect.isNone)
        #expect(!state.isLoading)
    }

    @Test func failingServiceProducesAFailureAction() async throws {
        var state = HomeState()

        let effect = homeReducer(state: &state, action: .onAppear, environment: .fake(failing: true))

        let next = try #require(await effect.runForTest())
        guard case .feedLoaded(.failure) = next else {
            Issue.record("Expected .feedLoaded(.failure), got \(next)")
            return
        }
    }

    @Test func loadedFeedAndFailureUpdateState() {
        var state = HomeState()
        state.isLoading = true

        _ = homeReducer(state: &state, action: .feedLoaded(.success(HomeFeed(videos: [TestData.video(id: "v")], shorts: []))), environment: .fake())
        #expect(!state.isLoading)
        #expect(state.videos.count == 1)

        _ = homeReducer(state: &state, action: .feedLoaded(.failure(TestError())), environment: .fake())
        #expect(state.errorMessage != nil)
    }

    @Test func categorySelectedUpdatesState() {
        var state = HomeState()

        let effect = homeReducer(state: &state, action: .categorySelected("iOS"), environment: .fake())

        #expect(state.selectedCategory == "iOS")
        #expect(effect.isNone)
    }
}

struct ShortsReducerTests {
    private let short = TestData.short(id: "s", channelHandle: "@one")

    @Test func likeAndDislikeCancelEachOther() {
        var state = ShortsState()

        _ = shortsReducer(state: &state, action: .likeTapped(short), environment: .fake())
        #expect(state.likedShortIDs == ["s"])

        _ = shortsReducer(state: &state, action: .dislikeTapped(short), environment: .fake())
        #expect(state.dislikedShortIDs == ["s"])
        #expect(state.likedShortIDs.isEmpty)
    }

    @Test func subscribeToggles() {
        var state = ShortsState()

        _ = shortsReducer(state: &state, action: .subscribeTapped(short), environment: .fake())
        #expect(state.subscribedHandles == ["@one"])

        _ = shortsReducer(state: &state, action: .subscribeTapped(short), environment: .fake())
        #expect(state.subscribedHandles.isEmpty)
    }
}

struct OtherFeatureReducerTests {
    @Test func subscriptionsEffectKeepsOnlySubscribedChannels() async throws {
        var state = SubscriptionsState()
        let environment = AppEnvironment.fake(
            videos: [TestData.video(id: "mine", channelName: "Figma"), TestData.video(id: "other", channelName: "Elsewhere")],
            channels: [TestData.channel(name: "Figma")]
        )

        let effect = subscriptionsReducer(state: &state, action: .onAppear, environment: environment)

        let next = try #require(await effect.runForTest())
        guard case .subscriptionsLoaded(.success(let feed)) = next else {
            Issue.record("Expected success, got \(next)")
            return
        }
        #expect(feed.videos.map(\.id) == ["mine"])
    }

    @Test func libraryLoadsOnceEvenWithEmptyHistory() {
        var state = LibraryState()
        _ = libraryReducer(
            state: &state,
            action: .libraryLoaded(.success(LibraryContent(historyVideos: [], watchedShortsCount: 0, playlists: []))),
            environment: .fake()
        )

        let effect = libraryReducer(state: &state, action: .onAppear, environment: .fake())

        #expect(state.hasLoaded)
        #expect(effect.isNone)
    }

    @Test func libraryEffectFiltersHistory() async throws {
        var state = LibraryState()
        let environment = AppEnvironment.fake(videos: [TestData.video(id: "seen", watchProgress: 0.3), TestData.video(id: "new")])

        let effect = libraryReducer(state: &state, action: .onAppear, environment: environment)

        let next = try #require(await effect.runForTest())
        guard case .libraryLoaded(.success(let content)) = next else {
            Issue.record("Expected success, got \(next)")
            return
        }
        #expect(content.historyVideos.map(\.id) == ["seen"])
    }

    @Test func accountSwitcherOpensAndCloses() {
        var state = AccountState()

        _ = accountReducer(state: &state, action: .switcherShown(true), environment: .fake())
        #expect(state.isShowingSwitcher)

        _ = accountReducer(state: &state, action: .switcherShown(false), environment: .fake())
        #expect(!state.isShowingSwitcher)
    }

    @Test func videoDetailEffectChecksSubscriptionAndStaysQuietOnFailure() async {
        var state = VideoDetailState()
        let video = TestData.video(id: "v", channelName: "Figma")

        let effect = videoDetailReducer(state: &state, action: .onAppear(video), environment: .fake(channels: [TestData.channel(name: "Figma")]))
        guard case .subscriptionChecked(true) = await effect.runForTest() else {
            Issue.record("Expected .subscriptionChecked(true)")
            return
        }

        let failing = videoDetailReducer(state: &state, action: .onAppear(video), environment: .fake(failing: true))
        #expect(await failing.runForTest() == nil)
    }
}
