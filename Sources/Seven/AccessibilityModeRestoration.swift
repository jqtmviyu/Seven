import Foundation
import os

/// Tracks AX-mode restorations submitted by accessibility sessions so quit and session end can wait for them without cross-process AX calls.
final class AccessibilityModeRestorations: Sendable {
    static let shared = AccessibilityModeRestorations()
    private struct State: Sendable {
        var tasks: [UUID: Task<Void, Never>] = [:]
        var terminating = false
    }
    private let state = OSAllocatedUnfairLock(initialState: State())
    var isTerminating: Bool { state.withLock { $0.terminating } }

    func track(_ task: Task<Void, Never>) {
        let id = UUID()
        state.withLock { $0.tasks[id] = task }
        Task.detached { [self] in
            await task.value
            state.withLock { $0.tasks[id] = nil }
        }
    }

    /// Callers must cancel active sessions before taking the snapshot; later sessions must not enable AX mode.
    func beginTermination() -> Task<Void, Never> {
        let tasks = state.withLock { state in
            state.terminating = true
            return Array(state.tasks.values)
        }
        return Task.detached { for task in tasks { await task.value } }
    }
}
