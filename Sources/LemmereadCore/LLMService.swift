import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

public protocol LLMService {
    func generate(prompt: String, systemPrompt: String) async throws -> String
}

public class LocalLLMService: LLMService {
    public init() {}

    public func generate(prompt: String, systemPrompt: String) async throws -> String {
        #if canImport(FoundationModels)
        if #available(macOS 26.0, *) {
            do {
                let response = try await performLLMGeneration(prompt: prompt, systemPrompt: systemPrompt)
                return response
            } catch let error as LanguageModelSession.GenerationError {
                throw LLMError.generationFailed(mapGenerationError(error))
            } catch is CancellationError {
                throw LLMError.generationFailed("Generation cancelled")
            } catch {
                throw LLMError.generationFailed(error.localizedDescription)
            }
        } else {
            throw LLMError.frameworkNotAvailable
        }
        #else
        throw LLMError.frameworkNotAvailable
        #endif
    }

    #if canImport(FoundationModels)
    @available(macOS 26.0, *)
    private func performLLMGeneration(prompt: String, systemPrompt: String) async throws -> String {
        // Create a language model session with system instructions
        let session = LanguageModelSession(instructions: systemPrompt)

        // Create the user prompt from the string
        let userPrompt = Prompt(prompt)

        // Generate response with default generation options
        let response = try await session.respond(to: userPrompt)

        return response.content
    }

    @available(macOS 26.0, *)
    private func mapGenerationError(_ error: LanguageModelSession.GenerationError) -> String {
        // Map FoundationModels errors to user-friendly messages
        // Note: The exact error cases may vary based on the actual FoundationModels API
        return "LLM generation failed: \(error.localizedDescription)"
    }
    #endif
}

public enum LLMError: LocalizedError {
    case frameworkNotAvailable
    case modelLoadingFailed
    case generationFailed(String)

    public var errorDescription: String? {
        switch self {
        case .frameworkNotAvailable:
            return "FoundationModels framework is not available on this system."
        case .modelLoadingFailed:
            return "Failed to load the LLM model."
        case .generationFailed(let message):
            return "LLM generation failed: \(message)"
        }
    }
}

