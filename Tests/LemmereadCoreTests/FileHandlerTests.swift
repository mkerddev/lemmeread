import Testing
import Foundation
@testable import LemmereadCore

@Suite("FileHandler Tests")
struct FileHandlerTests {

    // MARK: - File Type Validation Tests (T018)

    @Test("Accept .txt file type")
    func testAcceptTxtFileType() throws {
        let fileType = try FileHandler.getFileType(for: "document.txt")
        #expect(fileType == .text)
    }

    @Test("Accept .md file type")
    func testAcceptMdFileType() throws {
        let fileType = try FileHandler.getFileType(for: "document.md")
        #expect(fileType == .markdown)
    }

    @Test("Accept .markdown file type")
    func testAcceptMarkdownFileType() throws {
        let fileType = try FileHandler.getFileType(for: "document.markdown")
        #expect(fileType == .markdown)
    }

    @Test("Reject .pdf file type")
    func testRejectPdfFileType() throws {
        #expect(throws: FileHandlerError.self) {
            try FileHandler.getFileType(for: "document.pdf")
        }
    }

    @Test("Reject .docx file type")
    func testRejectDocxFileType() throws {
        #expect(throws: FileHandlerError.self) {
            try FileHandler.getFileType(for: "document.docx")
        }
    }

    // MARK: - File Existence Tests (T019)

    @Test("Read existing file successfully")
    func testReadExistingFile() throws {
        // Create a temporary file
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test-\(UUID().uuidString).txt")
        let testContent = "This is test content for reading."
        try testContent.write(to: testFile, atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(at: testFile)
        }

        let content = try FileHandler.readFile(at: testFile.path)
        #expect(content == testContent)
    }

    @Test("Throw error for non-existent file")
    func testNonExistentFile() throws {
        let nonExistentPath = "/tmp/nonexistent-\(UUID().uuidString).txt"

        #expect(throws: FileHandlerError.fileNotFound(nonExistentPath)) {
            try FileHandler.readFile(at: nonExistentPath)
        }
    }

    // MARK: - File Size Validation Tests (T020)

    @Test("Accept file under 1MB")
    func testAcceptSmallFile() throws {
        // Create a file with content under 1MB
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("small-\(UUID().uuidString).txt")
        let testContent = String(repeating: "a", count: 1000) // 1KB
        try testContent.write(to: testFile, atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(at: testFile)
        }

        let content = try FileHandler.readFile(at: testFile.path)
        #expect(content == testContent)
    }

    @Test("Accept file exactly at 1MB")
    func testAcceptFileAtLimit() throws {
        // Create a file exactly 1MB
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("limit-\(UUID().uuidString).txt")
        let testContent = String(repeating: "a", count: 1_048_576) // Exactly 1MB
        try testContent.write(to: testFile, atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(at: testFile)
        }

        let content = try FileHandler.readFile(at: testFile.path)
        #expect(content.count == 1_048_576)
    }

    @Test("Reject file over 1MB")
    func testRejectLargeFile() throws {
        // Create a file over 1MB
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("large-\(UUID().uuidString).txt")
        let testContent = String(repeating: "a", count: 1_048_577) // 1MB + 1 byte
        try testContent.write(to: testFile, atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(at: testFile)
        }

        #expect(throws: FileHandlerError.fileTooLarge) {
            try FileHandler.readFile(at: testFile.path)
        }
    }

    // MARK: - Empty File Detection Tests (T021)

    @Test("Detect zero-byte file")
    func testDetectZeroByteFile() throws {
        // Create an empty file
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("empty-\(UUID().uuidString).txt")
        try "".write(to: testFile, atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(at: testFile)
        }

        #expect(throws: FileHandlerError.emptyFile) {
            try FileHandler.readFile(at: testFile.path)
        }
    }

    @Test("Detect file with only whitespace")
    func testDetectWhitespaceOnlyFile() throws {
        // Create a file with only whitespace
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("whitespace-\(UUID().uuidString).txt")
        try "   \n\t  \n   ".write(to: testFile, atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(at: testFile)
        }

        #expect(throws: FileHandlerError.emptyFile) {
            try FileHandler.readFile(at: testFile.path)
        }
    }
}
