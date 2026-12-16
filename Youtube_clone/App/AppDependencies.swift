//
//  AppDependencies.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

/// Composition root: the ONE place that knows every concrete type.
/// It builds Data → Domain → Presentation and hands ViewModels to the views.
/// Swap DefaultVideoRepository for an API repository here and nothing else changes.
struct AppDependencies {
    let videoRepository: VideoRepository
    let channelRepository: ChannelRepository
    let playlistRepository: PlaylistRepository
    let userRepository: UserRepository

    init(
        videoRepository: VideoRepository = DefaultVideoRepository(),
        channelRepository: ChannelRepository = DefaultChannelRepository(),
        playlistRepository: PlaylistRepository = DefaultPlaylistRepository(),
        userRepository: UserRepository = DefaultUserRepository()
    ) {
        self.videoRepository = videoRepository
        self.channelRepository = channelRepository
        self.playlistRepository = playlistRepository
        self.userRepository = userRepository
    }

    // MARK: - Use cases

    var fetchHomeFeed: FetchHomeFeedUseCase {
        FetchHomeFeedUseCase(videoRepository: videoRepository)
    }

    var filterVideosByCategory: FilterVideosByCategoryUseCase {
        FilterVideosByCategoryUseCase()
    }

    var fetchShorts: FetchShortsUseCase {
        FetchShortsUseCase(videoRepository: videoRepository)
    }

    var fetchSubscriptions: FetchSubscriptionsUseCase {
        FetchSubscriptionsUseCase(videoRepository: videoRepository, channelRepository: channelRepository)
    }

    var filterSubscriptionVideos: FilterSubscriptionVideosUseCase {
        FilterSubscriptionVideosUseCase()
    }

    var fetchLibrary: FetchLibraryUseCase {
        FetchLibraryUseCase(videoRepository: videoRepository, playlistRepository: playlistRepository)
    }

    var fetchCurrentUser: FetchCurrentUserUseCase {
        FetchCurrentUserUseCase(userRepository: userRepository)
    }

    var checkSubscription: CheckSubscriptionUseCase {
        CheckSubscriptionUseCase(channelRepository: channelRepository)
    }

    // MARK: - ViewModel factories

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(fetchHomeFeed: fetchHomeFeed, filterVideosByCategory: filterVideosByCategory)
    }

    func makeShortsViewModel(startShortID: String? = nil) -> ShortsViewModel {
        ShortsViewModel(startShortID: startShortID, fetchShorts: fetchShorts)
    }

    func makeSubscriptionsViewModel() -> SubscriptionsViewModel {
        SubscriptionsViewModel(
            fetchSubscriptions: fetchSubscriptions,
            filterSubscriptionVideos: filterSubscriptionVideos
        )
    }

    func makeLibraryViewModel() -> LibraryViewModel {
        LibraryViewModel(fetchLibrary: fetchLibrary)
    }

    func makeAccountViewModel() -> AccountViewModel {
        AccountViewModel(fetchCurrentUser: fetchCurrentUser)
    }

    func makeVideoDetailViewModel(video: Video) -> VideoDetailViewModel {
        VideoDetailViewModel(video: video, checkSubscription: checkSubscription)
    }
}

extension EnvironmentValues {
    /// Lets any view read the container with @Environment(\.dependencies).
    /// The default value also makes #Preview work without extra setup.
    @Entry var dependencies = AppDependencies()
}
