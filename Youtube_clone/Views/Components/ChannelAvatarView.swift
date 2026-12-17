//
//  ChannelAvatarView.swift
//  Youtube_clone
//
//  Created by sachin on 17/12/26.
//

import SwiftUI

/// A channel's round avatar with its name underneath, and a blue dot when it has new videos.
struct ChannelAvatarView: View {
    let name: String
    var hasNewVideos = false
    var onTapped: () -> Void = {}

    var body: some View {
        Button(action: onTapped) {
            VStack(spacing: 6) {
                Circle()
                    .fill(.gray)
                    .frame(width: 64, height: 64)
                    .overlay(alignment: .bottomTrailing) {
                        if hasNewVideos {
                            Circle()
                                .fill(.blue)
                                .frame(width: 10, height: 10)
                                .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 2))
                        }
                    }

                Text(name)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(width: 72)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ChannelAvatarView(name: "Figma", hasNewVideos: true)
}
