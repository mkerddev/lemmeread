//
//  ContentView.swift
//  Lemmeread-iOS
//
//  Created by kubilay.erdogan on 2025-12-09.
//

import SwiftUI

struct ContentView: View {
    @Binding var sharedURL: URL?
    @StateObject private var jobsListViewModel: JobsListViewModel
    @StateObject private var settingsViewModel: SettingsViewModel
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var selectedTab = 0

    init(sharedURL: Binding<URL?>) {
        _sharedURL = sharedURL

        // Initialize services
        let apiClient = URLSessionAPIClient()
        let jobService = JobService(apiClient: apiClient)
        _jobsListViewModel = StateObject(wrappedValue: JobsListViewModel(jobService: jobService))
        _settingsViewModel = StateObject(wrappedValue: SettingsViewModel())
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            // Jobs Tab
            JobsListView(viewModel: jobsListViewModel)
                .tabItem {
                    Label("Jobs", systemImage: "list.bullet")
                }
                .tag(0)
                .onChange(of: sharedURL) { _, newURL in
                    if let url = newURL {
                        Task {
                            await submitJob(url: url)
                            sharedURL = nil
                        }
                    }
                }

            // Settings Tab
            SettingsView(viewModel: settingsViewModel)
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(1)
        }
    }

    private func submitJob(url: URL) async {
        // Check if offline
        if !appViewModel.isOnline {
            appViewModel.showError("Cannot submit job while offline. Please check your internet connection.")
            return
        }

        let apiClient = URLSessionAPIClient()
        let jobService = JobService(apiClient: apiClient)

        do {
            _ = try await jobService.submitJob(url: url)
            await jobsListViewModel.loadJobs()
            selectedTab = 0 // Switch to Jobs tab
        } catch let error as APIError {
            // Handle specific error types
            let errorMessage = error.errorDescription ?? "Unknown error"
            if errorMessage.contains("not a valid YouTube") {
                appViewModel.showError("This URL is not a valid YouTube link")
            } else if errorMessage.contains("Check your connection") {
                appViewModel.showError("Network error. Please check your internet connection and try again.")
            } else {
                appViewModel.showError("Failed to submit job: \(errorMessage)")
            }
            jobsListViewModel.errorMessage = errorMessage
        } catch {
            appViewModel.showError("Failed to submit job: \(error.localizedDescription)")
            jobsListViewModel.errorMessage = "Failed to submit job: \(error.localizedDescription)"
        }
    }
}

#Preview {
    @Previewable @State var sharedURL: URL? = nil
    ContentView(sharedURL: $sharedURL)
        .environmentObject(AppViewModel())
}
