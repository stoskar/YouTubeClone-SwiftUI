//
//  DefaultPlaylistRepository.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct DefaultPlaylistRepository: PlaylistRepository {
    private let dataSource: LocalJSONDataSource

    init(dataSource: LocalJSONDataSource = LocalJSONDataSource()) {
        self.dataSource = dataSource
    }

    func fetchPlaylists() async throws -> [Playlist] {
        let dtos: [PlaylistDTO] = try dataSource.load("playlists")
        return dtos.map { $0.toDomain() }
    }
}
