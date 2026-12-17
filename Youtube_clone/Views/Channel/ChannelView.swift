//
//  ChannelView.swift
//  Youtube_clone
//
//  Created by sachin on 17/12/26.
//

import SwiftUI

struct ChannelView: View {
    var onBackTapped: () -> Void = {}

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
                Text("Figma")
                    .font(.title2.bold())
                Text("@figma · 3 videos")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
    }

    private var subscribeButton: some View {
        Button {} label: {
            Text("Subscribe")
                .font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .foregroundStyle(Color(.systemBackground))
                .background(Color.primary)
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

            ForEach(0..<3, id: \.self) { _ in
                VideoCardView(
                    title: "Channel video",
                    channelName: "Figma",
                    views: "1K views",
                    uploadedAgo: "1 day ago",
                    duration: "10:00"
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
    ChannelView()
}
