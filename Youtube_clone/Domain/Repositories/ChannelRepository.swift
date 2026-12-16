//
//  ChannelRepository.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

protocol ChannelRepository {
    func fetchSubscribedChannels() async throws -> [Channel]
}
