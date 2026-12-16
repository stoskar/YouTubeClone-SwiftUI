//
//  SubscriptionsView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct SubscriptionsView: View {
    var onProfileTapped: () -> Void = {}

    @Environment(AppStore.self) private var store

    private var state: SubscriptionsState { store.state.subscriptions }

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
                    } else if state.showsEmptyState {
                        Text("No videos here yet")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 32)
                    }

                    ForEach(state.filteredVideos) { video in
                        VideoCardView(
                            title: video.title,
                            channelName: video.channelName,
                            views: video.views,
                            uploadedAgo: video.uploadedAgo,
                            duration: video.duration,
                            onTapped: { store.dispatch(.videoOpened(video)) }
                        )
                    }
                }
            }
        }
        .task {
            store.dispatch(.subscriptions(.onAppear))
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
                        store.dispatch(.subscriptions(.filterSelected(filter)))
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

#Preview {
    SubscriptionsView()
        .environment(AppStore.makeAppStore())
}
