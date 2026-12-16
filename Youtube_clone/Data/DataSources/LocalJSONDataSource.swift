//
//  LocalJSONDataSource.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Lowest level of the Data layer: reads a JSON file bundled with the app.
/// A RemoteDataSource (URLSession + YouTube API) would sit beside it later.
struct LocalJSONDataSource {
    func load<T: Decodable>(_ fileName: String) throws -> T {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(T.self, from: data)
    }
}
