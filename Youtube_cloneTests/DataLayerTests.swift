//
//  DataLayerTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// The Data layer is the only part that knows about JSON.
/// These tests check the DTO → entity mapping and that the real repositories read the bundled files.
struct DataLayerTests {
    @Test func videoDTOMapsEveryFieldToTheEntity() {
        let dto = VideoDTO(
            id: "v1",
            title: "Title",
            channelName: "Figma",
            views: "1K views",
            uploadedAgo: "1 day ago",
            duration: "1:00",
            category: "Design",
            uploadedToday: true,
            watchProgress: 0.5
        )

        let video = dto.toDomain()

        #expect(video == Video(
            id: "v1",
            title: "Title",
            channelName: "Figma",
            views: "1K views",
            uploadedAgo: "1 day ago",
            duration: "1:00",
            category: "Design",
            uploadedToday: true,
            watchProgress: 0.5
        ))
    }

    @Test func defaultRepositoriesReadTheBundledJSON() async throws {
        let videos = try await DefaultVideoRepository().fetchVideos()
        let shorts = try await DefaultVideoRepository().fetchShorts()
        let channels = try await DefaultChannelRepository().fetchSubscribedChannels()
        let playlists = try await DefaultPlaylistRepository().fetchPlaylists()
        let user = try await DefaultUserRepository().fetchCurrentUser()

        #expect(videos.count == 9)
        #expect(shorts.count == 5)
        #expect(channels.count == 5)
        #expect(playlists.count == 4)
        #expect(user.name == "Kola Bear")
    }
}
