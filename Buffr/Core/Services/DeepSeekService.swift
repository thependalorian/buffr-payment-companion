//
//  DeepSeekService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-14.
//  DeepSeek AI integration for Buffr AI Companion
//

import Foundation
import Combine

// MARK: - DeepSeek API Models
struct DeepSeekMessage: Codable {
    let role: String
    let content: String
}

struct DeepSeekRequest: Codable {
    let model: String
    let messages: [DeepSeekMessage]
    let maxTokens: Int?
    let temperature: Double?
    let stream: Bool?
    
    enum CodingKeys: String, CodingKey {
        case model, messages, stream
        case maxTokens = "max_tokens"
        case temperature
    }
}

struct DeepSeekChoice: Codable {
    let index: Int
    let message: DeepSeekMessage
    let finishReason: String?
    
    enum CodingKeys: String, CodingKey {
        case index, message
        case finishReason = "finish_reason"
    }
}

struct DeepSeekUsage: Codable {
    let promptTokens: Int
    let completionTokens: Int
    let totalTokens: Int
    
    enum CodingKeys: String, CodingKey {
        case promptTokens = "prompt_tokens"
        case completionTokens = "completion_tokens"
        case totalTokens = "total_tokens"
    }
}

struct DeepSeekResponse: Codable {
    let id: String
    let object: String
    let created: Int
    let model: String
    let choices: [DeepSeekChoice]
    let usage: DeepSeekUsage?
}

struct DeepSeekError: Codable {
    let error: DeepSeekErrorDetail
}

struct DeepSeekErrorDetail: Codable {
    let message: String
    let type: String?
    let code: String?
}

// MARK: - Chat Message Model
struct ChatMessage: Identifiable, Codable {
    let id = UUID()
    let content: String
    let isUser: Bool
    let timestamp: Date
    
    init(content: String, isUser: Bool) {
        self.content = content
        self.isUser = isUser
        self.timestamp = Date()
    }
}

// MARK: - DeepSeek Service Protocol
protocol DeepSeekServiceProtocol {
    func sendMessage(_ message: String, conversationHistory: [ChatMessage]) -> AnyPublisher<String, Error>
    func getAICompanionResponse(for userMessage: String, context: [ChatMessage]) -> AnyPublisher<String, Error>
}

// MARK: - DeepSeek Service Implementation
class DeepSeekService: DeepSeekServiceProtocol, ObservableObject {
    private let baseURL = "https://api.deepseek.com/v1"
    private let apiKey: String
    private let session = URLSession.shared
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    init(apiKey: String) {
        self.apiKey = apiKey
    }
    
    // MARK: - Public Methods
    func sendMessage(_ message: String, conversationHistory: [ChatMessage] = []) -> AnyPublisher<String, Error> {
        return getAICompanionResponse(for: message, context: conversationHistory)
    }
    
    func getAICompanionResponse(for userMessage: String, context: [ChatMessage]) -> AnyPublisher<String, Error> {
        DispatchQueue.main.async {
            self.isLoading = true
            self.errorMessage = nil
        }
        
        return Future<String, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(DeepSeekErrorType.serviceUnavailable))
                return
            }
            
            Task {
                do {
                    let response = try await self.performChatCompletion(
                        userMessage: userMessage,
                        context: context
                    )
                    DispatchQueue.main.async {
                        self.isLoading = false
                    }
                    promise(.success(response))
                } catch {
                    DispatchQueue.main.async {
                        self.isLoading = false
                        self.errorMessage = error.localizedDescription
                    }
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Private Methods
    private func performChatCompletion(userMessage: String, context: [ChatMessage]) async throws -> String {
        // Build conversation messages
        var messages: [DeepSeekMessage] = []
        
        // Add system prompt for Buffr AI Companion
        messages.append(DeepSeekMessage(
            role: "system",
            content: createSystemPrompt()
        ))
        
        // Add conversation context (last 10 messages to stay within token limits)
        let recentContext = Array(context.suffix(10))
        for chatMessage in recentContext {
            messages.append(DeepSeekMessage(
                role: chatMessage.isUser ? "user" : "assistant",
                content: chatMessage.content
            ))
        }
        
        // Add current user message
        messages.append(DeepSeekMessage(
            role: "user",
            content: userMessage
        ))
        
        // Create request
        let request = DeepSeekRequest(
            model: "deepseek-chat",
            messages: messages,
            maxTokens: 1000,
            temperature: 0.7,
            stream: false
        )
        
        // Make API call
        let response = try await makeAPIRequest(request)
        return response.choices.first?.message.content ?? "I'm sorry, I couldn't process your request."
    }
    
    private func makeAPIRequest(_ request: DeepSeekRequest) async throws -> DeepSeekResponse {
        guard let url = URL(string: "\(baseURL)/chat/completions") else {
            throw DeepSeekErrorType.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw DeepSeekErrorType.encodingError
        }
        
        let (data, response) = try await session.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw DeepSeekErrorType.invalidResponse
        }
        
        if httpResponse.statusCode == 401 {
            throw DeepSeekErrorType.unauthorized
        } else if httpResponse.statusCode == 429 {
            throw DeepSeekErrorType.rateLimited
        } else if httpResponse.statusCode >= 400 {
            // Try to parse error response
            if let errorResponse = try? JSONDecoder().decode(DeepSeekError.self, from: data) {
                throw DeepSeekErrorType.apiError(errorResponse.error.message)
            } else {
                throw DeepSeekErrorType.serverError(httpResponse.statusCode)
            }
        }
        
        do {
            let deepSeekResponse = try JSONDecoder().decode(DeepSeekResponse.self, from: data)
            return deepSeekResponse
        } catch {
            throw DeepSeekErrorType.decodingError
        }
    }
    
    private func createSystemPrompt() -> String {
        return """
        You are the Buffr AI Companion, a helpful financial assistant for the Buffr Payment Companion app. You help users with:
        
        - Financial advice and guidance
        - Transaction explanations
        - Budget planning and savings tips
        - Understanding financial concepts
        - Navigation help within the app
        - General financial education
        
        You should be:
        - Friendly and approachable
        - Clear and concise in your explanations
        - Supportive of financial inclusion
        - Culturally aware of Southern African context
        - Focused on practical, actionable advice
        
        Keep responses helpful, accurate, and encouraging. If you don't know something specific about the user's account or transactions, guide them to the appropriate section of the app.
        """
    }
}

// MARK: - Error Types
enum DeepSeekErrorType: LocalizedError {
    case invalidURL
    case encodingError
    case decodingError
    case invalidResponse
    case unauthorized
    case rateLimited
    case serverError(Int)
    case apiError(String)
    case serviceUnavailable
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .encodingError:
            return "Failed to encode request"
        case .decodingError:
            return "Failed to decode response"
        case .invalidResponse:
            return "Invalid response from server"
        case .unauthorized:
            return "API key is invalid or expired"
        case .rateLimited:
            return "Rate limit exceeded. Please try again later."
        case .serverError(let code):
            return "Server error: \(code)"
        case .apiError(let message):
            return "API Error: \(message)"
        case .serviceUnavailable:
            return "AI service is currently unavailable"
        }
    }
}

