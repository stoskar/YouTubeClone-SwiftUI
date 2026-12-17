//
//  VIPERTestDoubles.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import SwiftUI
@testable import Youtube_clone

// VIPER splits each module into protocols, so every piece can be tested alone.
// The price: a fake for every arrow. This file is that price.

// MARK: - Interactor output spies (stand in for the Presenter when testing an Interactor)

final class SpyHomeOutput: HomeInteractorOutputProtocol {
    var videos: [Video]?
    var shorts: [Short]?
    var error: Error?

    func didFetchFeed(videos: [Video], shorts: [Short]) {
        self.videos = videos
        self.shorts = shorts
    }
    func didFailToFetchFeed(_ error: Error) { self.error = error }
}

final class SpyShortsOutput: ShortsInteractorOutputProtocol {
    var shorts: [Short]?
    var error: Error?

    func didFetchShorts(_ shorts: [Short]) { self.shorts = shorts }
    func didFailToFetchShorts(_ error: Error) { self.error = error }
}

final class SpySubscriptionsOutput: SubscriptionsInteractorOutputProtocol {
    var channels: [Channel]?
    var videos: [Video]?
    var error: Error?

    func didFetchSubscriptions(channels: [Channel], videos: [Video]) {
        self.channels = channels
        self.videos = videos
    }
    func didFailToFetchSubscriptions(_ error: Error) { self.error = error }
}

final class SpyLibraryOutput: LibraryInteractorOutputProtocol {
    var history: [Video]?
    var watchedShortsCount: Int?
    var playlists: [Playlist]?

    func didFetchLibrary(history: [Video], watchedShortsCount: Int, playlists: [Playlist]) {
        self.history = history
        self.watchedShortsCount = watchedShortsCount
        self.playlists = playlists
    }
    func didFailToFetchLibrary(_ error: Error) {}
}

final class SpyAccountOutput: AccountInteractorOutputProtocol {
    var user: User?
    var error: Error?

    func didFetchCurrentUser(_ user: User) { self.user = user }
    func didFailToFetchCurrentUser(_ error: Error) { self.error = error }
}

final class SpyVideoDetailOutput: VideoDetailInteractorOutputProtocol {
    var isSubscribed: Bool?

    func didFetchSubscriptionState(isSubscribed: Bool) { self.isSubscribed = isSubscribed }
}

// MARK: - Fake interactors (stand in for the Interactor when testing a Presenter)

final class FakeHomeInteractor: HomeInteractorInputProtocol {
    var fetchCount = 0
    func fetchFeed() async { fetchCount += 1 }
}

final class FakeShortsInteractor: ShortsInteractorInputProtocol {
    func fetchShorts() async {}
}

final class FakeSubscriptionsInteractor: SubscriptionsInteractorInputProtocol {
    func fetchSubscriptions() async {}
}

final class FakeLibraryInteractor: LibraryInteractorInputProtocol {
    func fetchLibrary() async {}
}

final class FakeAccountInteractor: AccountInteractorInputProtocol {
    func fetchCurrentUser() async {}
}

final class FakeVideoDetailInteractor: VideoDetailInteractorInputProtocol {
    var fetchCount = 0
    func fetchSubscriptionState() async { fetchCount += 1 }
}

// MARK: - Router spies

final class SpyHomeRouter: HomeRouterProtocol {
    var openedShort: Short?

    func makeVideoDetailView(for video: Video, onClose: @escaping () -> Void) -> AnyView { AnyView(EmptyView()) }
    func openShort(_ short: Short) { openedShort = short }
}

final class DummyShortsRouter: ShortsRouterProtocol {}

final class DummySubscriptionsRouter: SubscriptionsRouterProtocol {
    func makeVideoDetailView(for video: Video, onClose: @escaping () -> Void) -> AnyView { AnyView(EmptyView()) }
}

final class DummyLibraryRouter: LibraryRouterProtocol {
    func makeVideoDetailView(for video: Video, onClose: @escaping () -> Void) -> AnyView { AnyView(EmptyView()) }
}

final class DummyAccountRouter: AccountRouterProtocol {
    func makeSwitcherView(user: User, subscriberText: String, onClose: @escaping () -> Void) -> AnyView { AnyView(EmptyView()) }
}

final class DummyVideoDetailRouter: VideoDetailRouterProtocol {}
