//
//  PollingServiceTests.swift
//  Lemmeread-iOSTests
//
//  Created by kubilay.erdogan on 2025-12-09.
//

import Testing
@testable import Lemmeread_iOS

@Suite("PollingService Tests")
struct PollingServiceTests {
    actor TickCounter {
        var count: Int = 0

        func increment() {
            count += 1
        }

        func getCount() -> Int {
            count
        }

        func reset() {
            count = 0
        }
    }

    @Test("Start polling calls tick closure at intervals")
    @MainActor
    func testStartPollingCallsTickClosure() async {
        let counter = TickCounter()
        let sendableTickClosure: @Sendable () async -> Void = {
            await counter.increment()
        }

        let pollingService = PollingService(interval: 0.1, onTick: sendableTickClosure)
        pollingService.start()

        // Let the polling run for a few intervals
        try? await Task.sleep(nanoseconds: 250_000_000) // 0.25 seconds

        pollingService.stop()

        // Should have ticked at least 2-3 times with 0.1 second interval
        let count = await counter.getCount()
        #expect(count >= 2)
    }

    @Test("Stop polling stops timer")
    @MainActor
    func testStopPollingStopsTimer() async {
        let counter = TickCounter()
        let sendableTickClosure: @Sendable () async -> Void = {
            await counter.increment()
        }

        let pollingService = PollingService(interval: 0.1, onTick: sendableTickClosure)
        pollingService.start()

        try? await Task.sleep(nanoseconds: 150_000_000) // 0.15 seconds
        let countBeforeStop = await counter.getCount()

        pollingService.stop()
        try? await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds

        // Count should not increase after stop
        let countAfterStop = await counter.getCount()
        #expect(countAfterStop == countBeforeStop)
    }

    @Test("Multiple starts replace previous timer")
    @MainActor
    func testMultipleStartsReplaceTimer() async {
        let counter = TickCounter()
        let sendableTickClosure: @Sendable () async -> Void = {
            await counter.increment()
        }

        let pollingService = PollingService(interval: 0.1, onTick: sendableTickClosure)
        pollingService.start()

        try? await Task.sleep(nanoseconds: 150_000_000)
        let firstCount = await counter.getCount()

        pollingService.start() // Start again
        await counter.reset() // Reset counter

        try? await Task.sleep(nanoseconds: 150_000_000)
        let secondCount = await counter.getCount()

        pollingService.stop()

        // Both phases should have similar tick counts
        #expect(firstCount >= 1)
        #expect(secondCount >= 1)
    }

    @Test("Timer can be stopped and restarted")
    @MainActor
    func testStopAndRestartTimer() async {
        let counter = TickCounter()
        let sendableTickClosure: @Sendable () async -> Void = {
            await counter.increment()
        }

        let pollingService = PollingService(interval: 0.1, onTick: sendableTickClosure)

        // Start and let it run
        pollingService.start()
        try? await Task.sleep(nanoseconds: 150_000_000)
        let count1 = await counter.getCount()

        // Stop
        pollingService.stop()
        await counter.reset()

        // Start again
        pollingService.start()
        try? await Task.sleep(nanoseconds: 150_000_000)
        let count2 = await counter.getCount()

        pollingService.stop()

        // Both runs should have produced ticks
        #expect(count1 >= 1)
        #expect(count2 >= 1)
    }
}
