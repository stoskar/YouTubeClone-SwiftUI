//
//  ShortsPresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Display model: one short, with everything already decided and formatted.
/// The view draws it as-is and never looks at like counts or sets itself.
struct ShortItem: Identifiable {
    let short: Short
    let likeText: String
    let commentText: String
    let isLiked: Bool
    let isDisliked: Bool
    let isSubscribed: Bool

    var id: String { short.id }
}

protocol ShortsViewProtocol: AnyObject {
    func displayLoading(_ isLoading: Bool)
    func displayShorts(_ items: [ShortItem])
    func displayError(_ message: String?)
}

final class ShortsPresenter {
    private weak var view: ShortsViewProtocol?
    private let videoService: VideoService
    private let startShortID: String?

    private var shorts: [Short] = []
    private var likedShortIDs: Set<String> = []
    private var dislikedShortIDs: Set<String> = []
    private var subscribedHandles: Set<String> = []

    init(
        view: ShortsViewProtocol,
        startShortID: String? = nil,
        videoService: VideoService = MockVideoService()
    ) {
        self.view = view
        self.startShortID = startShortID
        self.videoService = videoService
    }

    // MARK: - Events from the view

    func viewDidLoad() async {
        view?.displayLoading(true)
        defer { view?.displayLoading(false) }

        do {
            let loaded = try await videoService.fetchShorts()
            shorts = startingAtSelectedShort(loaded)
            showShorts()
            view?.displayError(nil)
        } catch {
            view?.displayError("Could not load shorts: \(error.localizedDescription)")
        }
    }

    func didTapLike(_ short: Short) {
        if likedShortIDs.contains(short.id) {
            likedShortIDs.remove(short.id)
        } else {
            likedShortIDs.insert(short.id)
            dislikedShortIDs.remove(short.id)
        }
        showShorts()
    }

    func didTapDislike(_ short: Short) {
        if dislikedShortIDs.contains(short.id) {
            dislikedShortIDs.remove(short.id)
        } else {
            dislikedShortIDs.insert(short.id)
            likedShortIDs.remove(short.id)
        }
        showShorts()
    }

    func didTapSubscribe(_ short: Short) {
        if subscribedHandles.contains(short.channelHandle) {
            subscribedHandles.remove(short.channelHandle)
        } else {
            subscribedHandles.insert(short.channelHandle)
        }
        showShorts()
    }

    // MARK: - Presentation logic

    /// After every change, rebuild the display items and push them to the view.
    private func showShorts() {
        let items = shorts.map { short in
            let isLiked = likedShortIDs.contains(short.id)
            return ShortItem(
                short: short,
                likeText: compact(short.likeCount + (isLiked ? 1 : 0)),
                commentText: compact(short.commentCount),
                isLiked: isLiked,
                isDisliked: dislikedShortIDs.contains(short.id),
                isSubscribed: subscribedHandles.contains(short.channelHandle)
            )
        }
        view?.displayShorts(items)
    }

    /// Rotates the list so the short tapped on Home plays first.
    private func startingAtSelectedShort(_ shorts: [Short]) -> [Short] {
        guard let startShortID,
              let index = shorts.firstIndex(where: { $0.id == startShortID }) else {
            return shorts
        }
        return Array(shorts[index...] + shorts[..<index])
    }

    private func compact(_ number: Int) -> String {
        number.formatted(.number.notation(.compactName))
    }
}
