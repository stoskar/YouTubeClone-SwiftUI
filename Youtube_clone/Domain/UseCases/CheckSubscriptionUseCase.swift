//
//  CheckSubscriptionUseCase.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct CheckSubscriptionUseCase {
    private let channelRepository: ChannelRepository

    init(channelRepository: ChannelRepository) {
        self.channelRepository = channelRepository
    }

    /// Am I subscribed to the channel that posted this video?
    func execute(for video: Video) async throws -> Bool {
        let channels = try await channelRepository.fetchSubscribedChannels()
        return channels.contains { $0.name == video.channelName }
    }
}
