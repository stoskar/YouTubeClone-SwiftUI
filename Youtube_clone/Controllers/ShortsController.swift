//
//  ShortsController.swift
//  Youtube_clone
//
//  Created by sachin on 23/11/26.
//

import Foundation
import Observation

@Observable
final class ShortsController {
    private(set) var shorts: [Short] = []
    private(set) var errorMessage: String?

    func loadShorts() {
        guard let url = Bundle.main.url(forResource: "shorts", withExtension: "json") else {
            errorMessage = "shorts.json not found in the app bundle"
            return
        }

        do {
            let data = try Data(contentsOf: url)
            shorts = try JSONDecoder().decode([Short].self, from: data)
            errorMessage = nil
        } catch {
            errorMessage = "Could not load shorts: \(error.localizedDescription)"
        }
    }
}
