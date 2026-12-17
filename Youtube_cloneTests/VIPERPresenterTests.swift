//
//  VIPERPresenterTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// VIPER: a Presenter is tested with a spy view, a fake interactor and a spy router.
/// Interactor results are simulated by calling the Presenter's output methods directly.
struct HomeModulePresenterTests {
    private let view = SpyHomeView()
    private let interactor = FakeHomeInteractor()
    private let router = SpyHomeRouter()
    private var presenter: HomePresenter { HomePresenter(view: view, interactor: interactor, router: router) }

    @Test func viewDidLoadShowsLoadingAndAsksTheInteractor() async {
        await presenter.viewDidLoad()

        #expect(view.loadingStates == [true])
        #expect(interactor.fetchCount == 1)
    }

    @Test func fetchedFeedIsDisplayedWithCategories() {
        presenter.didFetchFeed(
            videos: [TestData.video(id: "a", category: "Design"), TestData.video(id: "b", category: "iOS")],
            shorts: [TestData.short(id: "s")]
        )

        #expect(view.loadingStates == [false])
        #expect(view.videos?.map(\.id) == ["a", "b"])
        #expect(view.categories == ["All", "Design", "iOS"])
        #expect(view.shorts?.count == 1)
    }

    @Test func selectingACategoryFiltersTheDisplayedFeed() {
        let presenter = presenter
        presenter.didFetchFeed(
            videos: [TestData.video(id: "a", category: "Design"), TestData.video(id: "b", category: "iOS")],
            shorts: []
        )

        presenter.didSelectCategory("iOS")

        #expect(view.videos?.map(\.id) == ["b"])
        #expect(view.selectedCategory == "iOS")
    }

    @Test func failureDisplaysAnError() {
        presenter.didFailToFetchFeed(TestError())

        #expect(view.errorMessage??.isEmpty == false)
    }

    @Test func tappingAShortGoesThroughTheRouter() {
        presenter.didTapShort(TestData.short(id: "s"))

        #expect(router.openedShort?.id == "s")
    }

    @Test func selectingAVideoTellsTheView() {
        presenter.didSelectVideo(TestData.video(id: "v"))

        #expect(view.shownVideo?.id == "v")
    }
}

struct OtherModulePresenterTests {
    @Test func shortsLikeIsDisplayedWithFormattedCount() throws {
        let view = SpyShortsView()
        let presenter = ShortsPresenter(view: view, interactor: FakeShortsInteractor(), router: DummyShortsRouter())
        let short = TestData.short(id: "s", likeCount: 999)
        presenter.didFetchShorts([short])

        presenter.didTapLike(short)

        let item = try #require(view.items.first)
        #expect(item.isLiked)
        #expect(item.likeText == "1K")
    }

    @Test func subscriptionsFilterAndEmptyMessage() {
        let view = SpySubscriptionsView()
        let presenter = SubscriptionsPresenter(view: view, interactor: FakeSubscriptionsInteractor(), router: DummySubscriptionsRouter())
        presenter.didFetchSubscriptions(channels: [], videos: [TestData.video(id: "half", watchProgress: 0.5)])

        presenter.didSelectFilter(.continueWatching)
        #expect(view.videos.map(\.id) == ["half"])

        presenter.didSelectFilter(.today)
        #expect(view.emptyMessage == "No videos here yet")
    }

    @Test func libraryBuildsPlaylistItems() {
        let view = SpyLibraryView()
        let presenter = LibraryPresenter(view: view, interactor: FakeLibraryInteractor(), router: DummyLibraryRouter())

        presenter.didFetchLibrary(
            history: [],
            watchedShortsCount: 3,
            playlists: [TestData.playlist(id: "a", videoCount: 1), TestData.playlist(id: "b", videoCount: 2, isPrivate: true)]
        )

        #expect(view.shortsSubtitle == "3 watched")
        #expect(view.playlists.map(\.subtitle) == ["1 video", "Private"])
    }

    @Test(arguments: [(0, "No subscribers"), (1, "1 subscriber"), (1_500, "1.5K subscribers")])
    func accountFormatsSubscribers(count: Int, expected: String) {
        let view = SpyAccountView()
        let presenter = AccountPresenter(view: view, interactor: FakeAccountInteractor(), router: DummyAccountRouter())

        presenter.didFetchCurrentUser(TestData.user(subscriberCount: count))

        #expect(view.subscriberText == expected)
    }

    @Test func videoDetailPreparesThenUpdatesSubscription() async {
        let view = SpyVideoDetailView()
        let interactor = FakeVideoDetailInteractor()
        let presenter = VideoDetailPresenter(
            view: view,
            interactor: interactor,
            router: DummyVideoDetailRouter(),
            video: TestData.video(id: "v")
        )

        presenter.prepareView()
        #expect(view.metadata == "1K views · 1 day ago")
        #expect(view.buttonTitle == "Subscribe")

        await presenter.viewDidLoad()
        #expect(interactor.fetchCount == 1)

        presenter.didFetchSubscriptionState(isSubscribed: true)
        #expect(view.buttonTitle == "Subscribed")
    }
}
