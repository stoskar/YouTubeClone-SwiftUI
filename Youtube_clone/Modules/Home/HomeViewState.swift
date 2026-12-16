//
//  HomeViewState.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

/// The Presenter needs a weak reference to its view, and a SwiftUI View is a struct,
/// so this small class plays the "view" role. It stores what it's told and decides nothing.
@Observable
final class HomeViewState: HomeViewProtocol {
    private(set) var isLoading = false
    private(set) var videos: [Video] = []
    private(set) var shorts: [Short] = []
    private(set) var categories: [String] = []
    private(set) var selectedCategory = ""
    private(set) var errorMessage: String?
    /// Not private(set): fullScreenCover needs a binding to it.
    var selectedVideo: Video?

    func displayLoading(_ isLoading: Bool) {
        self.isLoading = isLoading
    }

    func displayVideos(_ videos: [Video]) {
        self.videos = videos
    }

    func displayCategories(_ categories: [String], selected: String) {
        self.categories = categories
        selectedCategory = selected
    }

    func displayShorts(_ shorts: [Short]) {
        self.shorts = shorts
    }

    func displayError(_ message: String?) {
        errorMessage = message
    }

    func showVideoDetail(_ video: Video) {
        selectedVideo = video
    }

    func hideVideoDetail() {
        selectedVideo = nil
    }
}
