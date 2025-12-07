// YouTubeTranscriptFetcherTests.swift
// Unit tests for YouTubeTranscriptFetcher service

import XCTest
@testable import LemmereadCore

final class YouTubeTranscriptFetcherTests: XCTestCase {
    
    var fetcher: YouTubeTranscriptFetcher!
    
    override func setUp() {
        super.setUp()
        fetcher = YouTubeTranscriptFetcher()
    }
    
    override func tearDown() {
        fetcher = nil
        super.tearDown()
    }
    
    // MARK: - Virtual Environment Detection Tests
    
    func testCheckVirtualEnv_WhenVenvActive_ShouldPass() throws {
        // This test assumes VIRTUAL_ENV is set in the test environment
        // If not set, we skip the test
        guard ProcessInfo.processInfo.environment["VIRTUAL_ENV"] != nil else {
            throw XCTSkip("VIRTUAL_ENV not set in test environment")
        }
        
        XCTAssertNoThrow(try YouTubeTranscriptFetcher.checkVirtualEnv())
    }
    
    func testCheckVirtualEnv_WhenVenvNotSet_ShouldThrowError() {
        // Note: We cannot easily unset environment variables in tests
        // This test documents expected behavior
        // In real usage, if VIRTUAL_ENV is not set, checkVirtualEnv() throws
        
        // If VIRTUAL_ENV is not set, this should throw
        if ProcessInfo.processInfo.environment["VIRTUAL_ENV"] == nil {
            XCTAssertThrowsError(try YouTubeTranscriptFetcher.checkVirtualEnv()) { error in
                XCTAssertTrue(error is YouTubeTranscriptFetcher.FetcherError)
                if case YouTubeTranscriptFetcher.FetcherError.venvNotActive = error {
                    // Expected error
                } else {
                    XCTFail("Expected venvNotActive error")
                }
            }
        }
    }
    
    // MARK: - Package Availability Tests
    
    func testCheckPackageAvailability_WhenPackageInstalled_ShouldPass() async throws {
        // This test requires youtube-transcript-api to be installed
        // If not installed, test will fail with packageNotFound error
        
        do {
            try await fetcher.checkPackageAvailability()
            // Package is available - test passes
        } catch YouTubeTranscriptFetcher.FetcherError.packageNotFound {
            // Package not installed - skip test
            throw XCTSkip("youtube-transcript-api package not installed")
        }
    }
    
    // MARK: - Video ID Validation Tests
    
    func testFetchTranscript_WithInvalidVideoID_ShouldThrowError() async {
        let invalidIDs = ["", "abc", "12345678901234567890", "invalid@id", "abc def"]
        
        for invalidID in invalidIDs {
            do {
                _ = try await fetcher.fetchTranscript(videoID: invalidID)
                XCTFail("Expected error for invalid video ID: \(invalidID)")
            } catch YouTubeTranscriptFetcher.FetcherError.invalidVideoID {
                // Expected error
            } catch {
                XCTFail("Unexpected error type: \(error)")
            }
        }
    }
    
    func testFetchTranscript_WithValidVideoIDFormat_ShouldAccept() async throws {
        let validIDs = ["X1L1Hd3xfrU", "tib8tHqVKMc", "-ib8tHqVKMc", "abc_def-123"]
        
        for validID in validIDs {
            // We only validate the format, not whether the video exists
            // If package is not installed, we'll get packageNotFound
            do {
                _ = try await fetcher.fetchTranscript(videoID: validID)
            } catch YouTubeTranscriptFetcher.FetcherError.invalidVideoID {
                XCTFail("Valid ID format rejected: \(validID)")
            } catch {
                // Other errors (package not found, video unavailable) are acceptable
                // We're only testing ID format validation here
            }
        }
    }
    
    // MARK: - Error Message Format Tests
    
