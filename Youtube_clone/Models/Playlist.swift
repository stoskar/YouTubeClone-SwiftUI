//
//  Playlist.swift
//  Youtube_clone
//
//  Created by sachin on 23/11/26.
//

import Foundation

struct Playlist: Codable, Identifiable {
    let id: String
    let title: String
    let videoIDs: [String]
    let isPrivate: Bool
    let isLikedVideos: Bool
}
