//
//  HomeView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct HomeView: View {
    var onProfileTapped: () -> Void = {}

    @State private var state: HomeViewState
    private let presenter: HomePresenterProtocol
    private let router: HomeRouterProtocol

    /// Called only by HomeRouter.createModule, which builds and connects the pieces.
    init(
        state: HomeViewState,
        presenter: HomePresenterProtocol,
        router: HomeRouterProtocol,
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
                    shortsSection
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
                        presenter.didSelectCategory(category)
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
                            onTapped: { presenter.didTapShort(short) }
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
    HomeRouter.createModule()
}
