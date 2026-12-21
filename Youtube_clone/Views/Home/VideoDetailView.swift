//
//  VideoDetailView.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

struct VideoDetailView: View {
    var onCloseTapped: () -> Void = {}

    @State private var viewModel: VideoDetailViewModel

    private var video: Video { viewModel.video }

    init(video: Video, onCloseTapped: @escaping () -> Void = {}) {
        self.onCloseTapped = onCloseTapped
        _viewModel = State(initialValue: VideoDetailViewModel(video: video))
    }

    var body: some View {
        VStack(spacing: 0) {
            player

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(video.title)
                            .font(.system(size: 18, weight: .semibold))

                        Text(viewModel.metadataText)
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }

                    channelRow
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .task {
            await viewModel.load()
        }
        .fullScreenCover(isPresented: $viewModel.isShowingChannel) {
            ChannelView(channelName: video.channelName, onBackTapped: { viewModel.closeChannel() })
        }
    }

    private var player: some View {
        Rectangle()
            .fill(.black)
            .aspectRatio(16/9, contentMode: .fit)
            .overlay {
                Image(systemName: "play.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.white)
            }
            .overlay(alignment: .topLeading) {
                Button(action: onCloseTapped) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Close")
            }
            .overlay(alignment: .bottomTrailing) {
                Text(video.duration)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(8)
            }
    }

    private var channelRow: some View {
        HStack(spacing: 12) {
            // Avatar and name tap together to open the channel page.
            Button { viewModel.openChannel() } label: {
                HStack(spacing: 12) {
                    Circle()
                        .fill(.gray)
                        .frame(width: 36, height: 36)

                    Text(video.channelName)
                        .font(.system(size: 15, weight: .medium))
                }
            }
            .buttonStyle(.plain)

            Spacer()

            Button(viewModel.subscribeButtonTitle) {
                viewModel.toggleSubscribe()
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(viewModel.isSubscribed ? Color.primary : Color(.systemBackground))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(viewModel.isSubscribed ? Color(.secondarySystemBackground) : Color.primary)
            .clipShape(Capsule())
        }
    }
}

#Preview {
    VideoDetailView(
        video: Video(
            id: "v001",
            title: "Config 2022 Opening Keynote - Dylan Field",
            channelName: "Figma",
            views: "437K views",
            uploadedAgo: "7 days ago",
            duration: "12:40",
            category: "Design",
            uploadedToday: false,
            watchProgress: 0.4
        )
    )
}
