// YouTubeTranscriptFetcher.swift
// Service module for fetching YouTube video transcripts using youtube-transcript-api Python package

import Foundation

// Helper function for formatting error messages
private func formatError(type: String, reason: String, context: String?, suggestion: String) -> String {
    var lines = [
        "Error: \(type)",
        "Reason: \(reason)"
    ]
    if let ctx = context {
        lines.append(ctx)
    }
    lines.append("Suggestion: \(suggestion)")
    return lines.joined(separator: "\n")
}

/// Service for fetching YouTube video transcripts via youtube-transcript-api Python package
public class YouTubeTranscriptFetcher {

    // MARK: - Error Types

    public enum FetcherError: LocalizedError {
        case venvNotActive
        case venvPathNotFound(String)
        case venvPathInvalid(String)
        case packageNotFound
        case invalidVideoID(String)
        case networkTimeout(String)
        case noTranscriptAvailable(String)
        case subprocessFailed(String, Int32)
        case apiError(String, String)

        public var errorDescription: String? {
            switch self {
            case .venvNotActive:
                return formatError(
                    type: "Python virtual environment not active",
                    reason: "VIRTUAL_ENV environment variable not set",
                    context: nil,
                    suggestion: "Activate your virtual environment: source ~/python_envs/bin/activate OR use --venv <path>"
                )
            case .venvPathNotFound(let path):
                return formatError(
                    type: "Virtual environment path not found",
                    reason: "The specified path does not exist",
                    context: "Path: \(path)",
                    suggestion: "Verify the path exists and try again: --venv ~/python_envs"
                )
            case .venvPathInvalid(let path):
                return formatError(
                    type: "Invalid virtual environment",
                    reason: "Path does not appear to be a valid Python virtual environment",
                    context: "Path: \(path)",
                    suggestion: "Ensure the path contains bin/python3 or bin/activate"
                )
            case .packageNotFound:
                return formatError(
                    type: "Package not installed",
                    reason: "youtube-transcript-api package is not available",
                    context: nil,
                    suggestion: "Install the package: pip install youtube-transcript-api"
                )
            case .invalidVideoID(let id):
                return formatError(
                    type: "Invalid video ID",
                    reason: "Video ID must be 10-12 alphanumeric characters, hyphens, or underscores",
                    context: "Video ID: \(id)",
                    suggestion: "Provide a valid YouTube video ID (e.g., X1L1Hd3xfrU or tib8tHqVKMc)"
                )
            case .networkTimeout(let id):
                return formatError(
                    type: "Request timeout",
                    reason: "API request exceeded 10 seconds",
                    context: "Video ID: \(id)",
                    suggestion: "Check your internet connection and try again"
                )
            case .noTranscriptAvailable(let id):
                return formatError(
                    type: "No transcript available",
                    reason: "Video has captions disabled or not auto-generated",
                    context: "Video ID: \(id)",
                    suggestion: "Enable captions on YouTube or use manual transcription services"
                )
            case .subprocessFailed(let id, let code):
                return formatError(
                    type: "Subprocess failed",
                    reason: "Python process exited with code \(code)",
                    context: "Video ID: \(id)",
                    suggestion: "Verify youtube-transcript-api is installed and working"
                )
            case .apiError(let id, let message):
                return formatError(
                    type: "API error",
                    reason: message,
                    context: "Video ID: \(id)",
                    suggestion: "Verify the video ID is correct and publicly accessible"
                )
            }
        }
    }

    // MARK: - Initialization

    public init() {}

    // MARK: - Environment Detection

    /// Check if a Python virtual environment is active by verifying $VIRTUAL_ENV
    public static func checkVirtualEnv() throws {
        guard ProcessInfo.processInfo.environment["VIRTUAL_ENV"] != nil else {
            throw FetcherError.venvNotActive
        }
    }

