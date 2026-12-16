//
//  HomeViewState.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

/// The passive view in MVP. A SwiftUI View is a struct, so it can't be held weakly
/// by the Presenter; this small class plays the "view" role instead.
/// It makes no decisions: it just stores what the Presenter tells it, and SwiftUI redraws.
@Observable
final class HomeViewState: HomeViewProtocol {
    private(set) var isLoading = false
    private(set) var videos: [Video] = []
    private(set) var shorts: [Short] = []
    private(set) var categories: [String] = []
    private(set) var selectedCategory = ""
    private(set) var errorMessage: String?
    /// Not private(set): SwiftUI's fullScreenCover needs a binding to it.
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
