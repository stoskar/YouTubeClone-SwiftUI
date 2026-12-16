//
//  Store.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

/// Async work a reducer asks the store to run, e.g. "load the videos".
/// When it finishes it may hand back one more action to dispatch.
/// Reducers stay pure: they *describe* the work, the Store *does* it.
struct Effect<Action> {
    let operation: (() async -> Action?)?

    static var none: Effect { Effect(operation: nil) }

    static func run(_ operation: @escaping () async -> Action?) -> Effect {
        Effect(operation: operation)
    }

    /// Wraps a feature's action in the app's action, e.g. HomeAction → AppAction.home.
    func map<Other>(_ transform: @escaping (Action) -> Other) -> Effect<Other> {
        guard let operation else { return .none }
        return .run { await operation().map(transform) }
    }
}

/// A reducer: (current state, action) → new state, plus any effect to run.
/// It is the ONLY place state is allowed to change.
typealias Reducer<State, Action, Environment> = (inout State, Action, Environment) -> Effect<Action>

/// The single source of truth. Views read `state` and send `dispatch(_:)`; nothing else.
@Observable
final class Store<State, Action, Environment> {
    private(set) var state: State

    private let reducer: Reducer<State, Action, Environment>
    private let environment: Environment

    init(initialState: State, reducer: @escaping Reducer<State, Action, Environment>, environment: Environment) {
        self.state = initialState
        self.reducer = reducer
        self.environment = environment
    }

    func dispatch(_ action: Action) {
        let effect = reducer(&state, action, environment)
        guard let operation = effect.operation else { return }

        Task {
            if let nextAction = await operation() {
                dispatch(nextAction)
            }
        }
    }
}
