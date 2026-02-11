import Foundation

// MARK: - DAG Events

enum DAGEvent {
    case nodeStarted(id: String)
    case nodeFinished(id: String)
    case nodeError(id: String, error: String)
}

// MARK: - Event Bus

final class DAGEventBus {
    static let shared = DAGEventBus()

    private var observers: [(DAGEvent) -> Void] = []
    private let lock = NSLock()

    private init() {}

    func subscribe(_ observer: @escaping (DAGEvent) -> Void) {
        lock.lock()
        observers.append(observer)
        lock.unlock()
    }

    func emit(_ event: DAGEvent) {
        lock.lock()
        let listeners = observers
        lock.unlock()

        listeners.forEach { $0(event) }
    }
}
