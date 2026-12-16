//
//  Video.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Domain entity: what a video *is* to this app.
/// Not Codable on purpose: how it is stored or sent is the Data layer's job.
struct Video: Identifiable, Equatable {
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
