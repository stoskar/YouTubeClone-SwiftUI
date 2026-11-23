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
    private(set) var shorts: [Short] = []
    private(set) var errorMessage: String?

    func loadContent() {
        do {
            videos = try loadJSON("videos")
            shorts = try loadJSON("shorts")
            errorMessage = nil
        } catch {
            errorMessage = "Could not load content: \(error.localizedDescription)"
        }
    }

    private func loadJSON<T: Decodable>(_ fileName: String) throws -> [T] {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([T].self, from: data)
    }
}
