//
//  SubscriptionsPresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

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

final class SubscriptionsPresenter {
    private weak var view: SubscriptionsViewProtocol?
    private let videoService: VideoService
    private let channelService: ChannelService

    private var subscribedVideos: [Video] = []
    private var selectedFilter: SubscriptionFilter = .all

    init(
        view: SubscriptionsViewProtocol,
        videoService: VideoService = MockVideoService(),
        channelService: ChannelService = MockChannelService()
    ) {
        self.view = view
        self.videoService = videoService
        self.channelService = channelService
    }

    // MARK: - Events from the view

    func viewDidLoad() async {
        view?.displayLoading(true)
        defer { view?.displayLoading(false) }

        do {
            async let loadedChannels = channelService.fetchSubscribedChannels()
            async let loadedVideos = videoService.fetchVideos()
            let channels = try await loadedChannels
            let channelNames = Set(channels.map(\.name))
            subscribedVideos = try await loadedVideos.filter { channelNames.contains($0.channelName) }

            view?.displayChannels(channels)
            view?.displaySelectedFilter(selectedFilter)
            showFilteredVideos()
            view?.displayError(nil)
        } catch {
            view?.displayError("Could not load subscriptions: \(error.localizedDescription)")
        }
    }

    func didSelectFilter(_ filter: SubscriptionFilter) {
        selectedFilter = filter
        view?.displaySelectedFilter(filter)
        showFilteredVideos()
    }

    func didSelectVideo(_ video: Video) {
        view?.showVideoDetail(video)
    }

    func didCloseVideo() {
        view?.hideVideoDetail()
    }

    // MARK: - Presentation logic

    private func showFilteredVideos() {
        let videos: [Video] = switch selectedFilter {
        case .all:
            subscribedVideos
        case .today:
            subscribedVideos.filter { $0.uploadedToday }
        case .continueWatching:
            subscribedVideos.filter { $0.watchProgress > 0 && $0.watchProgress < 1 }
        case .unwatched:
            subscribedVideos.filter { $0.watchProgress == 0 }
        }
        view?.displayVideos(videos, emptyMessage: videos.isEmpty ? "No videos here yet" : nil)
    }
}
