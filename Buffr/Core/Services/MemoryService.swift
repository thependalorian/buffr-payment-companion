/**
 * Buffr AI Long-Term Memory Service
 * Implements mem0-based memory system for financial context awareness
 */

import Foundation
import Combine
import CoreData

// MARK: - Memory Models

struct FinancialMemory: Codable, Identifiable {
    let id: String
    let userId: String
    let memory: String
    let metadata: MemoryMetadata
    let embedding: [Double]?
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id, userId = "user_id", memory, metadata, embedding
        case createdAt = "created_at", updatedAt = "updated_at"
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
        case results, total, query
        case userId = "user_id"
    }
}

struct MemoryAddRequest: Codable {
    let messages: [MemoryMessage]
    let userId: String
    let metadata: MemoryMetadata?
    
    enum CodingKeys: String, CodingKey {
        case messages
        case userId = "user_id"
        case metadata
    }
}

struct MemoryMessage: Codable {
    let role: String
    let content: String
}

struct MemoryUpdateRequest: Codable {
    let memoryId: String
    let memory: String
    let metadata: MemoryMetadata?
    
    enum CodingKeys: String, CodingKey {
        case memoryId = "memory_id"
        case memory, metadata
    }
}

// MARK: - Financial Context Models

struct UserFinancialProfile: Codable {
    let userId: String
    let riskTolerance: RiskTolerance
    let financialGoals: [FinancialGoalType]
    let incomeLevel: IncomeLevel
    let employmentStatus: EmploymentStatus
    let informalTrader: Bool
    let preferredPaymentMethods: [String]
    let spendingCategories: [String]
    let savingsRate: Double
    let debtLevel: DebtLevel
    let lastUpdated: String
}

enum RiskTolerance: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
}

enum FinancialGoalType: String, Codable, CaseIterable {
    case emergencyFund = "emergency_fund"
    case retirement = "retirement"
    case education = "education"
    case business = "business"
    case property = "property"
    case debtPayoff = "debt_payoff"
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


struct TransactionPattern: Codable {
    let userId: String
    let pattern: TransactionPatternData
    let insights: TransactionInsights
    let lastAnalyzed: String
}

struct TransactionPatternData: Codable {
    let typicalAmounts: [Double]
    let frequentMerchants: [String]
    let spendingCategories: [String: Double]
    let transactionTimes: [Int]
    let locations: [String]
}

struct TransactionInsights: Codable {
    let spendingVolatility: Double
    let savingsConsistency: Double
    let riskBehavior: Double
    let financialStability: Double
}

struct FinancialGoal: Codable, Identifiable {
    let id: String
    let userId: String
    let goalId: String
    let type: FinancialGoalType
    let targetAmount: Double
    let currentAmount: Double
    let targetDate: String
    let priority: GoalPriority
    let status: GoalStatus
    let progress: Double
    let milestones: [GoalMilestone]
    let lastUpdated: String
}

enum GoalPriority: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
}

enum GoalStatus: String, Codable, CaseIterable {
    case active = "active"
    case completed = "completed"
    case paused = "paused"
    case cancelled = "cancelled"
}

struct GoalMilestone: Codable {
    let amount: Double
    let date: String
    let achieved: Bool
}

// MARK: - Memory Service

@MainActor
class MemoryService: ObservableObject {
    @Published var isLoading = false
    @Published var error: Error?
    
    private let baseURL: String
    private let apiKey: String
    private let session: URLSession
    private var cancellables = Set<AnyCancellable>()
    
    init(baseURL: String = "http://localhost:8000", apiKey: String = "") {
        self.baseURL = baseURL
        self.apiKey = apiKey
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - Core Memory Operations
    
    func searchMemories(query: String, userId: String, limit: Int = 5) async throws -> MemorySearchResponse {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/memories/search")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let requestBody = [
            "query": query,
            "user_id": userId,
            "limit": limit,
            "filters": [
                "categories": MemoryCategory.allCases.map { $0.rawValue }
            ]
        ] as [String: Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MemoryServiceError.networkError("Failed to search memories")
        }
        
        return try JSONDecoder().decode(MemorySearchResponse.self, from: data)
    }
    
