import SwiftUI

/// SwiftUI view displaying list of jobs with status and action buttons
struct JobsListView: View {
    @StateObject private var viewModel: JobsListViewModel
    @State private var selectedSortOption: JobsListViewModel.SortOption = .newest
    @Environment(\.scenePhase) var scenePhase

    init(viewModel: JobsListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Content
                if viewModel.isLoading && viewModel.jobs.isEmpty {
                    // Loading state
                    loadingState
                } else if viewModel.jobs.isEmpty && !viewModel.isLoading {
                    // Empty state
                    emptyState
                } else {
                    // Jobs list
                    jobsList
                }

                // Error handling
                if let error = viewModel.errorMessage {
                    errorBanner(error)
                }
            }
            .navigationTitle("Jobs")
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    sortMenu
                }
                ToolbarItem(placement: .topBarLeading) {
                    refreshButton
                }
            }
#endif
            .task {
                await viewModel.loadJobs()
                // Start polling with default interval
                let pollingInterval = UserDefaults.standard.integer(forKey: "pollingInterval")
                let interval = pollingInterval > 0 ? pollingInterval : 5
                viewModel.startPolling(interval: interval)
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    // Resume polling when app returns to foreground
                    let pollingInterval = UserDefaults.standard.integer(forKey: "pollingInterval")
                    let interval = pollingInterval > 0 ? pollingInterval : 5
                    viewModel.startPolling(interval: interval)
                } else if newPhase == .background {
                    // Pause polling when app goes to background
                    viewModel.stopPolling()
                }
            }
            .onDisappear {
                viewModel.stopPolling()
            }
        }
    }

    // MARK: - Views

    private var loadingState: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5, anchor: .center)
            Text("Fetching jobs...")
                .font(.body)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.98, green: 0.98, blue: 0.98))
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "video.badge.questionmark")
                .font(.system(size: 48))
                .foregroundColor(.secondary)

            Text("No jobs yet")
                .font(.headline)

            Text("Share a YouTube URL to get started")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.98, green: 0.98, blue: 0.98))
    }

    private var jobsList: some View {
        List {
            ForEach(viewModel.sortedJobs) { job in
                NavigationLink(destination: JobDetailView(job: job)) {
                    jobRow(job)
                }
            }
            .onDelete { indexSet in
                for index in indexSet {
                    let job = viewModel.sortedJobs[index]
                    Task {
                        await viewModel.deleteJob(job.id)
                    }
                }
            }
        }
        .listStyle(.plain)
    }

    private func jobRow(_ job: Job) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(job.url)
                    .font(.body)
                    .lineLimit(1)

                HStack {
                    statusBadge(job.status)
                    Text(job.createdAt, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }

    private func statusBadge(_ status: Job.JobStatus) -> some View {
        Text(status.rawValue)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(statusColor(status))
            .foregroundColor(.white)
            .cornerRadius(4)
    }

    private func statusColor(_ status: Job.JobStatus) -> Color {
        switch status {
        case .pending: return .orange
        case .processing: return .blue
        case .completed: return .green
        case .failed: return .red
        }
    }

    private var sortMenu: some View {
        Menu {
            Picker("Sort", selection: $selectedSortOption) {
                ForEach(JobsListViewModel.SortOption.allCases, id: \.self) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .onChange(of: selectedSortOption) { _, newValue in
                viewModel.sortJobs(by: newValue)
            }
        } label: {
            Image(systemName: "arrow.up.arrow.down")
        }
    }

    private var refreshButton: some View {
        Button {
            Task {
                await viewModel.refreshJobs()
            }
        } label: {
            Image(systemName: "arrow.clockwise")
        }
    }

    private func errorBanner(_ message: String) -> some View {
        VStack {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.white)
                Text(message)
                    .font(.caption)
                    .foregroundColor(.white)
                Spacer()
            }
            .padding()
            .background(Color.red)
            .cornerRadius(8)
            .padding()
            Spacer()
        }
    }
}

// MARK: - Preview

// Note: Full preview requires test doubles. In Phase 3, we'll add environment setup for previews.
// #Preview {
//     JobsListView(viewModel: JobsListViewModel(jobService: JobService(apiClient: MockAPIClient())))
// }
