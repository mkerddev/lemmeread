import Testing
import Foundation
@testable import lemmeread_rest_api

/// Mock implementation of CLIService for testing
struct MockCLIService: CLIService {
    var downloadResult: Result<String, Error>
    var summarizeResult: Result<String, Error>

    init(
        downloadResult: Result<String, Error> = .success("/tmp/transcript.txt"),
        summarizeResult: Result<String, Error> = .success("This is a summary.")
    ) {
        self.downloadResult = downloadResult
        self.summarizeResult = summarizeResult
    }

    func downloadTranscript(videoID: String) async throws -> String {
        switch downloadResult {
        case .success(let path):
            return path
        case .failure(let error):
            throw error
        }
    }

    func summarizeTranscript(filePath: String) async throws -> String {
        switch summarizeResult {
        case .success(let summary):
            return summary
        case .failure(let error):
            throw error
        }
    }
}

@Suite("CLIService Tests")
struct CLIServiceTests {

    @Test("Mock CLI download succeeds")
    func testMockDownloadSuccess() async throws {
        let mock = MockCLIService(downloadResult: .success("/tmp/test-transcript.txt"))

        let path = try await mock.downloadTranscript(videoID: "test123")
        #expect(path == "/tmp/test-transcript.txt")
    }

    @Test("Mock CLI download fails")
    func testMockDownloadFailure() async {
        let mock = MockCLIService(downloadResult: .failure(CLIError.timeout))

        await #expect(throws: CLIError.self) {
            try await mock.downloadTranscript(videoID: "test123")
        }
    }

    @Test("Mock CLI summarize succeeds")
    func testMockSummarizeSuccess() async throws {
        let mock = MockCLIService(summarizeResult: .success("Test summary content"))

        let summary = try await mock.summarizeTranscript(filePath: "/tmp/test.txt")
        #expect(summary == "Test summary content")
    }

    @Test("Mock CLI summarize fails")
    func testMockSummarizeFailure() async {
        let mock = MockCLIService(summarizeResult: .failure(CLIError.timeout))

        await #expect(throws: CLIError.self) {
            try await mock.summarizeTranscript(filePath: "/tmp/test.txt")
        }
    }
}
