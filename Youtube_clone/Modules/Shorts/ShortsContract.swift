//
//  ShortsContract.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Display model: one short with everything already decided and formatted.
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

protocol ShortsPresenterProtocol: AnyObject {
    func viewDidLoad() async
    func didTapLike(_ short: Short)
    func didTapDislike(_ short: Short)
    func didTapSubscribe(_ short: Short)
}

protocol ShortsInteractorInputProtocol: AnyObject {
    func fetchShorts() async
}

protocol ShortsInteractorOutputProtocol: AnyObject {
    func didFetchShorts(_ shorts: [Short])
    func didFailToFetchShorts(_ error: Error)
}

/// Shorts has no screens to open yet; the Router still builds the module.
protocol ShortsRouterProtocol: AnyObject {}
