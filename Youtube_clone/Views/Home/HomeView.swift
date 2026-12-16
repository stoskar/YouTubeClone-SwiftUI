//
//  HomeView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct HomeView: View {
    var onProfileTapped: () -> Void = {}

    @Environment(AppStore.self) private var store

    /// Shortcut to this screen's slice of the app state.
    private var state: HomeState { store.state.home }

    var body: some View {
        VStack(spacing: 0) {
            TopBarView(onProfileTapped: onProfileTapped)
            categoryChips

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if state.isLoading && state.videos.isEmpty {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.top, 32)
                    }

                    if let errorMessage = state.errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 16)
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
                    shortsSection
                }
            }
        }
        .task {
            store.dispatch(.home(.onAppear))
        }
    }
    
    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Image(systemName: "safari")
                    .font(.system(size: 18))
                    .frame(width: 48, height: 32)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                ForEach(state.categories, id: \.self) { category in
                    CategoryChipView(title: category, isSelected: category == state.selectedCategory) {
                        store.dispatch(.home(.categorySelected(category)))
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 8)
    }
    
    private var shortsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "play.rectangle.on.rectangle.fill")
                    .foregroundStyle(.red)

                Text("Shorts")
                    .font(.system(size: 18, weight: .semibold))
            }
            .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(state.shorts) { short in
                        ShortCardView(
                            title: short.title,
                            views: short.views,
                            onTapped: { store.dispatch(.home(.shortTapped(short))) }
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.top, 8)
    }
}

#Preview {
    HomeView()
        .environment(AppStore.makeAppStore())
}
