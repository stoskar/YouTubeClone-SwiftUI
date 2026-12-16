//
//  DefaultChannelRepository.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct DefaultChannelRepository: ChannelRepository {
    private let dataSource: LocalJSONDataSource

    init(dataSource: LocalJSONDataSource = LocalJSONDataSource()) {
        self.dataSource = dataSource
    }

    func fetchSubscribedChannels() async throws -> [Channel] {
        let dtos: [ChannelDTO] = try dataSource.load("channels")
        return dtos.map { $0.toDomain() }
    }
}
