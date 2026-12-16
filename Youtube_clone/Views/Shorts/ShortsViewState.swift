//
//  ShortsViewState.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

/// The passive view for ShortsPresenter: stores what it's told, decides nothing.
@Observable
final class ShortsViewState: ShortsViewProtocol {
    private(set) var isLoading = false
    private(set) var items: [ShortItem] = []
    private(set) var errorMessage: String?

    func displayLoading(_ isLoading: Bool) {
        self.isLoading = isLoading
    }

    func displayShorts(_ items: [ShortItem]) {
        self.items = items
    }

    func displayError(_ message: String?) {
        errorMessage = message
    }
}
