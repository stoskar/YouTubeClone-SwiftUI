//
//  JSONFileLoader.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Reads a JSON file bundled with the app and decodes it.
/// Shared by every mock service so none of them repeats the Bundle code.
struct JSONFileLoader {
    func load<T: Decodable>(_ fileName: String) throws -> T {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(T.self, from: data)
    }
}
