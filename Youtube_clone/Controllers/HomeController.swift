//
//  HomeController.swift
//  Youtube_clone
//
//  Created by sachin on 23/11/26.
//

import Foundation
import Observation

@Observable
final class HomeController {
    private(set) var videos: [Video] = []
    private(set) var errorMessage: String?

    func loadVideos() {
        guard let url = Bundle.main.url(forResource: "videos", withExtension: "json") else {
            errorMessage = "videos.json not found in the app bundle"
            return
        }

        do {
            let data = try Data(contentsOf: url)
            videos = try JSONDecoder().decode([Video].self, from: data)
            errorMessage = nil
        } catch {
            errorMessage = "Could not load videos: \(error.localizedDescription)"
        }
    }
}
