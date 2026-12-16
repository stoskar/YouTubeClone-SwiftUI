//
//  HomeView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct HomeView: View {
    var onProfileTapped: () -> Void = {}
    
    private let categories = ["All", "Under 10 min", "Music", "Manga", "Gaming", "Live", "News"]
    @State private var selectedCategory = "All"

    @State private var viewModel: HomeViewModel

    /// The view doesn't build its own ViewModel: it is handed one by AppDependencies.
    init(viewModel: HomeViewModel, onProfileTapped: @escaping () -> Void = {}) {
        _viewModel = State(initialValue: viewModel)
        self.onProfileTapped = onProfileTapped
    }

    var body: some View {
        VStack(spacing: 0) {
            TopBarView(onProfileTapped: onProfileTapped)
            categoryChips

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if viewModel.isLoading && viewModel.videos.isEmpty {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.top, 32)
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 16)
                    }

                    ForEach(viewModel.videos) { video in
                        VideoCardView(
                            title: video.title,
                            channelName: video.channelName,
                            views: video.views,
                            uploadedAgo: video.uploadedAgo,
                            duration: video.duration
                        )
                    }
                    shortsSection
                }
            }
        }
        .task {
            await viewModel.load()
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
                
                ForEach(categories, id: \.self) { category in
                    CategoryChipView(title: category, isSelected: category == selectedCategory) {
                        selectedCategory = category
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
                    ForEach(viewModel.shorts) { short in
                        ShortCardView(
                            title: short.title,
                            views: short.views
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
    HomeView(viewModel: AppDependencies().makeHomeViewModel())
}
