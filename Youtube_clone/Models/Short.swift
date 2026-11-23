//
//  Short.swift
//  Youtube_clone
//
//  Created by sachin on 23/11/26.
//

import Foundation

struct Short: Codable, Identifiable {
    let id: String
    let title: String
    let views: String
    let channelHandle: String
    let likeCount: Int
    let commentCount: Int
}
