import Foundation

/// Implementation of CLIService using Process API
struct CLIServiceImpl: CLIService {
    private let downloadTimeout: TimeInterval
    private let summarizeTimeout: TimeInterval
    private let downloadCliPath: String
    private let summarizeCliPath: String

    init(
        downloadTimeout: TimeInterval = 30.0,
        summarizeTimeout: TimeInterval = 60.0,
        downloadCliPath: String? = nil,
        summarizeCliPath: String? = nil
    ) {
        self.downloadTimeout = downloadTimeout
        self.summarizeTimeout = summarizeTimeout

        // Try to find CLI tools in build directory or use provided paths
        if let downloadCliPath = downloadCliPath {
            self.downloadCliPath = downloadCliPath
        } else {
            // Try common locations
            let buildPath = "/Users/chainbreaker/Developer/lemmeread/.build/arm64-apple-macosx/debug/lemmeread-download-cli"
            self.downloadCliPath = FileManager.default.fileExists(atPath: buildPath) ? buildPath : "lemmeread-download-cli"
        }

        if let summarizeCliPath = summarizeCliPath {
            self.summarizeCliPath = summarizeCliPath
        } else {
            // Try common locations
            let buildPath = "/Users/chainbreaker/Developer/lemmeread/.build/arm64-apple-macosx/debug/lemmeread-summary-cli"
            self.summarizeCliPath = FileManager.default.fileExists(atPath: buildPath) ? buildPath : "lemmeread-summary-cli"
        }
    }

    /// Download transcript for a YouTube video
    func downloadTranscript(videoID: String) async throws -> String {
        let process = Process()
        let outputPipe = Pipe()
        let errorPipe = Pipe()

        process.executableURL = URL(fileURLWithPath: downloadCliPath)
        process.arguments = [videoID]
        process.standardOutput = outputPipe
        process.standardError = errorPipe

        do {
            try process.run()

            // Wait for completion with timeout
            let timeoutTask = Task {
                try await Task.sleep(nanoseconds: UInt64(downloadTimeout * 1_000_000_000))
                if process.isRunning {
                    process.terminate()
                    throw CLIError.timeout
                }
            }

            process.waitUntilExit()
            timeoutTask.cancel()

            guard process.terminationStatus == 0 else {
                let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
                let errorString = String(data: errorData, encoding: .utf8) ?? "Unknown error"
                throw CLIError.executionFailed(process.terminationStatus, errorString)
            }

            let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
            guard let transcriptContent = String(data: outputData, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines) else {
                throw CLIError.outputNotAvailable
            }

            // Write transcript to temporary file for summarization
            let tempDir = FileManager.default.temporaryDirectory
            let tempFileName = "transcript_\(videoID)_\(UUID().uuidString).txt"
            let tempFileURL = tempDir.appendingPathComponent(tempFileName)

            try transcriptContent.write(to: tempFileURL, atomically: true, encoding: .utf8)

            // Return the path to the temporary file
            return tempFileURL.path

        } catch let error as CLIError {
            throw error
        } catch {
            throw CLIError.commandNotFound("lemmeread-download-cli")
        }
    }

    /// Summarize a text file
    func summarizeTranscript(filePath: String) async throws -> String {
        let process = Process()
        let outputPipe = Pipe()
        let errorPipe = Pipe()

        process.executableURL = URL(fileURLWithPath: summarizeCliPath)
        process.arguments = ["--file", filePath]
        process.standardOutput = outputPipe
        process.standardError = errorPipe

        do {
            try process.run()

            // Wait for completion with timeout
            let timeoutTask = Task {
                try await Task.sleep(nanoseconds: UInt64(summarizeTimeout * 1_000_000_000))
                if process.isRunning {
                    process.terminate()
                    throw CLIError.timeout
                }
            }

            process.waitUntilExit()
            timeoutTask.cancel()

            guard process.terminationStatus == 0 else {
                let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
                let errorString = String(data: errorData, encoding: .utf8) ?? "Unknown error"
                throw CLIError.executionFailed(process.terminationStatus, errorString)
            }

            let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
            guard let output = String(data: outputData, encoding: .utf8)?
                .trimmingCharacters(in: .whitespacesAndNewlines) else {
                throw CLIError.outputNotAvailable
            }

            return output

        } catch let error as CLIError {
            throw error
        } catch {
            throw CLIError.commandNotFound("lemmeread-summary-cli")
        }
    }
}