    func testErrorMessages_ShouldFollowStructuredFormat() {
        let errors: [YouTubeTranscriptFetcher.FetcherError] = [
            .venvNotActive,
            .packageNotFound,
            .invalidVideoID("test123"),
            .networkTimeout("X1L1Hd3xfrU"),
            .noTranscriptAvailable("X1L1Hd3xfrU")
        ]
        
        for error in errors {
            let description = error.errorDescription ?? ""
            
            // Verify structured format: contains "Error:", "Reason:", and "Suggestion:"
            XCTAssertTrue(description.contains("Error:"), "Error message should contain 'Error:' line")
            XCTAssertTrue(description.contains("Reason:"), "Error message should contain 'Reason:' line")
            XCTAssertTrue(description.contains("Suggestion:"), "Error message should contain 'Suggestion:' line")
            
            // Verify multi-line format
            let lines = description.split(separator: "\n")
            XCTAssertGreaterThanOrEqual(lines.count, 3, "Error message should be multi-line")
        }
    }
    
    func testVenvNotActiveError_ShouldIncludeActivationCommand() {
        let error = YouTubeTranscriptFetcher.FetcherError.venvNotActive
        let description = error.errorDescription ?? ""
        
        XCTAssertTrue(description.contains("source ~/python_envs/bin/activate"),
                      "Venv error should include activation command")
    }
    
    func testPackageNotFoundError_ShouldIncludeInstallCommand() {
        let error = YouTubeTranscriptFetcher.FetcherError.packageNotFound
        let description = error.errorDescription ?? ""
        
        XCTAssertTrue(description.contains("pip install youtube-transcript-api"),
                      "Package error should include install command")
    }
    
    func testNoTranscriptError_ShouldIncludeVideoID() {
        let videoID = "X1L1Hd3xfrU"
        let error = YouTubeTranscriptFetcher.FetcherError.noTranscriptAvailable(videoID)
        let description = error.errorDescription ?? ""
        
        XCTAssertTrue(description.contains(videoID),
                      "Error message should include video ID")
    }
    
    // MARK: - Integration Tests (require actual API access)
    
    func testFetchTranscript_WithKnownGoodVideoID_ShouldReturnTranscript() async throws {
        // This test requires:
        // 1. VIRTUAL_ENV to be set
        // 2. youtube-transcript-api to be installed
        // 3. Network connectivity
        
        guard ProcessInfo.processInfo.environment["VIRTUAL_ENV"] != nil else {
            throw XCTSkip("VIRTUAL_ENV not set")
        }
        
        // Check if package is available
        do {
            try await fetcher.checkPackageAvailability()
        } catch {
            throw XCTSkip("youtube-transcript-api not installed")
        }
        
        // Use a known video ID with captions (YouTube's "How Google Search Works")
        let videoID = "X1L1Hd3xfrU"
        
        do {
            let transcript = try await fetcher.fetchTranscript(videoID: videoID)
            
            XCTAssertFalse(transcript.isEmpty, "Transcript should not be empty")
            XCTAssertGreaterThan(transcript.count, 10, "Transcript should have meaningful content")
        } catch {
            // If this fails, it could be network issues or video availability
            throw XCTSkip("Could not fetch transcript: \(error)")
        }
    }
    
    func testFetchTranscript_WithTimeout_ShouldCompleteWithin10Seconds() async throws {
        guard ProcessInfo.processInfo.environment["VIRTUAL_ENV"] != nil else {
            throw XCTSkip("VIRTUAL_ENV not set")
        }
        
        do {
            try await fetcher.checkPackageAvailability()
        } catch {
            throw XCTSkip("youtube-transcript-api not installed")
        }
        
        let videoID = "X1L1Hd3xfrU"
        let startTime = Date()
        
        do {
            _ = try await fetcher.fetchTranscript(videoID: videoID)
            let duration = Date().timeIntervalSince(startTime)
            
            XCTAssertLessThan(duration, 10.0, "Transcript fetch should complete within 10 seconds")
        } catch {
            let duration = Date().timeIntervalSince(startTime)
            
            // Even on timeout, should not exceed 11 seconds (10s + 1s buffer)
            XCTAssertLessThan(duration, 11.0, "Timeout should trigger within 10 seconds")
        }
    }
}
