//
//  SettingsView.swift
//  Lemmeread-iOS
//
//  Created by kubilay.erdogan on 2025-12-09.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Polling Settings")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Job Status Polling Interval")
                            .font(.headline)
                        
                        Slider(
                            value: Binding(
                                get: { Double(viewModel.pollingInterval) },
                                set: { viewModel.pollingInterval = Int($0) }
                            ),
                            in: Double(viewModel.pollingIntervalRange.lowerBound)...Double(viewModel.pollingIntervalRange.upperBound),
                            step: 1
                        )
                        
                        Text(viewModel.pollingIntervalDescription)
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Text("The app will check for job status updates at the selected interval when the app is in the foreground.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView(viewModel: SettingsViewModel())
}
