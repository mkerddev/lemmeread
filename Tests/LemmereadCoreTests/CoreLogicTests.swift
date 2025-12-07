import Testing
import Foundation
@testable import LemmereadCore

@Suite("CoreLogic Tests")
struct CoreLogicTests {
    
    // Mock LLM Service for testing
    class MockLLMService: LLMService {
        var mockResponse = "Mock summary"
        var shouldThrowError = false
        
        func generate(prompt: String, systemPrompt: String) async throws -> String {
            if shouldThrowError {
                throw LLMError.generationFailed("Mock error")
            }
            return mockResponse
        }
    }
    
    // MARK: - Happy Path Tests (T026, T027)
    
    @Test("Summarize valid .txt file successfully")
    func testSummarizeTxtFile() async throws {
        // Create temporary .txt file
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test-\(UUID().uuidString).txt")
        let testContent = "This is a test document with important information about the subject."
        try testContent.write(to: testFile, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: testFile)
        }
        
        let mockService = MockLLMService()
        mockService.mockResponse = "Brief summary of the document"
        let coreLogic = CoreLogic(llmService: mockService)
        
        let summary = try await coreLogic.summarizeFile(at: testFile.path)
        
        #expect(summary == "Brief summary of the document")
    }
    
    @Test("Summarize valid .md file successfully")
    func testSummarizeMarkdownFile() async throws {
        // Create temporary .md file
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test-\(UUID().uuidString).md")
        let testContent = """
        # Test Document
        
        This is a markdown document with **bold** and *italic* text.
        
        ## Section 1
        Content here.
        """
        try testContent.write(to: testFile, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: testFile)
        }
        
        let mockService = MockLLMService()
        mockService.mockResponse = "Summary of markdown content"
        let coreLogic = CoreLogic(llmService: mockService)
        
        let summary = try await coreLogic.summarizeFile(at: testFile.path)
        
        #expect(summary == "Summary of markdown content")
    }
    
    @Test("Summarize .markdown file successfully")
    func testSummarizeMarkdownExtensionFile() async throws {
        // Create temporary .markdown file
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test-\(UUID().uuidString).markdown")
        let testContent = "Content in .markdown file"
        try testContent.write(to: testFile, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: testFile)
        }
        
        let mockService = MockLLMService()
        let coreLogic = CoreLogic(llmService: mockService)
        
        let summary = try await coreLogic.summarizeFile(at: testFile.path)
        
        #expect(!summary.isEmpty)
    }
    
    // MARK: - Error Propagation Tests (T028, T029, T030)
    
    @Test("Propagate invalid file type error")
    func testPropagateInvalidFileTypeError() async throws {
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test-\(UUID().uuidString).pdf")
        try "PDF content".write(to: testFile, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: testFile)
        }
        
        let mockService = MockLLMService()
        let coreLogic = CoreLogic(llmService: mockService)
        
        await #expect(throws: FileHandlerError.self) {
            try await coreLogic.summarizeFile(at: testFile.path)
        }
    }
    
    @Test("Propagate file not found error")
    func testPropagateFileNotFoundError() async throws {
        let nonExistentPath = "/tmp/nonexistent-\(UUID().uuidString).txt"
        
        let mockService = MockLLMService()
        let coreLogic = CoreLogic(llmService: mockService)
        
        await #expect(throws: FileHandlerError.fileNotFound(nonExistentPath)) {
            try await coreLogic.summarizeFile(at: nonExistentPath)
        }
    }
    
    @Test("Propagate file too large error")
    func testPropagateFileTooLargeError() async throws {
        // Create a file over 1MB
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("large-\(UUID().uuidString).txt")
        let testContent = String(repeating: "a", count: 1_048_577) // 1MB + 1 byte
        try testContent.write(to: testFile, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: testFile)
        }
        
        let mockService = MockLLMService()
        let coreLogic = CoreLogic(llmService: mockService)
        
        await #expect(throws: FileHandlerError.fileTooLarge) {
            try await coreLogic.summarizeFile(at: testFile.path)
        }
    }
    
    // MARK: - Empty File Test (T031)
    
    @Test("Handle empty file with special signal")
    func testEmptyFileHandling() async throws {
        // Create an empty file
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("empty-\(UUID().uuidString).txt")
        try "".write(to: testFile, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: testFile)
        }
        
        let mockService = MockLLMService()
        let coreLogic = CoreLogic(llmService: mockService)
        
        await #expect(throws: FileHandlerError.emptyFile) {
            try await coreLogic.summarizeFile(at: testFile.path)
        }
    }
    
    @Test("Handle whitespace-only file")
    func testWhitespaceOnlyFileHandling() async throws {
        // Create a file with only whitespace
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("whitespace-\(UUID().uuidString).txt")
        try "   \n\t  \n   ".write(to: testFile, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: testFile)
        }
        
        let mockService = MockLLMService()
        let coreLogic = CoreLogic(llmService: mockService)
        
        await #expect(throws: FileHandlerError.emptyFile) {
            try await coreLogic.summarizeFile(at: testFile.path)
        }
    }
    
    // MARK: - Custom Prompt Tests
    
    @Test("Pass custom prompt to summarizer")
    func testCustomPromptPassing() async throws {
        let tempDir = FileManager.default.temporaryDirectory
        let testFile = tempDir.appendingPathComponent("test-\(UUID().uuidString).txt")
        try "Test content".write(to: testFile, atomically: true, encoding: .utf8)
        
        defer {
            try? FileManager.default.removeItem(at: testFile)
        }
        
        let mockService = MockLLMService()
        mockService.mockResponse = "Custom summary"
        let coreLogic = CoreLogic(llmService: mockService)
        
        let summary = try await coreLogic.summarizeFile(
            at: testFile.path,
            customPrompt: "Custom prompt"
        )
        
        #expect(summary == "Custom summary")
    }
}
