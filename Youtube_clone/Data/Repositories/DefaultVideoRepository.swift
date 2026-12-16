//
//  DefaultVideoRepository.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Data layer's answer to the Domain's VideoRepository contract:
/// load DTOs from the data source, hand back domain entities.
struct DefaultVideoRepository: VideoRepository {
    private let dataSource: LocalJSONDataSource

    init(dataSource: LocalJSONDataSource = LocalJSONDataSource()) {
        self.dataSource = dataSource
    }

    func fetchVideos() async throws -> [Video] {
        let dtos: [VideoDTO] = try dataSource.load("videos")
        return dtos.map { $0.toDomain() }
    }

    func fetchShorts() async throws -> [Short] {
        let dtos: [ShortDTO] = try dataSource.load("shorts")
        return dtos.map { $0.toDomain() }
    }
}
