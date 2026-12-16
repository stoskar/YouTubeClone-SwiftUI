//
//  LibraryView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct LibraryView: View {
    var onProfileTapped: () -> Void = {}

    @State private var state: LibraryViewState
    private let presenter: LibraryPresenterProtocol
    private let router: LibraryRouterProtocol

    /// Called only by LibraryRouter.createModule.
    init(
        state: LibraryViewState,
        presenter: LibraryPresenterProtocol,
        router: LibraryRouterProtocol,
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
                VStack(spacing: 0) {
                    if let errorMessage = state.errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.secondary)
                            .padding(16)
                    }

                    historySection
                    Divider()
                    playlistsSection
                    Divider()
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

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(icon: "clock.arrow.circlepath", title: "History")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 20) {
                    libraryCard(title: "Shorts", subtitle: state.shortsSubtitle) {
                        shortsThumbnail
                    }

                    ForEach(state.historyVideos) { video in
                        libraryCard(
                            title: video.title,
                            subtitle: video.channelName,
                            onTapped: { presenter.didSelectVideo(video) }
                        ) {
                            videoThumbnail(for: video)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 16)
    }

    private var playlistsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(icon: "text.line.first.and.arrowtriangle.forward", title: "Play lists")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 20) {
                    ForEach(state.playlists) { playlist in
                        libraryCard(title: playlist.title, subtitle: playlist.subtitle) {
                            if playlist.isLikedVideos {
                                likedThumbnail(count: playlist.videoCount)
                            } else {
                                playlistThumbnail(count: playlist.videoCount)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 16)
    }

    private func sectionHeader(icon: String, title: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))

            Text(title)
                .font(.system(size: 18))

            Spacer()

            Button("View all") {}
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.blue)
        }
        .padding(.horizontal, 16)
    }

    private func libraryCard<Thumbnail: View>(
        title: String,
        subtitle: String,
        onTapped: @escaping () -> Void = {},
        @ViewBuilder thumbnail: () -> Thumbnail
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            thumbnail()
                .frame(width: 170, height: 96)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            HStack(alignment: .top, spacing: 4) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15))
                        .lineLimit(2)

                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)

                MoreButton()
            }
        }
        .frame(width: 170)
        .contentShape(Rectangle())
        .onTapGesture(perform: onTapped)
    }

    // MARK: - Thumbnails

    private var shortsThumbnail: some View {
        HStack(spacing: 1) {
            ForEach(0..<3) { _ in
                Color(.systemGray4)
            }
        }
        .background(Color(.systemGray))
        .overlay(alignment: .bottomTrailing) {
            Image("shorts_selected")
                .resizable()
                .frame(width: 16, height: 16)
                .foregroundStyle(.white)
                .padding(4)
                .background(Color(.systemGray))
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .padding(8)
        }
    }

    private func videoThumbnail(for video: Video) -> some View {
        Color(.secondarySystemBackground)
            .overlay(alignment: .bottomTrailing) {
                Text(video.duration)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 2)
                    .background(.black.opacity(0.8))
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .padding(8)
            }
            .overlay(alignment: .bottomLeading) {
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(.gray)
                    Rectangle()
                        .fill(.red)
                        .frame(width: 170 * video.watchProgress)
                }
                .frame(height: 3)
            }
    }

    private func likedThumbnail(count: Int) -> some View {
        Color(.secondarySystemBackground)
            .overlay {
                VStack(spacing: 4) {
                    Image(systemName: "hand.thumbsup.fill")
                        .font(.system(size: 20))
                    Text("\(count)")
                        .font(.system(size: 13, weight: .semibold))
                }
            }
    }

    private func playlistThumbnail(count: Int) -> some View {
        Color(.secondarySystemBackground)
            .overlay(alignment: .bottom) {
                HStack(spacing: 6) {
                    Image(systemName: "text.line.first.and.arrowtriangle.forward")
                    Text("\(count)")
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 24)
                .background(.black.opacity(0.5))
            }
    }
}

#Preview {
    LibraryRouter.createModule()
}
