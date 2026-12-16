//
//  Video.swift
//  Youtube_clone
//
//  Created by sachin on 04/11/26.
//

import Foundation

struct Video: Codable, Identifiable {
    let id: String
    let title: String
    let channelName: String
    let views: String
    let uploadedAgo: String
    let duration: String
    let category: String
    let uploadedToday: Bool
    let watchProgress: Double
}
