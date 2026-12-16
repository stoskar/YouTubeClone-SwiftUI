//
//  SubscriptionsViewState.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

/// The passive view for SubscriptionsPresenter: stores what it's told, decides nothing.
@Observable
final class SubscriptionsViewState: SubscriptionsViewProtocol {
    private(set) var isLoading = false
    private(set) var channels: [Channel] = []
    private(set) var selectedFilter: SubscriptionFilter = .all
    private(set) var videos: [Video] = []
    private(set) var emptyMessage: String?
    private(set) var errorMessage: String?
    var selectedVideo: Video?

    func displayLoading(_ isLoading: Bool) {
        self.isLoading = isLoading
    }

    func displayChannels(_ channels: [Channel]) {
        self.channels = channels
    }

    func displaySelectedFilter(_ filter: SubscriptionFilter) {
        selectedFilter = filter
    }

    func displayVideos(_ videos: [Video], emptyMessage: String?) {
        self.videos = videos
        self.emptyMessage = emptyMessage
    }

    func displayError(_ message: String?) {
        errorMessage = message
    }

    func showVideoDetail(_ video: Video) {
        selectedVideo = video
    }

    func hideVideoDetail() {
        selectedVideo = nil
    }
}
