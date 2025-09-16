/**
 * Buffr AI Agent Service
 * Integrates with memory service and provides AI-powered financial assistance
 */

import Foundation
import Combine
import CoreData

// MARK: - AI Agent Models

struct AIAgentRequest: Codable {
    let query: String
    let userId: String
    let sessionId: String?
    let context: String?
    let includeMemory: Bool
}

struct AIAgentResponse: Codable {
    let response: String
    let confidence: Double
    let sources: [String]
    let recommendations: [String]
    let followUpQuestions: [String]
    let memoryUpdated: Bool
    let sessionId: String
}

struct AIAgentContext: Codable {
    let userProfile: UserFinancialProfile?
    let recentTransactions: [Transaction]?
    let activeGoals: [FinancialGoal]?
    let riskAssessment: RiskAssessment?
}

struct RiskAssessment: Codable {
    let riskTolerance: RiskTolerance
    let riskScore: Double
    let factors: [String]
    let recommendations: [String]
}


// MARK: - AI Agent Service

@MainActor
class AIAgentService: ObservableObject {
    @Published var isLoading = false
    @Published var error: Error?
    @Published var currentResponse: AIAgentResponse?
    
    private let memoryService: MemoryService
    private let deepSeekService: DeepSeekService
    private let persistenceController: PersistenceController
    private var cancellables = Set<AnyCancellable>()
    
    init(memoryService: MemoryService, deepSeekService: DeepSeekService, persistenceController: PersistenceController) {
        self.memoryService = memoryService
        self.deepSeekService = deepSeekService
        self.persistenceController = persistenceController
    }
    
    // MARK: - Main AI Agent Interface
    
