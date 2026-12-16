//
//  HomeContract.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

// One file listing every conversation inside the Home module.
// Each arrow in VIPER is a protocol, so any piece can be swapped or faked in a test.

/// Presenter → View: "show this".
protocol HomeViewProtocol: AnyObject {
    func displayLoading(_ isLoading: Bool)
    func displayVideos(_ videos: [Video])
    func displayCategories(_ categories: [String], selected: String)
    func displayShorts(_ shorts: [Short])
    func displayError(_ message: String?)
}

/// View → Presenter: "this happened".
protocol HomePresenterProtocol: AnyObject {
    func viewDidLoad() async
    func didSelectCategory(_ category: String)
}

/// Presenter → Interactor: "go get data".
protocol HomeInteractorInputProtocol: AnyObject {
    func fetchFeed() async
}

/// Interactor → Presenter: "here is the result".
protocol HomeInteractorOutputProtocol: AnyObject {
    func didFetchFeed(videos: [Video], shorts: [Short])
    func didFailToFetchFeed(_ error: Error)
}

/// Presenter → Router: "take the user somewhere else".
protocol HomeRouterProtocol: AnyObject {}
