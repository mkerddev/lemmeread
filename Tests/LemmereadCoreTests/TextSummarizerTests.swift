import Testing
import Foundation
@testable import LemmereadCore

@Suite("TextSummarizer Tests")
struct TextSummarizerTests {
    
    // Mock LLM Service for testing
    class MockLLMService: LLMService {
        var generateCalled = false
        var mockResponse = "Mock summary response"
        var lastPrompt: String = ""
        var lastSystemPrompt: String = ""
        
        func generate(prompt: String, systemPrompt: String) async throws -> String {
            generateCalled = true
            lastPrompt = prompt
            lastSystemPrompt = systemPrompt
            return mockResponse
        }
    }
    
    // MARK: - Default Prompt Tests (T022, T023)
    
    @Test("Use default prompt when no custom prompt provided")
    func testDefaultPromptUsage() async throws {
        let mockService = MockLLMService()
        let summarizer = TextSummarizer(llmService: mockService)
        
        let testText = "This is a test document with important information."
        _ = try await summarizer.summarize(text: testText)
        
        #expect(mockService.generateCalled)
        #expect(mockService.lastSystemPrompt == TextSummarizer.defaultSystemPrompt)
    }
    
    @Test("Default prompt contains 25-30% compression guidance")
    func testDefaultPromptHasCompressionTarget() {
        let defaultPrompt = TextSummarizer.defaultSystemPrompt
        
        #expect(defaultPrompt.contains("25-30%"))
        #expect(defaultPrompt.lowercased().contains("compress") || 
                defaultPrompt.lowercased().contains("compression"))
    }
    
    @Test("Default prompt includes bullet point guidance")
    func testDefaultPromptHasBulletPointGuidance() {
        let defaultPrompt = TextSummarizer.defaultSystemPrompt
        
        #expect(defaultPrompt.lowercased().contains("bullet"))
    }
    
    @Test("Default prompt preserves only facts")
    func testDefaultPromptFactsOnly() {
        let defaultPrompt = TextSummarizer.defaultSystemPrompt
        
        #expect(defaultPrompt.lowercased().contains("fact") || 
                defaultPrompt.lowercased().contains("detail"))
    }
    
    @Test("Summarization includes input text in prompt")
    func testSummarizationIncludesInputText() async throws {
        let mockService = MockLLMService()
        let summarizer = TextSummarizer(llmService: mockService)
        
        let testText = "Unique test content 12345"
        _ = try await summarizer.summarize(text: testText)
        
        #expect(mockService.lastPrompt.contains(testText))
    }
    
    // MARK: - Custom Prompt Tests (T024, T025)
    
    @Test("Use custom prompt when provided")
    func testCustomPromptUsage() async throws {
        let mockService = MockLLMService()
        let summarizer = TextSummarizer(llmService: mockService)
        
        let customPrompt = "Custom summarization instructions: be very brief"
        let testText = "Test content"
        _ = try await summarizer.summarize(text: testText, customPrompt: customPrompt)
        
        #expect(mockService.generateCalled)
        #expect(mockService.lastSystemPrompt == customPrompt)
        #expect(mockService.lastSystemPrompt != TextSummarizer.defaultSystemPrompt)
    }
    
    @Test("Custom prompt sent to LLM unmodified")
    func testCustomPromptUnmodified() async throws {
        let mockService = MockLLMService()
        let summarizer = TextSummarizer(llmService: mockService)
        
        let customPrompt = "Exactly this prompt with special chars: !@#$%"
        let testText = "Test content"
        _ = try await summarizer.summarize(text: testText, customPrompt: customPrompt)
        
        #expect(mockService.lastSystemPrompt == customPrompt)
    }
    
    @Test("Custom prompt overrides default completely")
    func testCustomPromptOverridesDefault() async throws {
        let mockService = MockLLMService()
        let summarizer = TextSummarizer(llmService: mockService)
        
        let customPrompt = "Short summary only"
        let testText = "Test content"
        _ = try await summarizer.summarize(text: testText, customPrompt: customPrompt)
        
        #expect(mockService.lastSystemPrompt == customPrompt)
        #expect(!mockService.lastSystemPrompt.contains("25-30%"))
    }
    
    // MARK: - LLM Integration Tests
    
    @Test("Summarizer returns LLM response")
    func testSummarizerReturnsLLMResponse() async throws {
        let mockService = MockLLMService()
        mockService.mockResponse = "This is the mocked summary"
        let summarizer = TextSummarizer(llmService: mockService)
        
        let testText = "Original long text"
        let result = try await summarizer.summarize(text: testText)
        
        #expect(result == "This is the mocked summary")
    }
}
