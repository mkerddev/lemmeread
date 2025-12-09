//
//  PollingService.swift
//  Lemmeread-iOS
//
//  Created by kubilay.erdogan on 2025-12-09.
//

import Foundation

final class PollingService {
    private var timer: Timer?
    private let interval: TimeInterval
    private let onTick: @Sendable () async -> Void

    @MainActor
    init(interval: TimeInterval, onTick: @escaping @Sendable () async -> Void) {
        self.interval = interval
        self.onTick = onTick
    }

    @MainActor
    func start() {
        // Cancel existing timer
        stop()

        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task {
                await self?.onTick()
            }
        }
    }

    @MainActor
    func stop() {
        timer?.invalidate()
        timer = nil
    }
}
