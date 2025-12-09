import Foundation
import Network
import Combine

/// Monitors network connectivity status using NWPathMonitor
@MainActor
class NetworkMonitor: ObservableObject {
    @Published var isOnline = true
    @Published var isExpensive = false

    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue.global(qos: .background)
    private var isMonitoring = false

    init() {
        startMonitoring()
    }

    deinit {
        // Note: Cannot call stopMonitoring() in deinit as it's on MainActor
        // The monitor will be deallocated naturally
    }

    // MARK: - Public Methods

    /// Start monitoring network status
    func startMonitoring() {
        guard !isMonitoring else { return }
        isMonitoring = true

        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async { [weak self] in
                self?.updateStatus(path)
            }
        }
        monitor.start(queue: queue)
    }

    /// Stop monitoring network status
    func stopMonitoring() {
        guard isMonitoring else { return }
        isMonitoring = false
        monitor.cancel()
    }

    // MARK: - Private Methods

    private func updateStatus(_ path: NWPath) {
        isOnline = path.status == .satisfied
        isExpensive = path.isExpensive
    }
}

// MARK: - Mock for Testing

#if DEBUG
class MockNetworkMonitor: ObservableObject {
    @Published var isOnline: Bool
    @Published var isExpensive: Bool

    init(isOnline: Bool = true, isExpensive: Bool = false) {
        self.isOnline = isOnline
        self.isExpensive = isExpensive
    }

    func setOnline(_ online: Bool) {
        isOnline = online
    }
}
#endif
