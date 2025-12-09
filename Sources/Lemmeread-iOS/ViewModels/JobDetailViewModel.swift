import Foundation
import SwiftUI

/// ViewModel managing job detail, transcript, and summary state
@MainActor
final class JobDetailViewModel: ObservableObject {
    @Published var job: Job
    @Published var transcript: Transcript?
    @Published var summary: Summary?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let jobService: JobService
    private let transcriptService: TranscriptService
    private var pollingTask: Task<Void, Never>?
    
    init(job: Job, jobService: JobService, transcriptService: TranscriptService) {
        self.job = job
        self.jobService = jobService
        self.transcriptService = transcriptService
    }
    
    /// Load transcript and summary for the job
    func loadTranscriptAndSummary() async {
        guard job.status == .completed else { return }
        
        isLoading = true
        errorMessage = nil
        
        do {
            let (fetchedTranscript, fetchedSummary) = try await transcriptService.fetchTranscriptAndSummary(for: job.id)
            transcript = fetchedTranscript
            summary = fetchedSummary
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = "Failed to load transcript: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Refresh job detail (poll for status update)
    func refreshJobDetail() async {
        do {
            job = try await jobService.fetchJob(by: job.id)
            
            // If job just completed, load transcript and summary
            if job.status == .completed && transcript == nil {
                await loadTranscriptAndSummary()
            }
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = "Failed to refresh job: \(error.localizedDescription)"
        }
    }
    
    /// Start polling for job status updates
    /// - Parameter interval: Polling interval in seconds (default: 5.0)
    func startPolling(interval: TimeInterval = 5.0) {
        pollingTask?.cancel()
        
        pollingTask = Task {
            while !Task.isCancelled {
                await refreshJobDetail()
                
                // Stop polling if job is completed or failed
                if job.status == .completed || job.status == .failed {
                    break
                }
                
                try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
            }
        }
    }
    
    /// Stop polling for job status updates
    func stopPolling() {
        pollingTask?.cancel()
        pollingTask = nil
    }
    
    // MARK: - Computed Properties
    
    var isProcessing: Bool {
        job.status == .processing || job.status == .pending
    }
    
    var canReadTranscript: Bool {
        job.status == .completed && transcript != nil && summary != nil
    }
    
    var jobMetadata: [(String, String)] {
        var metadata: [(String, String)] = []
        metadata.append(("URL", job.url))
        metadata.append(("Status", job.status.rawValue))
        metadata.append(("Created", job.createdAt.formatted(date: .abbreviated, time: .shortened)))
        
        if let completedAt = job.completedAt {
            metadata.append(("Completed", completedAt.formatted(date: .abbreviated, time: .shortened)))
        }
        
        if let error = job.errorMessage {
            metadata.append(("Error", error))
        }
        
        return metadata
    }
    
    deinit {
        pollingTask?.cancel()
    }
}
