//
//  ContentView.swift
//  Lemmeread-iOS
//
//  Created by kubilay.erdogan on 2025-12-09.
//

import SwiftUI

struct ContentView: View {
    @Binding var sharedURL: URL?
    @StateObject private var viewModel: JobsListViewModel
    
    init(sharedURL: Binding<URL?>) {
        _sharedURL = sharedURL
        
        // Initialize services
        let apiClient = URLSessionAPIClient()
        let jobService = JobService(apiClient: apiClient)
        _viewModel = StateObject(wrappedValue: JobsListViewModel(jobService: jobService))
    }
    
    var body: some View {
        JobsListView(viewModel: viewModel)
            .onChange(of: sharedURL) { _, newURL in
                if let url = newURL {
                    // Handle shared URL by submitting a new job
                    Task {
                        await submitJob(url: url)
                        sharedURL = nil
                    }
                }
            }
    }
    
    private func submitJob(url: URL) async {
        let apiClient = URLSessionAPIClient()
        let jobService = JobService(apiClient: apiClient)
        
        do {
            _ = try await jobService.submitJob(url: url)
            await viewModel.loadJobs() // Refresh jobs list
        } catch {
            viewModel.errorMessage = "Failed to submit job: \(error.localizedDescription)"
        }
    }
}

#Preview {
    @Previewable @State var sharedURL: URL? = nil
    ContentView(sharedURL: $sharedURL)
}
