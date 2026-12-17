//
//  SpyViews.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Foundation
@testable import Youtube_clone

// Presenter tests check what the Presenter *told* the view.
// A spy follows the view protocol and simply records every call it receives.

final class SpyHomeView: HomeViewProtocol {
    var loadingStates: [Bool] = []
    var videos: [Video]?
    var shorts: [Short]?
    var categories: [String]?
    var selectedCategory: String?
    var errorMessage: String??
    var shownVideo: Video?
    var didHideVideo = false

    func displayLoading(_ isLoading: Bool) { loadingStates.append(isLoading) }
    func displayVideos(_ videos: [Video]) { self.videos = videos }
    func displayCategories(_ categories: [String], selected: String) {
        self.categories = categories
        selectedCategory = selected
    }
    func displayShorts(_ shorts: [Short]) { self.shorts = shorts }
    func displayError(_ message: String?) { errorMessage = .some(message) }
    func showVideoDetail(_ video: Video) { shownVideo = video }
    func hideVideoDetail() { didHideVideo = true }
}

final class SpyShortsView: ShortsViewProtocol {
    var items: [ShortItem] = []
    var errorMessage: String?

    func displayLoading(_ isLoading: Bool) {}
    func displayShorts(_ items: [ShortItem]) { self.items = items }
    func displayError(_ message: String?) { errorMessage = message }
}

final class SpySubscriptionsView: SubscriptionsViewProtocol {
    var channels: [Channel] = []
    var selectedFilter: SubscriptionFilter?
    var videos: [Video] = []
    var emptyMessage: String?
    var errorMessage: String?
    var shownVideo: Video?

    func displayLoading(_ isLoading: Bool) {}
    func displayChannels(_ channels: [Channel]) { self.channels = channels }
    func displaySelectedFilter(_ filter: SubscriptionFilter) { selectedFilter = filter }
    func displayVideos(_ videos: [Video], emptyMessage: String?) {
        self.videos = videos
        self.emptyMessage = emptyMessage
    }
    func displayError(_ message: String?) { errorMessage = message }
    func showVideoDetail(_ video: Video) { shownVideo = video }
    func hideVideoDetail() { shownVideo = nil }
}

final class SpyLibraryView: LibraryViewProtocol {
    var history: [Video] = []
    var shortsSubtitle: String?
    var playlists: [PlaylistItem] = []
    var errorMessage: String?

    func displayLoading(_ isLoading: Bool) {}
    func displayHistory(_ videos: [Video], shortsSubtitle: String) {
        history = videos
        self.shortsSubtitle = shortsSubtitle
    }
    func displayPlaylists(_ items: [PlaylistItem]) { playlists = items }
    func displayError(_ message: String?) { errorMessage = message }
    func showVideoDetail(_ video: Video) {}
    func hideVideoDetail() {}
}

final class SpyAccountView: AccountViewProtocol {
    var user: User?
    var subscriberText: String?
    var errorMessage: String?
    var isShowingSwitcher = false

    func displayLoading(_ isLoading: Bool) {}
    func displayAccount(_ user: User, subscriberText: String) {
        self.user = user
        self.subscriberText = subscriberText
    }
    func displayError(_ message: String?) { errorMessage = message }
    func showSwitcher() { isShowingSwitcher = true }
    func hideSwitcher() { isShowingSwitcher = false }
}

final class SpyVideoDetailView: VideoDetailViewProtocol {
    var metadata: String?
    var isSubscribed: Bool?
    var buttonTitle: String?

    func displayMetadata(_ text: String) { metadata = text }
    func displaySubscription(isSubscribed: Bool, buttonTitle: String) {
        self.isSubscribed = isSubscribed
        self.buttonTitle = buttonTitle
    }
}
