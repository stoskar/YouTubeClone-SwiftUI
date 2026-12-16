//
//  ChannelDTO.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct ChannelDTO: Decodable {
    let id: String
    let name: String
    let hasNewVideos: Bool

    func toDomain() -> Channel {
        Channel(id: id, name: name, hasNewVideos: hasNewVideos)
    }
}
