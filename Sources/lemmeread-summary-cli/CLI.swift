// The Swift Programming Language
// https://docs.swift.org/swift-book

import LemmereadCore
import Foundation

@main
struct LemmereadCLI {
    static func main() async {
        do {
            let arguments = CommandLine.arguments

            // Skip the program name (first argument)
            let args = Array(arguments.dropFirst())

            // Parse arguments
            var filePath: String?
            var customPrompt: String?

            var i = 0
            while i < args.count {
                let arg = args[i]

                if arg == "--file" || arg == "-f" {
                    if i + 1 < args.count {
                        filePath = args[i + 1]
                        i += 2
                    } else {
                        throw CLIError.missingArgument("--file requires a value")
                    }
                } else if arg == "--prompt" || arg == "-p" {
                    if i + 1 < args.count {
                        customPrompt = args[i + 1]
                        i += 2
                    } else {
                        throw CLIError.missingArgument("--prompt requires a value")
                    }
                } else if arg == "--help" || arg == "-h" {
                    printHelp()
                    return
                } else {
                    throw CLIError.unknownArgument(arg)
                }
            }

            // Validate required arguments
            guard let file = filePath else {
                throw CLIError.missingRequired("--file")
            }

            // Run summarization
            let core = CoreLogic()
            let summary = try await core.summarizeFile(
                at: file,
                customPrompt: customPrompt
            )

            print(summary)
        } catch FileHandlerError.emptyFile {
            // Special case: empty file is not an error, just output message and exit normally
            print("No content to summarize")
            return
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
        lemmeread-cli - A Swift CLI tool to summarize text files using local LLMs

        USAGE:
            lemmeread-cli --file <path> [--prompt <custom-prompt>]

        OPTIONS:
            --file, -f <path>              Path to the text file to summarize (required)
                                          Supported formats: .txt, .md, .markdown
            --prompt, -p <prompt>         Custom system prompt for summarization (optional)
                                          If not provided, default prompt is used
            --help, -h                    Show this help message

        EXAMPLES:
            lemmeread-cli --file document.txt
            lemmeread-cli -f article.md --prompt "Summarize in 2 paragraphs"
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