    func processQuery(_ request: AIAgentRequest) async throws -> AIAgentResponse {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Step 1: Gather context and memories
            let context = try await gatherContext(for: request)
            
            // Step 2: Build enhanced prompt with memory
            let enhancedPrompt = try await buildEnhancedPrompt(request: request, context: context)
            
            // Step 3: Get AI response
            let aiResponse = try await getAIResponse(prompt: enhancedPrompt, context: context)
            
            // Step 4: Process and store memories
            let memoryUpdated = try await processAndStoreMemories(
                request: request,
                response: aiResponse,
                context: context
            )
            
            // Step 5: Generate follow-up questions
            let followUpQuestions = generateFollowUpQuestions(
                query: request.query,
                response: aiResponse,
                context: context
            )
            
            let finalResponse = AIAgentResponse(
                response: aiResponse,
                confidence: calculateConfidence(response: aiResponse, context: context),
                sources: extractSources(response: aiResponse),
                recommendations: extractRecommendations(response: aiResponse),
                followUpQuestions: followUpQuestions,
                memoryUpdated: memoryUpdated,
                sessionId: request.sessionId ?? generateSessionId()
            )
            
            currentResponse = finalResponse
            return finalResponse
            
        } catch {
            self.error = error
            throw error
        }
    }
    
    // MARK: - Context Gathering
    
    private func gatherContext(for request: AIAgentRequest) async throws -> AIAgentContext {
        let userProfile = try await memoryService.analyzeUserFinancialProfile(userId: request.userId)
        
        let recentTransactions = try await getRecentTransactions(userId: request.userId)
        let activeGoals = try await getActiveGoals(userId: request.userId)
        let riskAssessment = try await assessRisk(userId: request.userId, profile: userProfile)
        
        return AIAgentContext(
            userProfile: userProfile,
            recentTransactions: recentTransactions,
            activeGoals: activeGoals,
            riskAssessment: riskAssessment
        )
    }
    
    private func getRecentTransactions(userId: String) async throws -> [Transaction] {
        let context = persistenceController.container.viewContext
        let request: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        request.predicate = NSPredicate(format: "user.id == %@", userId)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Transaction.date, ascending: false)]
        request.fetchLimit = 10
        
        return try context.fetch(request)
    }
    
    private func getActiveGoals(userId: String) async throws -> [FinancialGoal] {
        // This would typically come from your goals service
        // For now, return empty array
        return []
    }
    
    private func assessRisk(userId: String, profile: UserFinancialProfile) async throws -> RiskAssessment {
        let riskScore = calculateRiskScore(profile: profile)
        let factors = identifyRiskFactors(profile: profile)
        let recommendations = generateRiskRecommendations(profile: profile, score: riskScore)
        
        return RiskAssessment(
            riskTolerance: profile.riskTolerance,
            riskScore: riskScore,
            factors: factors,
            recommendations: recommendations
        )
    }
    
    
    // MARK: - Enhanced Prompt Building
    
    private func buildEnhancedPrompt(request: AIAgentRequest, context: AIAgentContext) async throws -> String {
        var prompt = """
        You are Buffr, the AI financial companion for Namibian users. You provide personalized, culturally-aware financial advice.
        
        **User Query:** \(request.query)
        
        **User Context:**
        """
        
        // Add user profile context
        if let profile = context.userProfile {
            prompt += """
            
            **Financial Profile:**
            - Risk Tolerance: \(profile.riskTolerance.rawValue)
            - Employment: \(profile.employmentStatus.rawValue)
            - Merchant: \(profile.informalTrader ? "Yes" : "No")
            - Financial Goals: \(profile.financialGoals.map { $0.rawValue }.joined(separator: ", "))
            """
        }
        
        // Add recent transaction context
        if let transactions = context.recentTransactions, !transactions.isEmpty {
            prompt += """
            
            **Recent Transactions:**
            """
            for transaction in transactions.prefix(5) {
                prompt += "\n- \(transaction.type ?? "Unknown"): N$\(transaction.amount) to \(transaction.merchant ?? "Unknown")"
            }
        }
        
        // Add risk assessment
        if let risk = context.riskAssessment {
            prompt += """
            
            **Risk Assessment:**
            - Risk Score: \(String(format: "%.1f", risk.riskScore))/10
            - Key Factors: \(risk.factors.joined(separator: ", "))
            """
        }
        
        
        // Add memory context if requested
        if request.includeMemory {
            let memoryContext = try await memoryService.getFinancialContext(
                userId: request.userId,
                query: request.query
            )
            prompt += "\n\n**Memory Context:**\n\(memoryContext)"
        }
        
        prompt += """
        
        **Instructions:**
        1. Provide personalized, actionable advice based on the user's context
        2. Consider Namibian financial regulations and cultural factors
        3. Be empathetic and supportive, especially for merchants
        4. Include specific next steps and recommendations
        5. Use Namibian Dollar (N$) for all amounts
        6. Reference local banks and financial institutions when relevant
        7. Consider the user's risk tolerance and financial goals
        
        **Response Format:**
        Provide a comprehensive response that addresses the user's query with specific, actionable advice.
        """
        
        return prompt
    }
    
    // MARK: - AI Response Generation
    
    private func getAIResponse(prompt: String, context: AIAgentContext) async throws -> String {
        return try await deepSeekService.sendMessage(prompt)
    }
    
    // MARK: - Memory Processing
    
    private func processAndStoreMemories(
        request: AIAgentRequest,
        response: String,
        context: AIAgentContext
    ) async throws -> Bool {
        var memoryUpdated = false
        
        // Store user query as preference/behavior memory
        if shouldStoreAsMemory(query: request.query) {
            try await memoryService.addPreferenceMemory(
                userId: request.userId,
                preference: request.query,
                type: "user_query"
            )
            memoryUpdated = true
        }
        
        // Store AI response insights
        if let insights = extractInsights(from: response) {
            try await memoryService.addEducationalMemory(
                userId: request.userId,
                topic: insights.topic,
                understanding: insights.understanding,
                concepts: insights.concepts
            )
            memoryUpdated = true
        }
        
        // Update risk profile if relevant
        if shouldUpdateRiskProfile(query: request.query, response: response) {
            if let profile = context.userProfile {
                try await memoryService.addRiskProfileMemory(
                    userId: request.userId,
                    riskProfile: profile
                )
                memoryUpdated = true
            }
        }
        
        return memoryUpdated
    }
    
    // MARK: - Helper Methods
    
    private func shouldStoreAsMemory(query: String) -> Bool {
        let memoryKeywords = [
            "prefer", "like", "want", "need", "goal", "plan",
            "budget", "save", "invest", "spend", "debt"
        ]
        
        let lowercasedQuery = query.lowercased()
        return memoryKeywords.contains { lowercasedQuery.contains($0) }
    }
    
    private func extractInsights(from response: String) -> (topic: String, understanding: String, concepts: [String])? {
        // Simple extraction logic - in production, this would be more sophisticated
        if response.lowercased().contains("budget") {
            return ("budgeting", "intermediate", ["expense tracking", "savings goals", "financial planning"])
        } else if response.lowercased().contains("invest") {
            return ("investing", "beginner", ["risk assessment", "diversification", "long-term growth"])
        } else if response.lowercased().contains("debt") {
            return ("debt management", "intermediate", ["debt consolidation", "payment strategies", "credit improvement"])
        }
        
        return nil
    }
    
    private func shouldUpdateRiskProfile(query: String, response: String) -> Bool {
        let riskKeywords = ["risk", "conservative", "aggressive", "volatility", "savings"]
        let combined = (query + " " + response).lowercased()
        return riskKeywords.contains { combined.contains($0) }
    }
    
    private func generateFollowUpQuestions(
        query: String,
        response: String,
        context: AIAgentContext
    ) -> [String] {
        var questions: [String] = []
        
        // Generate contextual follow-up questions
        if query.lowercased().contains("budget") {
            questions.append("Would you like help setting up a monthly budget tracker?")
            questions.append("Do you need assistance categorizing your expenses?")
        } else if query.lowercased().contains("savings") {
            questions.append("Would you like help setting up a savings plan?")
            questions.append("Are you interested in learning about savings strategies?")
        } else if query.lowercased().contains("debt") {
            questions.append("Do you need help creating a debt repayment plan?")
            questions.append("Would you like to explore debt consolidation options?")
        } else {
            questions.append("Is there anything specific about your financial situation you'd like to discuss?")
            questions.append("Would you like help setting financial goals?")
        }
        
        return questions
    }
    
    private func calculateConfidence(response: String, context: AIAgentContext) -> Double {
        var confidence = 0.7 // Base confidence
        
        // Increase confidence based on context availability
        if context.userProfile != nil { confidence += 0.1 }
        if context.recentTransactions != nil && !context.recentTransactions!.isEmpty { confidence += 0.1 }
        if context.riskAssessment != nil { confidence += 0.1 }
        
        // Decrease confidence for vague responses
        if response.count < 100 { confidence -= 0.2 }
        if response.lowercased().contains("i'm not sure") { confidence -= 0.3 }
        
        return max(0.0, min(1.0, confidence))
    }
    
    private func extractSources(response: String) -> [String] {
        // Simple source extraction - in production, this would be more sophisticated
        var sources: [String] = ["Buffr AI Knowledge Base"]
        
        if response.lowercased().contains("namra") {
            sources.append("NAMRA Tax Guidelines")
        }
        if response.lowercased().contains("bank") {
            sources.append("Namibian Banking Regulations")
        }
        if response.lowercased().contains("interest") {
            sources.append("Bank of Namibia Interest Rates")
        }
        
        return sources
    }
    
    private func extractRecommendations(response: String) -> [String] {
        // Simple recommendation extraction
        var recommendations: [String] = []
        
        let lines = response.components(separatedBy: .newlines)
        for line in lines {
            if line.contains("recommend") || line.contains("suggest") || line.contains("consider") {
                recommendations.append(line.trimmingCharacters(in: .whitespacesAndNewlines))
            }
        }
        
        return recommendations.isEmpty ? ["Review your financial goals regularly"] : recommendations
    }
    
    private func generateSessionId() -> String {
        return UUID().uuidString
    }
    
    // MARK: - Risk Assessment Helpers
    
    private func calculateRiskScore(profile: UserFinancialProfile) -> Double {
        var score = 5.0 // Base score
        
        switch profile.riskTolerance {
        case .low: score = 3.0
        case .medium: score = 5.0
        case .high: score = 7.0
        }
        
        // Investment experience removed for liability reasons
        
        if profile.informalTrader {
            score += 0.5 // Merchants often have higher risk tolerance
        }
        
        return max(1.0, min(10.0, score))
    }
    
    private func identifyRiskFactors(profile: UserFinancialProfile) -> [String] {
        var factors: [String] = []
        
        if profile.employmentStatus == .unemployed {
            factors.append("Unemployment risk")
        }
        
        if profile.informalTrader {
            factors.append("Merchant sector volatility")
        }
        
        // Investment experience factors removed for liability reasons
        
        if profile.debtLevel == .high {
            factors.append("High debt burden")
        }
        
        return factors.isEmpty ? ["Standard financial risks"] : factors
    }
    
    private func generateRiskRecommendations(profile: UserFinancialProfile, score: Double) -> [String] {
        var recommendations: [String] = []
        
        if score < 4.0 {
            recommendations.append("Focus on building emergency fund")
            recommendations.append("Consider conservative savings options")
        } else if score > 7.0 {
            recommendations.append("Consider diversified savings approach")
            recommendations.append("Explore higher-yield savings options")
        } else {
            recommendations.append("Maintain balanced approach to savings")
            recommendations.append("Consider gradual savings increase")
        }
        
        if profile.informalTrader {
            recommendations.append("Consider formal banking relationships")
            recommendations.append("Explore microfinance options")
        }
        
        return recommendations
    }
    
    // MARK: - Public Interface Methods
    
    func getFinancialAdvice(userId: String, query: String) async throws -> AIAgentResponse {
        let request = AIAgentRequest(
            query: query,
            userId: userId,
            sessionId: nil,
            context: nil,
            includeMemory: true
        )
        
        return try await processQuery(request)
    }
    
    func getPersonalizedRecommendations(userId: String) async throws -> [String] {
        let context = try await gatherContext(for: AIAgentRequest(
            query: "personalized recommendations",
            userId: userId,
            sessionId: nil,
            context: nil,
            includeMemory: true
        ))
        
        var recommendations: [String] = []
        
        if let profile = context.userProfile {
            if profile.financialGoals.isEmpty {
                recommendations.append("Set specific financial goals")
            }
            
            if profile.savingsRate < 0.1 {
                recommendations.append("Increase savings rate to at least 10%")
            }
            
            if profile.informalTrader {
                recommendations.append("Consider formal banking for better rates")
            }
            
            // Investment education removed for liability reasons
        }
        
        return recommendations.isEmpty ? ["Review your financial plan regularly"] : recommendations
    }
    
    func analyzeSpendingPatterns(userId: String) async throws -> String {
        let transactions = try await getRecentTransactions(userId: userId)
        
        if transactions.isEmpty {
            return "No recent transactions found for analysis."
        }
        
        let totalSpent = transactions.reduce(0) { $0 + ($1.amount ?? 0) }
        let averageTransaction = totalSpent / Double(transactions.count)
        
        let categories = Dictionary(grouping: transactions) { $0.category ?? "Unknown" }
        let topCategory = categories.max { $0.value.count < $1.value.count }?.key ?? "Unknown"
        
        return """
        **Spending Analysis:**
        - Total spent: N$\(String(format: "%.2f", totalSpent))
        - Average transaction: N$\(String(format: "%.2f", averageTransaction))
        - Most frequent category: \(topCategory)
        - Number of transactions: \(transactions.count)
        
        **Recommendations:**
        - Consider setting a monthly spending limit
        - Track expenses by category for better budgeting
        - Review large transactions for optimization opportunities
        """
    }
}
