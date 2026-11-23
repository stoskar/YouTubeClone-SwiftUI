//
//  ShortPageView.swift
//  Youtube_clone
//
//  Created by sachin on 23/11/26.
//

import SwiftUI

struct ShortPageView: View {
    let short: Short
    let likeCount: Int
    var isLiked = false
    var isDisliked = false
    var isSubscribed = false
    var onLikeTapped: () -> Void = {}
    var onDislikeTapped: () -> Void = {}
    var onSubscribeTapped: () -> Void = {}

    var body: some View {
        ZStack {
            Color(white: 0.08)

            Image(systemName: "play.fill")
                .font(.system(size: 44))
                .foregroundStyle(.white.opacity(0.3))

            VStack {
                Spacer()

                HStack(alignment: .bottom, spacing: 12) {
                    videoInfo
                    Spacer()
                    actionColumn
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
        }
        .foregroundStyle(.white)
    }

    private var videoInfo: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Circle()
                    .fill(.gray)
                    .frame(width: 32, height: 32)

                Text(short.channelHandle)
                    .font(.system(size: 14, weight: .medium))

                Button(action: onSubscribeTapped) {
                    Text(isSubscribed ? "Subscribed" : "Subscribe")
                        .font(.system(size: 14, weight: .medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(isSubscribed ? Color.white.opacity(0.2) : Color.red)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)
            }

            Text(short.title)
                .font(.system(size: 15))
                .lineLimit(2)

            HStack(spacing: 8) {
                Image(systemName: "music.note")
                Text("Original Sound")
            }
            .font(.system(size: 13))
        }
    }

    private var actionColumn: some View {
        VStack(spacing: 20) {
            ShortsActionButton(
                systemName: isLiked ? "hand.thumbsup.fill" : "hand.thumbsup",
                label: compact(likeCount),
                action: onLikeTapped
            )
            ShortsActionButton(
                systemName: isDisliked ? "hand.thumbsdown.fill" : "hand.thumbsdown",
                label: "Dislike",
                action: onDislikeTapped
            )
            ShortsActionButton(systemName: "text.bubble.fill", label: compact(short.commentCount))
            ShortsActionButton(systemName: "arrowshape.turn.up.right.fill", label: "Share")
            ShortsActionButton(systemName: "arrow.triangle.2.circlepath", label: "Remix")

            RoundedRectangle(cornerRadius: 6)
                .fill(.gray)
                .frame(width: 40, height: 40)
        }
    }

    private func compact(_ number: Int) -> String {
        number.formatted(.number.notation(.compactName))
    }
}

#Preview {
    ShortPageView(
        short: Short(
            id: "s001",
            title: "SwiftUI tip: animate any view in one line",
            views: "166K views",
            channelHandle: "@swiftstudio",
            likeCount: 24000,
            commentCount: 106
        ),
        likeCount: 24000
    )
}
