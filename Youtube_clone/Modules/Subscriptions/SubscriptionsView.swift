//
//  SubscriptionsView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct SubscriptionsView: View {
    var onProfileTapped: () -> Void = {}

    @State private var state: SubscriptionsViewState
    private let presenter: SubscriptionsPresenterProtocol
    private let router: SubscriptionsRouterProtocol

    /// Called only by SubscriptionsRouter.createModule.
    init(
        state: SubscriptionsViewState,
        presenter: SubscriptionsPresenterProtocol,
        router: SubscriptionsRouterProtocol,
        onProfileTapped: @escaping () -> Void = {}
    ) {
        _state = State(initialValue: state)
        self.presenter = presenter
        self.router = router
        self.onProfileTapped = onProfileTapped
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBarView(onProfileTapped: onProfileTapped)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    channelsRow
                    filterChips

                    if let errorMessage = state.errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 16)
                    } else if let emptyMessage = state.emptyMessage {
                        Text(emptyMessage)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 32)
                    }

                    ForEach(state.videos) { video in
                        VideoCardView(
                            title: video.title,
                            channelName: video.channelName,
                            views: video.views,
                            uploadedAgo: video.uploadedAgo,
                            duration: video.duration,
                            onTapped: { presenter.didSelectVideo(video) }
                        )
                    }
                }
            }
        }
        .task {
            await presenter.viewDidLoad()
        }
        .fullScreenCover(item: $state.selectedVideo) { video in
            router.makeVideoDetailView(for: video, onClose: { presenter.didCloseVideo() })
        }
    }

    private var channelsRow: some View {
        HStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(state.channels) { channel in
                        VStack(spacing: 6) {
                            Circle()
                                .fill(.gray)
                                .frame(width: 64, height: 64)
                                .overlay(alignment: .bottomTrailing) {
                                    if channel.hasNewVideos {
                                        Circle()
                                            .fill(.blue)
                                            .frame(width: 10, height: 10)
                                            .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 2))
                                    }
                                }

                            Text(channel.name)
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        .frame(width: 72)
                    }
                }
                .padding(.horizontal, 16)
            }

            Button("All") {}
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.blue)
                .padding(.horizontal, 16)
        }
        .padding(.top, 8)
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(SubscriptionFilter.allCases) { filter in
                    CategoryChipView(title: filter.rawValue, isSelected: filter == state.selectedFilter) {
                        presenter.didSelectFilter(filter)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

#Preview {
    SubscriptionsRouter.createModule()
}
