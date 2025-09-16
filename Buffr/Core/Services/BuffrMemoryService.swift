/**
 * Buffr AI Long-Term Memory Service
 * Implements mem0-based memory system for financial context awareness
 * Converted from TypeScript to Swift for iOS integration
 */

import Foundation
import Combine

// MARK: - Memory Types

struct FinancialMemory: Codable, Identifiable {
    let id: String
    let userId: String
    let memory: String
    let metadata: MemoryMetadata
    let embedding: [Double]?
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case memory
        case metadata
        case embedding
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct MemoryMetadata: Codable {
    let category: MemoryCategory
    let importance: Int // 1-10 scale
    let confidence: Double // 0-1 scale
    let timestamp: String
    let context: MemoryContext
    let tags: [String]
    let source: MemorySource
}

enum MemoryCategory: String, Codable, CaseIterable {
    case transaction = "transaction"
    case goal = "goal"
    case preference = "preference"
    case behavior = "behavior"
    case education = "education"
    case riskProfile = "risk_profile"
}

enum MemorySource: String, Codable, CaseIterable {
    case userInput = "user_input"
    case transactionAnalysis = "transaction_analysis"
    case behavioralPattern = "behavioral_pattern"
    case aiInference = "ai_inference"
}

struct MemoryContext: Codable {
    let sessionId: String?
    let transactionId: String?
    let goalId: String?
    let financialContext: String?
    
    enum CodingKeys: String, CodingKey {
        case sessionId = "session_id"
        case transactionId = "transaction_id"
        case goalId = "goal_id"
        case financialContext = "financial_context"
    }
}

struct MemorySearchResult: Codable {
    let memory: String
    let score: Double
    let metadata: MemoryMetadata
}

struct MemorySearchResponse: Codable {
    let results: [MemorySearchResult]
    let total: Int
    let query: String
    let userId: String
    
    enum CodingKeys: String, CodingKey {
        case results
        case total
        case query
        case userId = "user_id"
    }
}

struct MemoryAddRequest: Codable {
    let messages: [Message]
    let userId: String
    let metadata: MemoryMetadata?
    
    enum CodingKeys: String, CodingKey {
        case messages
        case userId = "user_id"
        case metadata
    }
}

struct Message: Codable {
    let role: MessageRole
    let content: String
}

enum MessageRole: String, Codable, CaseIterable {
    case user = "user"
    case assistant = "assistant"
    case system = "system"
}

struct MemoryUpdateRequest: Codable {
    let memoryId: String
    let memory: String
    let metadata: MemoryMetadata?
    
    enum CodingKeys: String, CodingKey {
        case memoryId = "memory_id"
        case memory
        case metadata
    }
}

struct MemoryDeleteRequest: Codable {
    let memoryId: String
    let userId: String
    
    enum CodingKeys: String, CodingKey {
        case memoryId = "memory_id"
        case userId = "user_id"
    }
}

// MARK: - Financial Context Types

struct UserFinancialProfile: Codable {
    let userId: String
    let riskTolerance: RiskTolerance
    let financialGoals: [String]
    let incomeLevel: IncomeLevel
    let employmentStatus: EmploymentStatus
    let informalTrader: Bool
    let preferredPaymentMethods: [String]
    let spendingCategories: [String]
    let savingsRate: Double
    let debtLevel: DebtLevel
    let investmentExperience: InvestmentExperience
    let lastUpdated: String
}

enum RiskTolerance: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
}

enum IncomeLevel: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
}

enum EmploymentStatus: String, Codable, CaseIterable {
    case employed = "employed"
    case selfEmployed = "self_employed"
    case unemployed = "unemployed"
    case retired = "retired"
}

enum DebtLevel: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
}

enum InvestmentExperience: String, Codable, CaseIterable {
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
}

struct TransactionPattern: Codable {
    let userId: String
    let pattern: PatternData
    let insights: PatternInsights
    let lastAnalyzed: String
}

struct PatternData: Codable {
    let typicalAmounts: [Double]
    let frequentMerchants: [String]
    let spendingCategories: [String: Double]
    let transactionTimes: [Double]
    let locations: [String]
}

struct PatternInsights: Codable {
    let spendingVolatility: Double
    let savingsConsistency: Double
    let riskBehavior: Double
    let financialStability: Double
}

struct FinancialGoal: Codable, Identifiable {
    let goalId: String
    let userId: String
    let title: String
    let description: String
    let targetAmount: Double
    let currentAmount: Double
    let targetDate: String
    let priority: GoalPriority
    let category: GoalCategory
    let status: GoalStatus
    let createdAt: String
    let updatedAt: String
    
    var id: String { goalId }
}

enum GoalPriority: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
}

