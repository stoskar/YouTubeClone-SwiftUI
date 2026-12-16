//
//  ShortsPresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

final class ShortsPresenter {
    private weak var view: ShortsViewProtocol?
    private let interactor: ShortsInteractorInputProtocol
    private let router: ShortsRouterProtocol

    private var shorts: [Short] = []
    private var likedShortIDs: Set<String> = []
    private var dislikedShortIDs: Set<String> = []
    private var subscribedHandles: Set<String> = []

    init(view: ShortsViewProtocol, interactor: ShortsInteractorInputProtocol, router: ShortsRouterProtocol) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }
}

// MARK: - View → Presenter

extension ShortsPresenter: ShortsPresenterProtocol {
    func viewDidLoad() async {
        view?.displayLoading(true)
        await interactor.fetchShorts()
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
}

// MARK: - Interactor → Presenter

extension ShortsPresenter: ShortsInteractorOutputProtocol {
    func didFetchShorts(_ shorts: [Short]) {
        self.shorts = shorts
        view?.displayLoading(false)
        showShorts()
        view?.displayError(nil)
    }

    func didFailToFetchShorts(_ error: Error) {
        view?.displayLoading(false)
        view?.displayError("Could not load shorts: \(error.localizedDescription)")
    }
}

// MARK: - Presentation logic

private extension ShortsPresenter {
    /// After every change, rebuild the display items and push them to the view.
    func showShorts() {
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

    func compact(_ number: Int) -> String {
        number.formatted(.number.notation(.compactName))
    }
}
