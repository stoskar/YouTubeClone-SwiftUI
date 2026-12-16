//
//  PlaylistService.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

protocol PlaylistService {
    func fetchPlaylists() async throws -> [Playlist]
}

struct MockPlaylistService: PlaylistService {
    private let loader = JSONFileLoader()

    func fetchPlaylists() async throws -> [Playlist] {
        try loader.load("playlists")
    }
}
