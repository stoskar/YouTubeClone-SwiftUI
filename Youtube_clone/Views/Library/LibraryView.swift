//
//  LibraryView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct LibraryView: View {
    var onProfileTapped: () -> Void = {}
    var body: some View {
        VStack(spacing: 0) {
            TopBarView(onProfileTapped: onProfileTapped)

            ScrollView {
                VStack(spacing: 0) {
                    historySection
                    Divider()
                    playlistsSection
                    Divider()
                }
            }
        }
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(icon: "clock.arrow.circlepath", title: "History")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 20) {
                    libraryCard(title: "Shorts", subtitle: "18 watched") {
                        shortsThumbnail
                    }
                    libraryCard(title: "What's figma?", subtitle: "18 watched") {
                        videoThumbnail
                    }
                    libraryCard(title: "Watch Later", subtitle: "Private") {
                        Color(.secondarySystemBackground)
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
                    libraryCard(title: "Liked videos", subtitle: "18 watched") {
                        likedThumbnail
                    }
                    libraryCard(title: "Intro to Figma: How to make diagrams in Figma", subtitle: "18 watched") {
                        playlistThumbnail
                    }
                    libraryCard(title: "Watch Later", subtitle: "Private") {
                        Color(.secondarySystemBackground)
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

    private var videoThumbnail: some View {
        Color(.secondarySystemBackground)
            .overlay(alignment: .bottomTrailing) {
                Text("12:40")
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
                        .frame(width: 20)
                }
                .frame(height: 3)
            }
    }

    private var likedThumbnail: some View {
        Color(.secondarySystemBackground)
            .overlay {
                VStack(spacing: 4) {
                    Image(systemName: "hand.thumbsup.fill")
                        .font(.system(size: 20))
                    Text("268")
                        .font(.system(size: 13, weight: .semibold))
                }
            }
    }

    private var playlistThumbnail: some View {
        Color(.secondarySystemBackground)
            .overlay(alignment: .bottom) {
                HStack(spacing: 6) {
                    Image(systemName: "text.line.first.and.arrowtriangle.forward")
                    Text("2")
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
    LibraryView()
}
