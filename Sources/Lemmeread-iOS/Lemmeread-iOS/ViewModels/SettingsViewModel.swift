//
//  SettingsViewModel.swift
//  Lemmeread-iOS
//
//  Created by kubilay.erdogan on 2025-12-09.
//

import Foundation
import Combine

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var pollingInterval: Int {
        didSet {
            UserDefaults.standard.set(pollingInterval, forKey: "pollingInterval")
        }
    }

    private let defaultPollingInterval = 5
    private let minPollingInterval = 3
    private let maxPollingInterval = 10

    init() {
        let savedInterval = UserDefaults.standard.integer(forKey: "pollingInterval")
        if savedInterval > 0 && savedInterval >= minPollingInterval && savedInterval <= maxPollingInterval {
            self.pollingInterval = savedInterval
        } else {
            self.pollingInterval = defaultPollingInterval
            UserDefaults.standard.set(defaultPollingInterval, forKey: "pollingInterval")
        }
    }

    var pollingIntervalRange: ClosedRange<Int> {
        minPollingInterval...maxPollingInterval
    }

    var pollingIntervalDescription: String {
        "\(pollingInterval) seconds"
    }
}
