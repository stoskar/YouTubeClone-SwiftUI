//
//  PlaylistDTO.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct PlaylistDTO: Decodable {
    let id: String
    let title: String
    let videoIDs: [String]
    let isPrivate: Bool
    let isLikedVideos: Bool

    func toDomain() -> Playlist {
        Playlist(
            id: id,
            title: title,
            videoIDs: videoIDs,
            isPrivate: isPrivate,
            isLikedVideos: isLikedVideos
        )
    }
}
