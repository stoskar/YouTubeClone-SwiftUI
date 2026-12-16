//
//  Playlist.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct Playlist: Identifiable, Equatable {
    let id: String
    let title: String
    let videoIDs: [String]
    let isPrivate: Bool
    let isLikedVideos: Bool
}
