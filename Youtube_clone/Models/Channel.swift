//
//  Channel.swift
//  Youtube_clone
//
//  Created by sachin on 23/11/26.
//

import Foundation

struct Channel: Codable, Identifiable {
    let id: String
    let name: String
    let hasNewVideos: Bool
}
