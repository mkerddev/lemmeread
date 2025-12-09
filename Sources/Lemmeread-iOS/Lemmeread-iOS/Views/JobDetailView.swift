import SwiftUI

/// View displaying job details and transcript/summary reader
struct JobDetailView: View {
    @StateObject private var viewModel: JobDetailViewModel

    init(job: Job, jobService: JobService? = nil, transcriptService: TranscriptService? = nil) {
        // For production use, we'd inject the services via environment
        // For now, create default instances (this will be enhanced in Phase 3)
        let apiClient = URLSessionAPIClient()
        let jobSvc = jobService ?? JobService(apiClient: apiClient)
        let transcriptSvc = transcriptService ?? TranscriptService(apiClient: apiClient)

        _viewModel = StateObject(wrappedValue: JobDetailViewModel(
            job: job,
            jobService: jobSvc,
            transcriptService: transcriptSvc
        ))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Status indicator
                HStack {
                    Text("Status:")
                        .font(.headline)
                    statusBadge(viewModel.job.status)

                    if viewModel.isProcessing {
                        ProgressView()
                            .scaleEffect(0.8)
                    }
                }

                // Error message
                if let error = viewModel.job.errorMessage {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.red)
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                }

                // Job metadata
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(viewModel.jobMetadata, id: \.0) { key, value in
                        metadataRow(key, value)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(red: 0.95, green: 0.95, blue: 0.96))
                .cornerRadius(8)

                // Read transcript button for completed jobs
                if viewModel.canReadTranscript,
                   let transcript = viewModel.transcript,
                   let summary = viewModel.summary {
                    NavigationLink(destination: TranscriptReaderView(transcript: transcript, summary: summary)) {
                        HStack {
                            Image(systemName: "book")
                            Text("Read Transcript")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }

                // Refresh button for pending/processing jobs
                if viewModel.isProcessing {
                    Button {
                        Task {
                            await viewModel.refreshJobDetail()
                        }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.clockwise")
                            Text("Refresh Status")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.secondary.opacity(0.2))
                        .foregroundColor(.primary)
                        .cornerRadius(8)
                    }
                }

                // Retry button for failed jobs
                if viewModel.job.status == .failed {
                    Button {
                        Task {
                            await retryJob()
                        }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Retry")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange.opacity(0.8))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }

                Spacer()
            }
            .padding()
#if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
#endif

            if viewModel.isLoading {
                VStack {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Loading...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle("Job Detail")
        .task {
            // Load transcript and summary if job is completed
            if viewModel.job.status == .completed {
                await viewModel.loadTranscriptAndSummary()
            }

            // Start polling if job is in progress
            if viewModel.isProcessing {
                viewModel.startPolling(interval: Constants.defaultPollingInterval)
            }
        }
        .onDisappear {
            viewModel.stopPolling()
        }
    }

    // MARK: - Helper Views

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

    private func metadataRow(_ key: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(key + ":")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
                .frame(width: 80, alignment: .leading)

            Text(value)
                .font(.caption)
                .foregroundColor(.primary)

            Spacer()
        }
    }

    private func retryJob() async {
        // Simply refresh the job - the API will determine if retry is possible
        // In a real implementation, this might call a dedicated retry endpoint
        await viewModel.refreshJobDetail()
    }
}

// MARK: - Preview

// Note: Preview requires test doubles. In Phase 3, we'll add proper preview support.
// #Preview {
//     NavigationStack {
//         JobDetailView(job: Job(
//             id: "1",
//             url: "https://youtube.com/watch?v=abc",
//             status: .completed,
//             createdAt: Date(),
//             completedAt: Date(),
//             errorMessage: nil
//         ))
//     }
// }