//
//  AppViewModel.swift
//  Lemmeread-iOS
//
//  Created by kubilay.erdogan on 2025-12-09.
//

import Foundation
import Combine

@MainActor
class AppViewModel: ObservableObject {
    @Published var isOnline: Bool = true
    @Published var errorNotification: String? = nil

    private let networkMonitor: NetworkMonitor

    init() {
        self.networkMonitor = NetworkMonitor()
        // Sync initial state
        isOnline = networkMonitor.isOnline
        
        // Observe changes
        setupNetworkMonitoring()
    }

    private func setupNetworkMonitoring() {
        // Create a task to monitor changes
        Task {
            for await _ in networkMonitor.$isOnline.values {
                isOnline = networkMonitor.isOnline
            }
        }
    }

    func showError(_ message: String) {
        errorNotification = message
    }

    func dismissError() {
        errorNotification = nil
    }
}
