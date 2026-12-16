//
//  VideoDTO.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// DTO (Data Transfer Object): matches the JSON's shape exactly.
/// If the API renames a field, only this file changes; the Video entity stays the same.
struct VideoDTO: Decodable {
    let id: String
    let title: String
    let channelName: String
    let views: String
    let uploadedAgo: String
    let duration: String
    let category: String
    let uploadedToday: Bool
    let watchProgress: Double

    func toDomain() -> Video {
        Video(
            id: id,
            title: title,
            channelName: channelName,
            views: views,
            uploadedAgo: uploadedAgo,
            duration: duration,
            category: category,
            uploadedToday: uploadedToday,
            watchProgress: watchProgress
        )
    }
}
