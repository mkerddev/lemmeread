// lemmeread-download-cli - CLI for downloading YouTube video transcripts
// Entry point for the CLI application

import LemmereadCore
import Foundation

@main
struct LemmereadDownloadCLI {
    static func main() async {
        do {
            let arguments = CommandLine.arguments
            let args = Array(arguments.dropFirst())

            // Parse arguments
            var videoID: String?
            var outputPath: String?
            var venvPath: String?

            var i = 0
            while i < args.count {
                let arg = args[i]

                if arg == "--output" || arg == "-o" {
                    if i + 1 < args.count {
                        outputPath = args[i + 1]
                        i += 2
                    } else {
                        throw CLIError.missingArgument("--output requires a value")
                    }
                } else if arg == "--venv" {
                    if i + 1 < args.count {
                        venvPath = args[i + 1]
                        i += 2
                    } else {
                        throw CLIError.missingArgument("--venv requires a value")
                    }
                } else if arg == "--help" || arg == "-h" {
                    printHelp()
                    return
                } else if videoID == nil {
                    // First positional argument is the video ID
                    // Handle hyphen-escaped IDs (e.g., "\-abc123")
                    if arg.hasPrefix("\\-") {
                        videoID = String(arg.dropFirst())
                    } else {
                        videoID = arg
                    }
                    i += 1
                } else {
                    throw CLIError.unknownArgument(arg)
                }
            }

            // Validate required arguments
            guard let id = videoID, !id.isEmpty else {
                throw CLIError.missingRequired("video-id")
            }

            // Check or set virtual environment before proceeding
            if let venv = venvPath {
                // User provided a venv path - set it
                try YouTubeTranscriptFetcher.setVirtualEnv(path: venv)
            } else {
                // No venv provided - check if one is already active
                try YouTubeTranscriptFetcher.checkVirtualEnv()
            }

            // Run transcript fetch
            let fetcher = YouTubeTranscriptFetcher()
            let transcript = try await fetcher.fetchTranscript(videoID: id)

            // Output handling
            if let path = outputPath {
                let fileHandler = FileHandler()
                try fileHandler.writeFile(at: path, content: transcript)
                // Don't print anything for file output (silent success)
            } else {
                // Default to stdout
                print(transcript)
            }

        } catch {
            if let cliError = error as? CLIError {
                printErrorToStderr("Error: \(cliError.localizedDescription)")
            } else {
                printErrorToStderr("Error: \(error.localizedDescription)")
            }
            exit(1)
        }
    }

    private static func printHelp() {
        let helpText = """
        lemmeread-download-cli - Download YouTube video transcripts

        USAGE:
            lemmeread-download-cli <video-id> [OPTIONS]

        OPTIONS:
            <video-id>                    YouTube video ID (required)
                                         11-character alphanumeric ID
                                         For IDs starting with hyphen, escape with backslash: \\-abc123
            --output, -o <path>          Save transcript to file instead of stdout (optional)
            --venv <path>                Path to Python virtual environment (optional)
                                         If not provided, uses $VIRTUAL_ENV or errors
            --help, -h                   Show this help message

        EXAMPLES:
            lemmeread-download-cli X1L1Hd3xfrU
            lemmeread-download-cli tib8tHqVKMc --output transcript.txt
            lemmeread-download-cli "\\-ib8tHqVKMc" --venv ~/python_envs

        PREREQUISITES:
            - Python 3 with virtual environment
            - youtube-transcript-api package installed: pip install youtube-transcript-api
            - Either activate venv (source ~/python_envs/bin/activate) or use --venv flag
        """
        print(helpText)
    }
}

enum CLIError: LocalizedError {
    case missingRequired(String)
    case missingArgument(String)
    case unknownArgument(String)

    var errorDescription: String? {
        switch self {
        case .missingRequired(let arg):
            return "Missing required argument: \(arg)"
        case .missingArgument(let msg):
            return msg
        case .unknownArgument(let arg):
            return "Unknown argument: \(arg)"
        }
    }
}

func printErrorToStderr(_ message: String) {
    FileHandle.standardError.write(Data((message + "\n").utf8))
}
