//
//  SubscriptionsView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct SubscriptionsView: View {
    var onProfileTapped: () -> Void = {}
    var onSearchTapped: () -> Void = {}

    @State private var viewModel = SubscriptionsViewModel()

    var body: some View {
        VStack(spacing: 0) {
            TopBarView(
                onSearchTapped: onSearchTapped,
                onProfileTapped: onProfileTapped
            )

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    channelsRow
                    filterChips

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 16)
                    } else if viewModel.showsEmptyState {
                        Text("No videos here yet")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 32)
                    }

                    ForEach(viewModel.filteredVideos) { video in
                        VideoCardView(
                            title: video.title,
                            channelName: video.channelName,
                            views: video.views,
                            uploadedAgo: video.uploadedAgo,
                            duration: video.duration,
                            onTapped: { viewModel.selectVideo(video) }
                        )
                    }
                }
            }
        }
        .task {
            await viewModel.load()
        }
        .fullScreenCover(item: $viewModel.selectedVideo) { video in
            VideoDetailView(video: video, onCloseTapped: { viewModel.closeVideo() })
        }
        .fullScreenCover(item: $viewModel.selectedChannel) { channel in
            ChannelView(channelName: channel.name, onBackTapped: { viewModel.closeChannel() })
        }
    }

    private var channelsRow: some View {
        HStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.channels) { channel in
                        ChannelAvatarView(
                            name: channel.name,
                            hasNewVideos: channel.hasNewVideos,
                            onTapped: { viewModel.selectChannel(channel) }
                        )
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
                    CategoryChipView(title: filter.rawValue, isSelected: filter == viewModel.selectedFilter) {
                        viewModel.selectFilter(filter)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

#Preview {
    SubscriptionsView()
}
