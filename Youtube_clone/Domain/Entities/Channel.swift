//
//  Channel.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct Channel: Identifiable, Equatable {
    let id: String
    let name: String
    let hasNewVideos: Bool
}
