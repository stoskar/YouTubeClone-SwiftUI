//
//  ChannelView.swift
//  Youtube_clone
//
//  Created by sachin on 17/12/26.
//

import SwiftUI

struct ChannelView: View {
    var onBackTapped: () -> Void = {}

    @State private var viewModel: ChannelViewModel

    /// The ViewModel needs the channel name from outside, so it's created here.
    init(channelName: String, onBackTapped: @escaping () -> Void = {}) {
        self.onBackTapped = onBackTapped
        _viewModel = State(initialValue: ChannelViewModel(channelName: channelName))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                banner
                header
                subscribeButton
                videosSection
            }
        }
        .overlay(alignment: .topLeading) { backButton }
        .task { await viewModel.load() }
    }

    // Flat colour stand-in for channel art
    private var banner: some View {
        Rectangle()
            .fill(Color(.secondarySystemBackground))
            .frame(height: 120)
    }

    private var header: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(.gray)
                .frame(width: 72, height: 72)

            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.channelName)
                    .font(.title2.bold())
                Text("\(viewModel.handle) · \(viewModel.videoCountText)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
    }

    private var subscribeButton: some View {
        Button { viewModel.toggleSubscribe() } label: {
            Text(viewModel.subscribeButtonTitle)
                .font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                // Same colours as video detail: grey once subscribed, solid before.
                .foregroundStyle(viewModel.isSubscribed ? Color.primary : Color(.systemBackground))
                .background(viewModel.isSubscribed ? Color(.secondarySystemBackground) : Color.primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }

    private var videosSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Videos")
                .font(.headline)
                .padding(.horizontal, 16)

            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity)
            } else if let errorMessage = viewModel.errorMessage {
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
        }
    }

    // Floats over the banner, top-left
    private var backButton: some View {
        Button(action: onBackTapped) {
            Image(systemName: "chevron.left")
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 36, height: 36)
                .background(.ultraThinMaterial, in: Circle())
        }
        .buttonStyle(.plain)
        .padding(.leading, 16)
    }
}

#Preview {
    ChannelView(channelName: "Figma")
}
