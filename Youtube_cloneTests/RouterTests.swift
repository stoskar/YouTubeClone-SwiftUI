//
//  RouterTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct RouterTests {
    @Test func homeRouterPassesTappedShortOutOfTheModule() {
        var opened: Short?
        let router = HomeRouter(onShortTapped: { opened = $0 })

        router.openShort(TestData.short(id: "s"))

        #expect(opened?.id == "s")
    }
}
