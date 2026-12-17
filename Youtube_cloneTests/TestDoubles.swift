//
//  TestDoubles.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Foundation
@testable import Youtube_clone

/// An error a fake service can throw to test failure paths.
struct TestError: Error {}

// MARK: - Fake services
// Each fake follows the same protocol as the real service, but returns exactly
// the data a test hands it, or throws. No JSON files, no network.

struct FakeVideoService: VideoService {
    var videos: [Video] = []
    var shorts: [Short] = []
    var shouldFail = false

    func fetchVideos() async throws -> [Video] {
        if shouldFail { throw TestError() }
        return videos
    }

    func fetchShorts() async throws -> [Short] {
        if shouldFail { throw TestError() }
        return shorts
    }
}

struct FakeChannelService: ChannelService {
    var channels: [Channel] = []
    var shouldFail = false

    func fetchSubscribedChannels() async throws -> [Channel] {
        if shouldFail { throw TestError() }
        return channels
    }
}

struct FakePlaylistService: PlaylistService {
    var playlists: [Playlist] = []

    func fetchPlaylists() async throws -> [Playlist] {
        playlists
    }
}

struct FakeUserService: UserService {
    var user = TestData.user()
    var shouldFail = false

    func fetchCurrentUser() async throws -> User {
        if shouldFail { throw TestError() }
        return user
    }
}

/// Keeps the recent searches in memory instead of UserDefaults, and remembers what was saved.
/// A class (not a struct) so the test can read `saved` after the ViewModel changed it.
final class FakeRecentSearchStore: RecentSearchStore {
    var stored: [String]
    private(set) var saved: [[String]] = []

    init(_ stored: [String] = []) {
        self.stored = stored
    }

    func load() -> [String] {
        stored
    }

    func save(_ searches: [String]) {
        stored = searches
        saved.append(searches)
    }
}

// MARK: - Test data builders

/// Short builders with sensible defaults, so a test only spells out what it cares about.
enum TestData {
    static func video(
        id: String,
        title: String? = nil,
        channelName: String = "Figma",
        category: String = "Design",
        uploadedToday: Bool = false,
        watchProgress: Double = 0
    ) -> Video {
        Video(
            id: id,
            title: title ?? "Video \(id)",
            channelName: channelName,
            views: "1K views",
            uploadedAgo: "1 day ago",
            duration: "1:00",
            category: category,
            uploadedToday: uploadedToday,
            watchProgress: watchProgress
        )
    }

    static func short(id: String, channelHandle: String = "@studio", likeCount: Int = 999) -> Short {
        Short(id: id, title: "Short \(id)", views: "1K views", channelHandle: channelHandle, likeCount: likeCount, commentCount: 1500)
    }

    static func channel(name: String) -> Channel {
        Channel(id: name, name: name, hasNewVideos: false)
    }

    static func playlist(id: String, videoCount: Int, isPrivate: Bool = false) -> Playlist {
        Playlist(
            id: id,
            title: "Playlist \(id)",
            videoIDs: Array(repeating: "v", count: videoCount),
            isPrivate: isPrivate,
            isLikedVideos: false
        )
    }

    static func user(subscriberCount: Int = 0) -> User {
        User(id: "u", name: "Test User", handle: "@test", email: "test@example.com", subscriberCount: subscriberCount)
    }
}
