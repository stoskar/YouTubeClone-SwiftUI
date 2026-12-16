//
//  ShortsInteractor.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

final class ShortsInteractor: ShortsInteractorInputProtocol {
    weak var presenter: ShortsInteractorOutputProtocol?
    private let videoService: VideoService
    private let startShortID: String?

    init(startShortID: String? = nil, videoService: VideoService = MockVideoService()) {
        self.startShortID = startShortID
        self.videoService = videoService
    }

    func fetchShorts() async {
        do {
            let shorts = try await videoService.fetchShorts()
            presenter?.didFetchShorts(startingAtSelectedShort(shorts))
        } catch {
            presenter?.didFailToFetchShorts(error)
        }
    }

    /// Business rule: the short tapped on Home plays first, the rest follow in order.
    private func startingAtSelectedShort(_ shorts: [Short]) -> [Short] {
        guard let startShortID,
              let index = shorts.firstIndex(where: { $0.id == startShortID }) else {
            return shorts
        }
        return Array(shorts[index...] + shorts[..<index])
    }
}
