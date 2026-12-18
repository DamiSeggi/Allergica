import Network
import Observation

/// Observes connectivity so the app can block usage while offline.
@Observable
final class NetworkMonitor {
    private(set) var isOnline = true

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let online = path.status == .satisfied
            Task { @MainActor in
                self?.isOnline = online
            }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }

    /// Re-reads the current network state, used by the "Try again" action.
    func retry() {
        isOnline = monitor.currentPath.status == .satisfied
    }
}
