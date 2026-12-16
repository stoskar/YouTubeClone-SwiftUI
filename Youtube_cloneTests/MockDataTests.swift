//
//  MockDataTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Testing
@testable import Youtube_clone

/// Shared smoke test: the app bundle (which hosts these tests) ships the mock JSON
/// that every pattern loads. If this fails, nothing else can work.
struct MockDataTests {
    @Test(arguments: ["videos", "shorts", "channels", "playlists", "user"])
    func bundleContainsMockJSON(fileName: String) {
        #expect(Bundle.main.url(forResource: fileName, withExtension: "json") != nil)
    }
}
