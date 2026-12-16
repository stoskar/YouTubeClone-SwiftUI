//
//  SubscriptionsContract.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

enum SubscriptionFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case today = "Today"
    case continueWatching = "Continue watching"
    case unwatched = "Unwatched"

    var id: String { rawValue }
}

protocol SubscriptionsViewProtocol: AnyObject {
    func displayLoading(_ isLoading: Bool)
    func displayChannels(_ channels: [Channel])
    func displaySelectedFilter(_ filter: SubscriptionFilter)
    /// emptyMessage is nil when there are videos to show.
    func displayVideos(_ videos: [Video], emptyMessage: String?)
    func displayError(_ message: String?)
    func showVideoDetail(_ video: Video)
    func hideVideoDetail()
}

protocol SubscriptionsPresenterProtocol: AnyObject {
    func viewDidLoad() async
    func didSelectFilter(_ filter: SubscriptionFilter)
    func didSelectVideo(_ video: Video)
    func didCloseVideo()
}

protocol SubscriptionsInteractorInputProtocol: AnyObject {
    func fetchSubscriptions() async
}

protocol SubscriptionsInteractorOutputProtocol: AnyObject {
    func didFetchSubscriptions(channels: [Channel], videos: [Video])
    func didFailToFetchSubscriptions(_ error: Error)
}

protocol SubscriptionsRouterProtocol: AnyObject {
    func makeVideoDetailView(for video: Video, onClose: @escaping () -> Void) -> AnyView
}
