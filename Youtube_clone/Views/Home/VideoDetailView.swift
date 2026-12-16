//
//  VideoDetailView.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

struct VideoDetailView: View {
    let video: Video
    var onCloseTapped: () -> Void = {}

    @State private var state: VideoDetailViewState
    @State private var presenter: VideoDetailPresenter

    init(video: Video, onCloseTapped: @escaping () -> Void = {}) {
        self.video = video
        self.onCloseTapped = onCloseTapped
        let state = VideoDetailViewState()
        let presenter = VideoDetailPresenter(view: state, video: video)
        presenter.prepareView()
        _state = State(initialValue: state)
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        VStack(spacing: 0) {
            player

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(video.title)
                            .font(.system(size: 18, weight: .semibold))

                        Text(state.metadataText)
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
            await presenter.viewDidLoad()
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
            Circle()
                .fill(.gray)
                .frame(width: 36, height: 36)

            Text(video.channelName)
                .font(.system(size: 15, weight: .medium))

            Spacer()

            Button(state.subscribeButtonTitle) {
                presenter.didTapSubscribe()
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(state.isSubscribed ? Color.primary : Color(.systemBackground))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(state.isSubscribed ? Color(.secondarySystemBackground) : Color.primary)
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
