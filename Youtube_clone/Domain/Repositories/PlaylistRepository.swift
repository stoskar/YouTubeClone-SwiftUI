//
//  PlaylistRepository.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

protocol PlaylistRepository {
    func fetchPlaylists() async throws -> [Playlist]
}
