//
//  AppEnvironment.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Everything the reducers' effects may use to reach the outside world.
/// Passing it in (instead of reducers creating services) keeps reducers testable:
/// a test hands over fake services and checks the actions that come back.
struct AppEnvironment {
    var videoService: VideoService = MockVideoService()
    var channelService: ChannelService = MockChannelService()
    var playlistService: PlaylistService = MockPlaylistService()
    var userService: UserService = MockUserService()
}
