import Foundation

/// Errors that can occur during CLI invocation
enum CLIError: Error, CustomStringConvertible {
    case commandNotFound(String)
    case timeout
    case executionFailed(Int32, String)
    case outputNotAvailable

    var description: String {
        switch self {
        case .commandNotFound(let command):
            return "Command not found: \(command)"
        case .timeout:
            return "Command execution timed out"
        case .executionFailed(let code, let error):
            return "Command failed with exit code \(code): \(error)"
        case .outputNotAvailable:
            return "Command output not available"
        }
    }
}

/// Protocol for CLI subprocess invocation (mockable for testing)
protocol CLIService: Sendable {
    /// Download transcript for a YouTube video
    /// - Parameter videoID: The YouTube video ID
    /// - Returns: Path to the downloaded transcript file
    func downloadTranscript(videoID: String) async throws -> String

    /// Summarize a text file
    /// - Parameter filePath: Path to the text file to summarize
    /// - Returns: The summary text
    func summarizeTranscript(filePath: String) async throws -> String
}
