//
//  Store+Binding.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

extension Store {
    /// SwiftUI controls (tab bar, fullScreenCover) want a Binding.
    /// This one reads from the state and, instead of writing, dispatches an action,
    /// so even "set" goes through the reducer.
    func binding<Value>(
        get: @escaping (State) -> Value,
        send: @escaping (Value) -> Action
    ) -> Binding<Value> {
        Binding(
            get: { get(self.state) },
            set: { self.dispatch(send($0)) }
        )
    }
}
