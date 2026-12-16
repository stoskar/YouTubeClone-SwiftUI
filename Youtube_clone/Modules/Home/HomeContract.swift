//
//  HomeContract.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

// One file listing every conversation inside the Home module.
// Each arrow in VIPER is a protocol, so any piece can be swapped or faked in a test.

/// Presenter → View: "show this".
protocol HomeViewProtocol: AnyObject {
    func displayLoading(_ isLoading: Bool)
    func displayVideos(_ videos: [Video])
    func displayCategories(_ categories: [String], selected: String)
    func displayShorts(_ shorts: [Short])
    func displayError(_ message: String?)
    func showVideoDetail(_ video: Video)
    func hideVideoDetail()
}

/// View → Presenter: "this happened".
protocol HomePresenterProtocol: AnyObject {
    func viewDidLoad() async
    func didSelectCategory(_ category: String)
    func didSelectVideo(_ video: Video)
    func didCloseVideo()
    func didTapShort(_ short: Short)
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
/// SwiftUI navigation is driven by state, so the Presenter tells the view *when* to show
/// a screen and the Router builds *what* is shown.
protocol HomeRouterProtocol: AnyObject {
    func makeVideoDetailView(for video: Video, onClose: @escaping () -> Void) -> AnyView
    /// Leaves the module: the tab switch belongs to MainTabView.
    func openShort(_ short: Short)
}