enum GoalCategory: String, Codable, CaseIterable {
    case emergency = "emergency"
    case savings = "savings"
    case investment = "investment"
    case education = "education"
    case home = "home"
    case vehicle = "vehicle"
    case business = "business"
    case retirement = "retirement"
    case other = "other"
}

enum GoalStatus: String, Codable, CaseIterable {
    case active = "active"
    case completed = "completed"
    case paused = "paused"
    case cancelled = "cancelled"
}

// MARK: - BuffrMemoryService

@MainActor
class BuffrMemoryService: ObservableObject {
    private let baseUrl: String
    private let apiKey: String
    private let session: URLSession
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    init(config: [String: Any] = [:]) {
        self.baseUrl = config["mem0BaseUrl"] as? String ?? "http://localhost:8000"
        self.apiKey = config["mem0ApiKey"] as? String ?? ""
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - Core Memory Operations
    
    func searchMemories(query: String, userId: String, limit: Int = 5) async throws -> MemorySearchResponse {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseUrl)/api/memories/search")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "query": query,
            "user_id": userId,
            "limit": limit,
            "filters": [
                "categories": ["transaction", "goal", "preference", "behavior", "education", "risk_profile"]
            ]
        ] as [String: Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MemoryServiceError.searchFailed
        }
        
        return try JSONDecoder().decode(MemorySearchResponse.self, from: data)
    }
    
    func addMemory(messages: [Message], userId: String, metadata: MemoryMetadata? = nil) async throws -> FinancialMemory {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseUrl)/api/memories/add")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = MemoryAddRequest(
            messages: messages,
            userId: userId,
            metadata: metadata
        )
        
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MemoryServiceError.addFailed
        }
        
        return try JSONDecoder().decode(FinancialMemory.self, from: data)
    }
    
    func updateMemory(memoryId: String, memory: String, metadata: MemoryMetadata? = nil) async throws -> FinancialMemory {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseUrl)/api/memories/\(memoryId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = MemoryUpdateRequest(
            memoryId: memoryId,
            memory: memory,
            metadata: metadata
        )
        
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MemoryServiceError.updateFailed
        }
        
        return try JSONDecoder().decode(FinancialMemory.self, from: data)
    }
    
    func deleteMemory(memoryId: String, userId: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseUrl)/api/memories/\(memoryId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = MemoryDeleteRequest(memoryId: memoryId, userId: userId)
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MemoryServiceError.deleteFailed
        }
    }
    
    func getAllMemories(userId: String, limit: Int = 100) async throws -> [FinancialMemory] {
        isLoading = true
        defer { isLoading = false }
        
        var components = URLComponents(string: "\(baseUrl)/api/memories/user/\(userId)")!
        components.queryItems = [URLQueryItem(name: "limit", value: "\(limit)")]
        
        let url = components.url!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MemoryServiceError.fetchFailed
        }
        
        let responseData = try JSONDecoder().decode([String: [FinancialMemory]].self, from: data)
        return responseData["memories"] ?? []
    }
    
    // MARK: - Financial-Specific Memory Operations
    
    func addTransactionMemory(userId: String, transaction: Transaction, insights: TransactionInsights) async throws {
        let memoryContent = generateTransactionMemory(transaction: transaction, insights: insights)
        
        let metadata = MemoryMetadata(
            category: .transaction,
            importance: calculateTransactionImportance(transaction: transaction),
            confidence: 0.9,
            timestamp: ISO8601DateFormatter().string(from: Date()),
            context: MemoryContext(
                sessionId: nil,
                transactionId: transaction.id,
                goalId: nil,
                financialContext: "transaction_analysis"
            ),
            tags: generateTransactionTags(transaction: transaction),
            source: .transactionAnalysis
        )
        
        let message = Message(role: .system, content: memoryContent)
        _ = try await addMemory(messages: [message], userId: userId, metadata: metadata)
    }
    
    func addGoalMemory(userId: String, goal: FinancialGoal) async throws {
        let memoryContent = generateGoalMemory(goal: goal)
        
        let metadata = MemoryMetadata(
            category: .goal,
            importance: calculateGoalImportance(goal: goal),
            confidence: 0.95,
            timestamp: ISO8601DateFormatter().string(from: Date()),
            context: MemoryContext(
                sessionId: nil,
                transactionId: nil,
                goalId: goal.goalId,
                financialContext: "goal_management"
            ),
            tags: generateGoalTags(goal: goal),
            source: .userInput
        )
        
        let message = Message(role: .system, content: memoryContent)
        _ = try await addMemory(messages: [message], userId: userId, metadata: metadata)
    }
    
    func addBehavioralMemory(userId: String, behavior: UserBehavior, pattern: TransactionPattern) async throws {
        let memoryContent = generateBehavioralMemory(behavior: behavior, pattern: pattern)
        
        let metadata = MemoryMetadata(
            category: .behavior,
            importance: calculateBehavioralImportance(behavior: behavior),
            confidence: 0.8,
            timestamp: ISO8601DateFormatter().string(from: Date()),
            context: MemoryContext(
                sessionId: nil,
                transactionId: nil,
                goalId: nil,
                financialContext: "behavioral_analysis"
            ),
            tags: generateBehavioralTags(behavior: behavior),
            source: .behavioralPattern
        )
        
        let message = Message(role: .system, content: memoryContent)
        _ = try await addMemory(messages: [message], userId: userId, metadata: metadata)
    }
    
    // MARK: - Memory Generation Helpers
    
    private func generateTransactionMemory(transaction: Transaction, insights: TransactionInsights) -> String {
        return """
        Transaction Analysis: \(transaction.description)
        Amount: \(transaction.amount)
        Category: \(transaction.category)
        Merchant: \(transaction.merchant ?? "Unknown")
        Insights: \(insights.summary)
        Risk Level: \(insights.riskLevel)
        """
    }
    
    private func generateGoalMemory(goal: FinancialGoal) -> String {
        return """
        Financial Goal: \(goal.title)
        Description: \(goal.description)
        Target Amount: \(goal.targetAmount)
        Current Progress: \(goal.currentAmount)/\(goal.targetAmount) (\((goal.currentAmount/goal.targetAmount * 100).rounded())%)
        Target Date: \(goal.targetDate)
        Priority: \(goal.priority.rawValue)
        Status: \(goal.status.rawValue)
        """
    }
    
    private func generateBehavioralMemory(behavior: UserBehavior, pattern: TransactionPattern) -> String {
        return """
        Behavioral Pattern: \(behavior.patternType)
        Frequency: \(behavior.frequency)
        Consistency: \(pattern.insights.savingsConsistency)
        Risk Behavior: \(pattern.insights.riskBehavior)
        Financial Stability: \(pattern.insights.financialStability)
        """
    }
    
    private func calculateTransactionImportance(transaction: Transaction) -> Int {
        // Calculate importance based on amount, category, and frequency
        let amountScore = min(Int(transaction.amount / 100), 10)
        let categoryScore = getCategoryImportance(category: transaction.category)
        return min(amountScore + categoryScore, 10)
    }
    
    private func calculateGoalImportance(goal: FinancialGoal) -> Int {
        switch goal.priority {
        case .critical: return 10
        case .high: return 8
        case .medium: return 6
        case .low: return 4
        }
    }
    
    private func calculateBehavioralImportance(behavior: UserBehavior) -> Int {
        switch behavior.frequency {
        case .daily: return 9
        case .weekly: return 7
        case .monthly: return 5
        case .occasional: return 3
        }
    }
    
    private func generateTransactionTags(transaction: Transaction) -> [String] {
        var tags = [transaction.category]
        if let merchant = transaction.merchant {
            tags.append(merchant)
        }
        tags.append("amount_\(Int(transaction.amount))")
        return tags
    }
    
    private func generateGoalTags(goal: FinancialGoal) -> [String] {
        return [
            goal.category.rawValue,
            goal.priority.rawValue,
            goal.status.rawValue,
            "target_\(Int(goal.targetAmount))"
        ]
    }
    
    private func generateBehavioralTags(behavior: UserBehavior) -> [String] {
        return [
            behavior.patternType,
            behavior.frequency.rawValue,
            "behavioral_pattern"
        ]
    }
    
    private func getCategoryImportance(category: String) -> Int {
        switch category.lowercased() {
        case "groceries", "utilities", "rent": return 3
        case "entertainment", "dining": return 2
        case "savings", "investment": return 5
        default: return 1
        }
    }
}

// MARK: - Supporting Types

struct Transaction: Codable, Identifiable {
    let id: String
    let amount: Double
    let description: String
    let category: String
    let merchant: String?
    let date: String
}

struct TransactionInsights: Codable {
    let summary: String
    let riskLevel: String
    let category: String
}

struct UserBehavior: Codable {
    let patternType: String
    let frequency: BehaviorFrequency
    let description: String
}

enum BehaviorFrequency: String, Codable, CaseIterable {
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    case occasional = "occasional"
}

// MARK: - Error Types

enum MemoryServiceError: LocalizedError {
    case searchFailed
    case addFailed
    case updateFailed
    case deleteFailed
    case fetchFailed
    case initializationFailed
    
    var errorDescription: String? {
        switch self {
        case .searchFailed:
            return "Failed to search memories"
        case .addFailed:
            return "Failed to add memory"
        case .updateFailed:
            return "Failed to update memory"
        case .deleteFailed:
            return "Failed to delete memory"
        case .fetchFailed:
            return "Failed to fetch memories"
        case .initializationFailed:
            return "Memory service initialization failed"
        }
    }
}
