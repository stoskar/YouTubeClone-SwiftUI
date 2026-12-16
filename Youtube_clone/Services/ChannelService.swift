//
//  ChannelService.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

protocol ChannelService {
    func fetchSubscribedChannels() async throws -> [Channel]
}

struct MockChannelService: ChannelService {
    private let loader = JSONFileLoader()

    func fetchSubscribedChannels() async throws -> [Channel] {
        try loader.load("channels")
    }
}
