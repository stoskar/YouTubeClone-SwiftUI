//
//  ShortDTO.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct ShortDTO: Decodable {
    let id: String
    let title: String
    let views: String
    let channelHandle: String
    let likeCount: Int
    let commentCount: Int

    func toDomain() -> Short {
        Short(
            id: id,
            title: title,
            views: views,
            channelHandle: channelHandle,
            likeCount: likeCount,
            commentCount: commentCount
        )
    }
}
