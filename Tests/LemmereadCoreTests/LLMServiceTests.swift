import Testing
import Foundation
@testable import LemmereadCore

@Suite("LLMService Tests")
struct LLMServiceTests {

    // Mock LLM Service for testing
    class MockLLMService: LLMService {
        var generateCalled = false
        var mockResponse = "Mock LLM response"
        var lastPrompt: String = ""
        var lastSystemPrompt: String = ""

        func generate(prompt: String, systemPrompt: String) async throws -> String {
            generateCalled = true
            lastPrompt = prompt
            lastSystemPrompt = systemPrompt
            return mockResponse
        }
    }

    // MARK: - Mock LLMService Tests (T032)

    @Test("MockLLMService returns mock response")
    func testMockServiceReturnsResponse() async throws {
        let mockService = MockLLMService()
        mockService.mockResponse = "Test response"

        let response = try await mockService.generate(
            prompt: "Test prompt",
            systemPrompt: "Test system prompt"
        )

        #expect(response == "Test response")
        #expect(mockService.generateCalled)
    }

    @Test("MockLLMService captures prompt arguments")
    func testMockServiceCapturesArguments() async throws {
        let mockService = MockLLMService()

        let testPrompt = "Summarize this text"
        let testSystemPrompt = "You are a summarizer"

        _ = try await mockService.generate(
            prompt: testPrompt,
            systemPrompt: testSystemPrompt
        )

        #expect(mockService.lastPrompt == testPrompt)
        #expect(mockService.lastSystemPrompt == testSystemPrompt)
    }

    @Test("MockLLMService can simulate different responses")
    func testMockServiceCustomResponses() async throws {
        let mockService = MockLLMService()

        mockService.mockResponse = "First response"
        let response1 = try await mockService.generate(prompt: "Test", systemPrompt: "Test")
        #expect(response1 == "First response")

        mockService.mockResponse = "Second response"
        let response2 = try await mockService.generate(prompt: "Test", systemPrompt: "Test")
        #expect(response2 == "Second response")
    }

    // MARK: - LLMService Protocol Tests (T033)

    @Test("LLMService protocol requires generate method")
    func testProtocolRequiresGenerateMethod() {
        // Verify that MockLLMService conforms to LLMService protocol
        let service: LLMService = MockLLMService()

        // If this compiles, the protocol contract is met - verify the service exists
        #expect(service as? MockLLMService != nil)
    }

    @Test("LocalLLMService conforms to LLMService protocol")
    func testLocalServiceConformsToProtocol() {
        let service: LLMService = LocalLLMService()

        // If this compiles, the protocol conformance is verified - verify the service exists
        #expect(service as? LocalLLMService != nil)
    }

    @Test("LLMService protocol supports async throws")
    func testProtocolSupportsAsyncThrows() async {
        let mockService = MockLLMService()

        // Verify async/await and error handling work
        do {
            let result = try await mockService.generate(
                prompt: "Test",
                systemPrompt: "Test"
            )
            // Verify we got a response
            #expect(!result.isEmpty)
        } catch {
            // Should not throw in this test
            Issue.record("Unexpected error thrown: \(error)")
        }
    }

    // MARK: - LLMError Tests

    @Test("LLMError types are defined")
    func testLLMErrorTypes() {
        let frameworkError = LLMError.frameworkNotAvailable
        let modelError = LLMError.modelLoadingFailed
        let generationError = LLMError.generationFailed("Test error")

        #expect(frameworkError.errorDescription != nil)
        #expect(modelError.errorDescription != nil)
        #expect(generationError.errorDescription != nil)
    }

    @Test("LLMError has descriptive error messages")
    func testLLMErrorMessages() {
        let frameworkError = LLMError.frameworkNotAvailable
        #expect(frameworkError.errorDescription?.contains("FoundationModels") == true)

        let generationError = LLMError.generationFailed("Custom error")
        #expect(generationError.errorDescription?.contains("Custom error") == true)
    }

    // MARK: - LocalLLMService Tests

    @Test("LocalLLMService placeholder behavior")
    func testLocalServicePlaceholderBehavior() async throws {
        let localService = LocalLLMService()

        // On macOS 26.0+, this should work with FoundationModels
        // On older systems, it should throw frameworkNotAvailable
        do {
            let response = try await localService.generate(
                prompt: "Test",
                systemPrompt: "Test"
            )
            // If we get here, FoundationModels is available
            #expect(!response.isEmpty)
        } catch LLMError.frameworkNotAvailable {
            // This is expected on systems without FoundationModels support
        }
    }
}
