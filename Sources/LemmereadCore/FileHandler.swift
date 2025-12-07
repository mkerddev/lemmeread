import Foundation

public class FileHandler {
    public enum FileType {
        case text
        case markdown

        init?(from path: String) {
            let lowercased = path.lowercased()
            if lowercased.hasSuffix(".txt") {
                self = .text
            } else if lowercased.hasSuffix(".md") || lowercased.hasSuffix(".markdown") {
                self = .markdown
            } else {
                return nil
            }
        }
    }

    public init() {}

    public static func readFile(at path: String) throws -> String {
        let url = URL(fileURLWithPath: path)
        guard FileManager.default.fileExists(atPath: path) else {
            throw FileHandlerError.fileNotFound(path)
        }

        // Validate file size (max 1MB = 1,048,576 bytes)
        let attributes = try FileManager.default.attributesOfItem(atPath: path)
        if let fileSize = attributes[.size] as? Int64 {
            let maxSize: Int64 = 1_048_576 // 1MB
            if fileSize > maxSize {
                throw FileHandlerError.fileTooLarge
            }
            if fileSize == 0 {
                throw FileHandlerError.emptyFile
            }
        }

        let content = try String(contentsOf: url, encoding: .utf8)

        // Double-check for empty content after reading
        if content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw FileHandlerError.emptyFile
        }

        return content
    }

    public static func getFileType(for path: String) throws -> FileType {
        guard let fileType = FileType(from: path) else {
            throw FileHandlerError.unsupportedFileType(path)
        }
        return fileType
    }

    public func writeFile(at path: String, content: String) throws {
        let url = URL(fileURLWithPath: path)
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            throw FileHandlerError.writeFailed(error.localizedDescription)
        }
    }
}

public enum FileHandlerError: LocalizedError, Equatable {
    case fileNotFound(String)
    case unsupportedFileType(String)
    case readFailed(String)
    case writeFailed(String)
    case fileTooLarge
    case emptyFile

    public var errorDescription: String? {
        switch self {
        case .fileNotFound(let path):
            return "File not found: \(path)"
        case .unsupportedFileType(let path):
            return "Unsupported file type: \(path). Supported types: .txt, .md, .markdown"
        case .readFailed(let message):
            return "Failed to read file: \(message)"
        case .writeFailed(let message):
            return "Failed to write file: \(message)"
        case .fileTooLarge:
            return "File exceeds 1MB limit"
        case .emptyFile:
            return "No content to summarize"
        }
    }
}
