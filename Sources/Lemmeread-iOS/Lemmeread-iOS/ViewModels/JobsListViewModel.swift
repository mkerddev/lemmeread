import Foundation
import SwiftUI
import Combine

/// ViewModel managing jobs list state and actions
@MainActor
final class JobsListViewModel: ObservableObject {
    @Published var jobs: [Job] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var sortOption: SortOption = .newest

    private let jobService: JobService
    private var pollingService: PollingService?

    enum SortOption: String, CaseIterable {
        case newest = "Newest"
        case oldest = "Oldest"
        case byStatus = "By Status"
    }

    init(jobService: JobService) {
        self.jobService = jobService
    }

    /// Load all jobs from API
    func loadJobs() async {
        isLoading = true
        errorMessage = nil

        do {
            jobs = try await jobService.fetchAllJobs()
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = "Failed to load jobs: \(error.localizedDescription)"
        }

        isLoading = false
    }

    /// Delete a job by ID
    /// - Parameter id: Job identifier
    func deleteJob(_ id: String) async {
        do {
            try await jobService.deleteJob(by: id)
            // Remove from local list
            jobs.removeAll { $0.id == id }
        } catch let error as APIError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = "Failed to delete job: \(error.localizedDescription)"
        }
    }

    /// Refresh jobs list (reload from API)
    func refreshJobs() async {
        await loadJobs()
    }

    /// Sort jobs by selected option
    /// - Parameter option: Sort option (newest, oldest, by status)
    func sortJobs(by option: SortOption) {
        sortOption = option
    }

    /// Start periodic polling for job status updates
    /// - Parameter interval: Time interval in seconds (default 5, range 3-10)
    func startPolling(interval: Int = 5) {
        let validInterval = max(3, min(10, interval))
        let timeInterval = TimeInterval(validInterval)

        pollingService = PollingService(interval: timeInterval) { [weak self] in
            await self?.refreshJobs()
        }
        pollingService?.start()
    }

    /// Stop periodic polling
    func stopPolling() {
        pollingService?.stop()
        pollingService = nil
    }

    /// Computed property for sorted jobs list
    var sortedJobs: [Job] {
        switch sortOption {
        case .newest:
            return jobs.sorted { $0.createdAt > $1.createdAt }
        case .oldest:
            return jobs.sorted { $0.createdAt < $1.createdAt }
        case .byStatus:
            return jobs.sorted { (job1, job2) in
                let statusOrder: [Job.JobStatus] = [.processing, .pending, .completed, .failed]
                let index1 = statusOrder.firstIndex(of: job1.status) ?? statusOrder.count
                let index2 = statusOrder.firstIndex(of: job2.status) ?? statusOrder.count
                return index1 < index2
            }
        }
    }
}