    /// Set the Python virtual environment path for the current process
    /// - Parameter path: Path to the virtual environment directory
    public static func setVirtualEnv(path: String) throws {
        let expandedPath = NSString(string: path).expandingTildeInPath
        let venvURL = URL(fileURLWithPath: expandedPath)

        // Verify the venv directory exists
        guard FileManager.default.fileExists(atPath: venvURL.path) else {
            throw FetcherError.venvPathNotFound(path)
        }

        // Verify it looks like a valid venv (has bin/activate or bin/python3)
        let binURL = venvURL.appendingPathComponent("bin")
        let python3URL = binURL.appendingPathComponent("python3")
        let activateURL = binURL.appendingPathComponent("activate")

        guard FileManager.default.fileExists(atPath: python3URL.path) ||
              FileManager.default.fileExists(atPath: activateURL.path) else {
            throw FetcherError.venvPathInvalid(path)
        }

        // Set VIRTUAL_ENV environment variable for this process
        setenv("VIRTUAL_ENV", venvURL.path, 1)

        // Also prepend the bin directory to PATH so python3 resolves correctly
        if let currentPath = ProcessInfo.processInfo.environment["PATH"] {
            let newPath = "\(binURL.path):\(currentPath)"
            setenv("PATH", newPath, 1)
        }
    }

    /// Check if youtube-transcript-api package is available
    public func checkPackageAvailability() async throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["python3", "-m", "pip", "list"]

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()

        do {
            try process.run()
            process.waitUntilExit()

            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: data, encoding: .utf8) ?? ""

            if !output.contains("youtube-transcript-api") {
                throw FetcherError.packageNotFound
            }
        } catch {
            if error is FetcherError {
                throw error
            }
            throw FetcherError.packageNotFound
        }
    }

    // MARK: - Transcript Fetching

    /// Fetch transcript for a YouTube video ID
    /// - Parameter videoID: The YouTube video ID (typically 11 characters)
    /// - Returns: The transcript text
    /// - Throws: FetcherError on validation or API failures
    public func fetchTranscript(videoID: String) async throws -> String {
        // Validate video ID format (alphanumeric, hyphens, underscores, typically 10-12 chars)
        let videoIDPattern = "^[a-zA-Z0-9_-]+$"
        guard !videoID.isEmpty,
              videoID.count >= 10,
              videoID.count <= 12,
              videoID.range(of: videoIDPattern, options: .regularExpression) != nil else {
            throw FetcherError.invalidVideoID(videoID)
        }

        // Check package availability first
        try await checkPackageAvailability()

        // Invoke youtube-transcript-api via subprocess
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["python3", "-m", "youtube_transcript_api", videoID, "--format", "text"]
        process.qualityOfService = .userInitiated

        let outputPipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = errorPipe

        // Start process with timeout monitoring
        let startTime = Date()

        do {
            try process.run()

            // Monitor for timeout (10 seconds)
            let timeout: TimeInterval = 10.0
            var hasTimedOut = false

            while process.isRunning {
                if Date().timeIntervalSince(startTime) > timeout {
                    hasTimedOut = true
                    process.terminate()
                    break
                }
                try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
            }

            if hasTimedOut {
                throw FetcherError.networkTimeout(videoID)
            }

            // Check exit status
            let exitCode = process.terminationStatus
            if exitCode != 0 {
                // Read error output for more context
                let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
                let errorOutput = String(data: errorData, encoding: .utf8) ?? ""

                // Check for specific error patterns
                if errorOutput.contains("NoTranscriptFound") || errorOutput.contains("TranscriptsDisabled") {
                    throw FetcherError.noTranscriptAvailable(videoID)
                } else if errorOutput.contains("VideoUnavailable") {
                    throw FetcherError.apiError(videoID, "Video is unavailable or private")
                } else {
                    throw FetcherError.subprocessFailed(videoID, exitCode)
                }
            }

            // Read and return transcript
            let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
            let transcript = String(data: outputData, encoding: .utf8) ?? ""

            guard !transcript.isEmpty else {
                throw FetcherError.noTranscriptAvailable(videoID)
            }

            return transcript.trimmingCharacters(in: .whitespacesAndNewlines)

        } catch {
            if error is FetcherError {
                throw error
            }
            throw FetcherError.subprocessFailed(videoID, -1)
        }
    }
}