    func addMemory(messages: [MemoryMessage], userId: String, metadata: MemoryMetadata) async throws -> FinancialMemory {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/memories/add")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let requestBody = MemoryAddRequest(
            messages: messages,
            userId: userId,
            metadata: metadata
        )
        
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MemoryServiceError.networkError("Failed to add memory")
        }
        
        return try JSONDecoder().decode(FinancialMemory.self, from: data)
    }
    
    func updateMemory(memoryId: String, memory: String, metadata: MemoryMetadata) async throws -> FinancialMemory {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/memories/\(memoryId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let requestBody = MemoryUpdateRequest(
            memoryId: memoryId,
            memory: memory,
            metadata: metadata
        )
        
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MemoryServiceError.networkError("Failed to update memory")
        }
        
        return try JSONDecoder().decode(FinancialMemory.self, from: data)
    }
    
    func deleteMemory(memoryId: String, userId: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/memories/\(memoryId)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let requestBody = ["user_id": userId]
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MemoryServiceError.networkError("Failed to delete memory")
        }
    }
    
    func getAllMemories(userId: String, limit: Int = 100) async throws -> [FinancialMemory] {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/memories/user/\(userId)?limit=\(limit)")!
        var request = URLRequest(url: url)
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw MemoryServiceError.networkError("Failed to get memories")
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
                transactionId: transaction.id?.uuidString,
                goalId: nil,
                financialContext: "transaction_analysis"
            ),
            tags: generateTransactionTags(transaction: transaction),
            source: .transactionAnalysis
        )
        
        let messages = [MemoryMessage(role: "system", content: memoryContent)]
        _ = try await addMemory(messages: messages, userId: userId, metadata: metadata)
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
        
        let messages = [MemoryMessage(role: "system", content: memoryContent)]
        _ = try await addMemory(messages: messages, userId: userId, metadata: metadata)
    }
    
    func addBehavioralMemory(userId: String, behavior: String, pattern: TransactionPattern) async throws {
        let memoryContent = generateBehavioralMemory(behavior: behavior, pattern: pattern)
        let metadata = MemoryMetadata(
            category: .behavior,
            importance: 7,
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
        
        let messages = [MemoryMessage(role: "system", content: memoryContent)]
        _ = try await addMemory(messages: messages, userId: userId, metadata: metadata)
    }
    
    func addPreferenceMemory(userId: String, preference: String, type: String, importance: String = "medium") async throws {
        let memoryContent = generatePreferenceMemory(preference: preference, type: type)
        let metadata = MemoryMetadata(
            category: .preference,
            importance: 8,
            confidence: 0.9,
            timestamp: ISO8601DateFormatter().string(from: Date()),
            context: MemoryContext(
                sessionId: nil,
                transactionId: nil,
                goalId: nil,
                financialContext: "user_preferences"
            ),
            tags: generatePreferenceTags(preference: preference, type: type),
            source: .userInput
        )
        
        let messages = [MemoryMessage(role: "user", content: memoryContent)]
        _ = try await addMemory(messages: messages, userId: userId, metadata: metadata)
    }
    
    func addRiskProfileMemory(userId: String, riskProfile: UserFinancialProfile) async throws {
        let memoryContent = generateRiskProfileMemory(riskProfile: riskProfile)
        let metadata = MemoryMetadata(
            category: .riskProfile,
            importance: 9,
            confidence: 0.85,
            timestamp: ISO8601DateFormatter().string(from: Date()),
            context: MemoryContext(
                sessionId: nil,
                transactionId: nil,
                goalId: nil,
                financialContext: "risk_assessment"
            ),
            tags: generateRiskProfileTags(riskProfile: riskProfile),
            source: .aiInference
        )
        
        let messages = [MemoryMessage(role: "system", content: memoryContent)]
        _ = try await addMemory(messages: messages, userId: userId, metadata: metadata)
    }
    
    func addEducationalMemory(userId: String, topic: String, understanding: String, concepts: [String]) async throws {
        let memoryContent = generateEducationalMemory(topic: topic, understanding: understanding, concepts: concepts)
        let metadata = MemoryMetadata(
            category: .education,
            importance: 6,
            confidence: 0.9,
            timestamp: ISO8601DateFormatter().string(from: Date()),
            context: MemoryContext(
                sessionId: nil,
                transactionId: nil,
                goalId: nil,
                financialContext: "financial_education"
            ),
            tags: generateEducationalTags(topic: topic, understanding: understanding),
            source: .aiInference
        )
        
        let messages = [MemoryMessage(role: "assistant", content: memoryContent)]
        _ = try await addMemory(messages: messages, userId: userId, metadata: metadata)
    }
    
    // MARK: - Memory Retrieval for AI Context
    
    func getFinancialContext(userId: String, query: String) async throws -> String {
        let memories = try await searchMemories(query: query, userId: userId, limit: 10)
        
        if memories.results.isEmpty {
            return "No relevant financial context found for this user."
        }
        
        var contextSections: [MemoryCategory: [String]] = [:]
        for category in MemoryCategory.allCases {
            contextSections[category] = []
        }
        
        // Categorize memories
        for result in memories.results {
            let category = result.metadata.category
            contextSections[category]?.append(result.memory)
        }
        
        // Build context string
        var context = "**Financial Context for User:**\n\n"
        
        if let riskProfileMemories = contextSections[.riskProfile], !riskProfileMemories.isEmpty {
            context += "**Risk Profile:**\n" + riskProfileMemories.joined(separator: "\n") + "\n\n"
        }
        
        if let goalMemories = contextSections[.goal], !goalMemories.isEmpty {
            context += "**Financial Goals:**\n" + goalMemories.joined(separator: "\n") + "\n\n"
        }
        
        if let preferenceMemories = contextSections[.preference], !preferenceMemories.isEmpty {
            context += "**User Preferences:**\n" + preferenceMemories.joined(separator: "\n") + "\n\n"
        }
        
        if let behaviorMemories = contextSections[.behavior], !behaviorMemories.isEmpty {
            context += "**Behavioral Patterns:**\n" + behaviorMemories.joined(separator: "\n") + "\n\n"
        }
        
        if let transactionMemories = contextSections[.transaction], !transactionMemories.isEmpty {
            context += "**Transaction History Insights:**\n" + transactionMemories.joined(separator: "\n") + "\n\n"
        }
        
        if let educationMemories = contextSections[.education], !educationMemories.isEmpty {
            context += "**Financial Education:**\n" + educationMemories.joined(separator: "\n") + "\n\n"
        }
        
        return context
    }
    
    // MARK: - Memory Analysis and Insights
    
    func analyzeUserFinancialProfile(userId: String) async throws -> UserFinancialProfile {
        let allMemories = try await getAllMemories(userId: userId, limit: 200)
        
        var profile = UserFinancialProfile(
            userId: userId,
            riskTolerance: .medium,
            financialGoals: [],
            incomeLevel: .medium,
            employmentStatus: .employed,
            informalTrader: false,
            preferredPaymentMethods: [],
            spendingCategories: [],
            savingsRate: 0.0,
            debtLevel: .medium,
            lastUpdated: ISO8601DateFormatter().string(from: Date())
        )
        
        // Analyze memories to build profile
        for memory in allMemories {
            let content = memory.memory.lowercased()
            let category = memory.metadata.category
            
            // Risk tolerance analysis
            if category == .riskProfile || category == .behavior {
                if content.contains("conservative") || content.contains("safe") {
                    profile = UserFinancialProfile(
                        userId: profile.userId,
                        riskTolerance: .low,
                        financialGoals: profile.financialGoals,
                        incomeLevel: profile.incomeLevel,
                        employmentStatus: profile.employmentStatus,
                        informalTrader: profile.informalTrader,
                        preferredPaymentMethods: profile.preferredPaymentMethods,
                        spendingCategories: profile.spendingCategories,
                        savingsRate: profile.savingsRate,
                        debtLevel: profile.debtLevel,
                        lastUpdated: profile.lastUpdated
                    )
                } else if content.contains("aggressive") || content.contains("high risk") {
                    profile = UserFinancialProfile(
                        userId: profile.userId,
                        riskTolerance: .high,
                        financialGoals: profile.financialGoals,
                        incomeLevel: profile.incomeLevel,
                        employmentStatus: profile.employmentStatus,
                        informalTrader: profile.informalTrader,
                        preferredPaymentMethods: profile.preferredPaymentMethods,
                        spendingCategories: profile.spendingCategories,
                        savingsRate: profile.savingsRate,
                        debtLevel: profile.debtLevel,
                        lastUpdated: profile.lastUpdated
                    )
                }
            }
            
            // Financial goals extraction
            if category == .goal {
                var goals = profile.financialGoals
                if content.contains("emergency fund") { goals.append(.emergencyFund) }
                if content.contains("retirement") { goals.append(.retirement) }
                if content.contains("education") { goals.append(.education) }
                if content.contains("business") { goals.append(.business) }
                if content.contains("property") || content.contains("house") { goals.append(.property) }
                if content.contains("debt") { goals.append(.debtPayoff) }
                
                profile = UserFinancialProfile(
                    userId: profile.userId,
                    riskTolerance: profile.riskTolerance,
                    financialGoals: goals,
                    incomeLevel: profile.incomeLevel,
                    employmentStatus: profile.employmentStatus,
                    informalTrader: profile.informalTrader,
                    preferredPaymentMethods: profile.preferredPaymentMethods,
                    spendingCategories: profile.spendingCategories,
                    savingsRate: profile.savingsRate,
                    debtLevel: profile.debtLevel,
                    lastUpdated: profile.lastUpdated
                )
            }
            
            // Employment status
            if content.contains("self-employed") || content.contains("freelance") {
                profile = UserFinancialProfile(
                    userId: profile.userId,
                    riskTolerance: profile.riskTolerance,
                    financialGoals: profile.financialGoals,
                    incomeLevel: profile.incomeLevel,
                    employmentStatus: .selfEmployed,
                    informalTrader: profile.informalTrader,
                    preferredPaymentMethods: profile.preferredPaymentMethods,
                    spendingCategories: profile.spendingCategories,
                    savingsRate: profile.savingsRate,
                    debtLevel: profile.debtLevel,
                    lastUpdated: profile.lastUpdated
                )
            } else if content.contains("unemployed") {
                profile = UserFinancialProfile(
                    userId: profile.userId,
                    riskTolerance: profile.riskTolerance,
                    financialGoals: profile.financialGoals,
                    incomeLevel: profile.incomeLevel,
                    employmentStatus: .unemployed,
                    informalTrader: profile.informalTrader,
                    preferredPaymentMethods: profile.preferredPaymentMethods,
                    spendingCategories: profile.spendingCategories,
                    savingsRate: profile.savingsRate,
                    debtLevel: profile.debtLevel,
                    lastUpdated: profile.lastUpdated
                )
            } else if content.contains("retired") {
                profile = UserFinancialProfile(
                    userId: profile.userId,
                    riskTolerance: profile.riskTolerance,
                    financialGoals: profile.financialGoals,
                    incomeLevel: profile.incomeLevel,
                    employmentStatus: .retired,
                    informalTrader: profile.informalTrader,
                    preferredPaymentMethods: profile.preferredPaymentMethods,
                    spendingCategories: profile.spendingCategories,
                    savingsRate: profile.savingsRate,
                    debtLevel: profile.debtLevel,
                    lastUpdated: profile.lastUpdated
                )
            }
            
            // Informal trader detection
            if content.contains("informal") || content.contains("street vendor") || content.contains("small business") {
                profile = UserFinancialProfile(
                    userId: profile.userId,
                    riskTolerance: profile.riskTolerance,
                    financialGoals: profile.financialGoals,
                    incomeLevel: profile.incomeLevel,
                    employmentStatus: profile.employmentStatus,
                    informalTrader: true,
                    preferredPaymentMethods: profile.preferredPaymentMethods,
                    spendingCategories: profile.spendingCategories,
                    savingsRate: profile.savingsRate,
                    debtLevel: profile.debtLevel,
                    lastUpdated: profile.lastUpdated
                )
            }
            
            // Investment experience analysis removed for liability reasons
        }
        
        return profile
    }
    
    // MARK: - Memory Generation Helpers
    
    private func generateTransactionMemory(transaction: Transaction, insights: TransactionInsights) -> String {
        return """
        Transaction Analysis: User made a \(transaction.type ?? "unknown") transaction of N$\(transaction.amount) to \(transaction.merchant ?? "unknown merchant") on \(transaction.date?.formatted() ?? "unknown date").
        Category: \(transaction.category ?? "unknown").
        Insights: Standard transaction pattern.
        Behavioral note: No significant behavioral patterns detected.
        """
    }
    
    private func generateGoalMemory(goal: FinancialGoal) -> String {
        return """
        Financial Goal: User has a \(goal.type.rawValue) goal to save N$\(goal.targetAmount) by \(goal.targetDate).
        Current progress: \(goal.progress)% (N$\(goal.currentAmount) saved).
        Priority: \(goal.priority.rawValue).
        Status: \(goal.status.rawValue).
        Milestones: \(goal.milestones.filter { $0.achieved }.count)/\(goal.milestones.count) achieved.
        """
    }
    
    private func generateBehavioralMemory(behavior: String, pattern: TransactionPattern) -> String {
        return """
        Behavioral Pattern: User shows \(behavior) spending behavior.
        Spending volatility: \(String(format: "%.2f", pattern.insights.spendingVolatility)).
        Savings consistency: \(String(format: "%.2f", pattern.insights.savingsConsistency)).
        Risk behavior: \(String(format: "%.2f", pattern.insights.riskBehavior)).
        Financial stability: \(String(format: "%.2f", pattern.insights.financialStability)).
        Typical spending: \(pattern.pattern.spendingCategories.keys.joined(separator: ", ")).
        """
    }
    
    private func generatePreferenceMemory(preference: String, type: String) -> String {
        return """
        User Preference: \(type) - \(preference).
        Importance: medium.
        Context: general preference.
        Last updated: \(ISO8601DateFormatter().string(from: Date())).
        """
    }
    
    private func generateRiskProfileMemory(riskProfile: UserFinancialProfile) -> String {
        return """
        Risk Profile: User has \(riskProfile.riskTolerance.rawValue) risk tolerance.
        Financial stability: medium.
        Risk factors: none identified.
        Recommended approach: balanced approach.
        """
    }
    
    private func generateEducationalMemory(topic: String, understanding: String, concepts: [String]) -> String {
        return """
        Financial Education: User learned about \(topic).
        Understanding level: \(understanding).
        Key concepts: \(concepts.joined(separator: ", ")).
        Application: not yet applied.
        Follow-up needed: none.
        """
    }
    
    // MARK: - Tag Generation Helpers
    
    private func generateTransactionTags(transaction: Transaction) -> [String] {
        var tags = [transaction.category ?? "unknown", transaction.type ?? "unknown"]
        if let amount = transaction.amount, amount > 1000 {
            tags.append("large_transaction")
        }
        if let merchant = transaction.merchant {
            tags.append(merchant.lowercased().replacingOccurrences(of: " ", with: "_"))
        }
        return tags
    }
    
    private func generateGoalTags(goal: FinancialGoal) -> [String] {
        return [goal.type.rawValue, goal.priority.rawValue, goal.status.rawValue, "financial_goal"]
    }
    
    private func generateBehavioralTags(behavior: String) -> [String] {
        return [behavior, "behavioral_analysis", "spending_pattern"]
    }
    
    private func generatePreferenceTags(preference: String, type: String) -> [String] {
        return [type, "user_preference", "medium"]
    }
    
    private func generateRiskProfileTags(riskProfile: UserFinancialProfile) -> [String] {
        return [riskProfile.riskTolerance.rawValue, "risk_assessment", "financial_profile"]
    }
    
    private func generateEducationalTags(topic: String, understanding: String) -> [String] {
        return [topic, "financial_education", understanding]
    }
    
    // MARK: - Importance Calculation Helpers
    
    private func calculateTransactionImportance(transaction: Transaction) -> Int {
        var importance = 5 // Base importance
        
        if let amount = transaction.amount {
            if amount > 5000 { importance += 2 }
            if amount > 10000 { importance += 1 }
        }
        
        if transaction.category == "savings" { importance += 2 }
        if transaction.type == "credit", let amount = transaction.amount, amount > 1000 { importance += 1 }
        
        return min(10, importance)
    }
    
    private func calculateGoalImportance(goal: FinancialGoal) -> Int {
        var importance = 6 // Base importance for goals
        
        switch goal.priority {
        case .high: importance += 2
        case .medium: importance += 1
        case .low: break
        }
        
        if goal.type == .emergencyFund { importance += 1 }
        if goal.type == .retirement { importance += 2 }
        if goal.targetAmount > 100000 { importance += 1 }
        
        return min(10, importance)
    }
    
    // MARK: - Memory Cleanup and Maintenance
    
    func cleanupOldMemories(userId: String, daysOld: Int = 365) async throws -> Int {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -daysOld, to: Date())!
        let cutoffString = ISO8601DateFormatter().string(from: cutoffDate)
        
        let allMemories = try await getAllMemories(userId: userId, limit: 1000)
        let oldMemories = allMemories.filter { memory in
            memory.createdAt < cutoffString && memory.metadata.importance < 7
        }
        
        var deletedCount = 0
        for memory in oldMemories {
            do {
                try await deleteMemory(memoryId: memory.id, userId: userId)
                deletedCount += 1
            } catch {
                print("Failed to delete memory \(memory.id): \(error)")
            }
        }
        
        return deletedCount
    }
    
    func getMemoryStats(userId: String) async throws -> MemoryStats {
        let allMemories = try await getAllMemories(userId: userId, limit: 1000)
        
        var stats = MemoryStats(
            total: allMemories.count,
            byCategory: [:],
            byImportance: [:],
            bySource: [:],
            averageImportance: 0.0,
            averageConfidence: 0.0,
            oldestMemory: nil,
            newestMemory: nil
        )
        
        var totalImportance = 0
        var totalConfidence = 0.0
        var oldestDate: Date?
        var newestDate: Date?
        
        for memory in allMemories {
            // Category stats
            let category = memory.metadata.category.rawValue
            stats.byCategory[category, default: 0] += 1
            
            // Importance stats
            let importance = memory.metadata.importance
            stats.byImportance[importance, default: 0] += 1
            totalImportance += importance
            
            // Source stats
            let source = memory.metadata.source.rawValue
            stats.bySource[source, default: 0] += 1
            totalConfidence += memory.metadata.confidence
            
            // Date tracking
            if let createdDate = ISO8601DateFormatter().date(from: memory.createdAt) {
                if oldestDate == nil || createdDate < oldestDate! {
                    oldestDate = createdDate
                    stats.oldestMemory = memory.createdAt
                }
                if newestDate == nil || createdDate > newestDate! {
                    newestDate = createdDate
                    stats.newestMemory = memory.createdAt
                }
            }
        }
        
        stats.averageImportance = allMemories.isEmpty ? 0.0 : Double(totalImportance) / Double(allMemories.count)
        stats.averageConfidence = allMemories.isEmpty ? 0.0 : totalConfidence / Double(allMemories.count)
        
        return stats
    }
}

// MARK: - Supporting Types

struct MemoryStats: Codable {
    let total: Int
    let byCategory: [String: Int]
    let byImportance: [Int: Int]
    let bySource: [String: Int]
    let averageImportance: Double
    let averageConfidence: Double
    let oldestMemory: String?
    let newestMemory: String?
}

enum MemoryServiceError: Error, LocalizedError {
    case networkError(String)
    case decodingError(String)
    case encodingError(String)
    case invalidResponse(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return "Network error: \(message)"
        case .decodingError(let message):
            return "Decoding error: \(message)"
        case .encodingError(let message):
            return "Encoding error: \(message)"
        case .invalidResponse(let message):
            return "Invalid response: \(message)"
        }
    }
}
