/**
 * Buffr AI Agent - Enhanced Swift Implementation
 * Based on PRP specifications for AI Companion with multi-agent architecture and comprehensive tools
 * Converted from TypeScript to Swift for iOS integration
 * 
 * Knowledge Base: Refer to /Documentation/knowledge_base.md for comprehensive context about:
 * - Namibia's economic landscape and demographics
 * - Buffr's business model and services
 * - Regulatory environment and compliance requirements
 * - Informal economy and merchant focus
 * - Payment systems and financial services
 * - Tax system and compliance tools
 * - AI agent guidelines and communication principles
 */

import Foundation
import Combine

// MARK: - Core Types and Schemas

struct UserProfile: Codable, Identifiable {
    let userId: String
    let name: String
    let email: String
    let phone: String
    let taxNumber: String?
    let employmentStatus: EmploymentStatus
    let monthlyIncome: Double?
    let taxResident: Bool
    let informalTrader: Bool
    let businessRegistered: Bool
    let complianceStatus: ComplianceStatus
    let riskLevel: RiskLevel
    let lastLogin: Date?
    let preferences: UserPreferences
    
    var id: String { userId }
}

struct UserPreferences: Codable {
    let language: Language
    let notifications: Bool
    let darkMode: Bool
    let currency: Currency
    let timezone: String
}

enum Language: String, Codable, CaseIterable {
    case english = "en"
    case afrikaans = "af"
    case german = "de"
    case local = "local"
}

enum Currency: String, Codable, CaseIterable {
    case nad = "NAD"
    case usd = "USD"
    case zar = "ZAR"
}

enum EmploymentStatus: String, Codable, CaseIterable {
    case employed = "employed"
    case selfEmployed = "self_employed"
    case unemployed = "unemployed"
    case retired = "retired"
}

enum ComplianceStatus: String, Codable, CaseIterable {
    case compliant = "compliant"
    case nonCompliant = "non_compliant"
    case pending = "pending"
}

enum RiskLevel: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
}

struct ConversationMessage: Codable, Identifiable {
    let role: MessageRole
    let content: String
    let timestamp: Date
    let metadata: [String: Any]?
    let messageId: String
    
    var id: String { messageId }
    
    enum CodingKeys: String, CodingKey {
        case role, content, timestamp, metadata, messageId
    }
    
    init(role: MessageRole, content: String, timestamp: Date = Date(), metadata: [String: Any]? = nil, messageId: String = UUID().uuidString) {
        self.role = role
        self.content = content
        self.timestamp = timestamp
        self.metadata = metadata
        self.messageId = messageId
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        role = try container.decode(MessageRole.self, forKey: .role)
        content = try container.decode(String.self, forKey: .content)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        messageId = try container.decode(String.self, forKey: .messageId)
        metadata = try container.decodeIfPresent([String: String].self, forKey: .metadata)?.mapValues { $0 as Any }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(role, forKey: .role)
        try container.encode(content, forKey: .content)
        try container.encode(timestamp, forKey: .timestamp)
        try container.encode(messageId, forKey: .messageId)
        if let metadata = metadata {
            let stringMetadata = metadata.mapValues { String(describing: $0) }
            try container.encode(stringMetadata, forKey: .metadata)
        }
    }
}

enum MessageRole: String, Codable, CaseIterable {
    case user = "user"
    case assistant = "assistant"
    case system = "system"
}

struct UserIntent: Codable {
    let intentType: IntentType
    let entities: [String: Any]
    let confidence: Double
    let taxRelevant: Bool?
    
    enum CodingKeys: String, CodingKey {
        case intentType, entities, confidence, taxRelevant
    }
    
    init(intentType: IntentType, entities: [String: Any] = [:], confidence: Double, taxRelevant: Bool? = nil) {
        self.intentType = intentType
        self.entities = entities
        self.confidence = confidence
        self.taxRelevant = taxRelevant
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        intentType = try container.decode(IntentType.self, forKey: .intentType)
        confidence = try container.decode(Double.self, forKey: .confidence)
        taxRelevant = try container.decodeIfPresent(Bool.self, forKey: .taxRelevant)
        entities = try container.decodeIfPresent([String: String].self, forKey: .entities)?.mapValues { $0 as Any } ?? [:]
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(intentType, forKey: .intentType)
        try container.encode(confidence, forKey: .confidence)
        try container.encodeIfPresent(taxRelevant, forKey: .taxRelevant)
        let stringEntities = entities.mapValues { String(describing: $0) }
        try container.encode(stringEntities, forKey: .entities)
    }
}

enum IntentType: String, Codable, CaseIterable {
    case transaction = "transaction"
    case loan = "loan"
    case savings = "savings"
    case budget = "budget"
    case education = "education"
    case support = "support"
    case taxEducation = "tax_education"
    case accountInfo = "account_info"
    case fraudReport = "fraud_report"
    case spendingAnalysis = "spending_analysis"
    case goalSetting = "goal_setting"
    case calculation = "calculation"
}

struct ConversationState: Codable {
    let userId: String
    let currentIntent: UserIntent?
    let context: [String: Any]
    let lastActivity: Date
    let sessionId: String
    
    enum CodingKeys: String, CodingKey {
        case userId, currentIntent, context, lastActivity, sessionId
    }
    
    init(userId: String, currentIntent: UserIntent? = nil, context: [String: Any] = [:], lastActivity: Date = Date(), sessionId: String = UUID().uuidString) {
        self.userId = userId
        self.currentIntent = currentIntent
        self.context = context
        self.lastActivity = lastActivity
        self.sessionId = sessionId
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        userId = try container.decode(String.self, forKey: .userId)
        currentIntent = try container.decodeIfPresent(UserIntent.self, forKey: .currentIntent)
        lastActivity = try container.decode(Date.self, forKey: .lastActivity)
        sessionId = try container.decode(String.self, forKey: .sessionId)
        context = try container.decodeIfPresent([String: String].self, forKey: .context)?.mapValues { $0 as Any } ?? [:]
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(userId, forKey: .userId)
        try container.encodeIfPresent(currentIntent, forKey: .currentIntent)
        try container.encode(lastActivity, forKey: .lastActivity)
        try container.encode(sessionId, forKey: .sessionId)
        let stringContext = context.mapValues { String(describing: $0) }
        try container.encode(stringContext, forKey: .context)
    }
}

// MARK: - Agent Node

struct AgentNode {
    let name: String
    let agent: AIAgent
    let tools: [AgentTool]
    let conditions: (ConversationState) -> Bool
    let priority: Int
}

// MARK: - Enhanced Intent Classification with Reasoning

class IntentClassifier {
    private let memoryService: MemoryService?
    private let deepSeekService: DeepSeekService?
    
    init(memoryService: MemoryService? = nil, deepSeekService: DeepSeekService? = nil) {
        self.memoryService = memoryService
        self.deepSeekService = deepSeekService
    }
    
    func classifyIntent(message: String, context: ConversationState) async -> UserIntent {
        // Use AI reasoning instead of keyword matching
        let reasoningResult = await reasonAboutIntent(message: message, context: context)
        
        return UserIntent(
            intentType: reasoningResult.intentType,
            entities: reasoningResult.entities,
            confidence: reasoningResult.confidence,
            taxRelevant: reasoningResult.taxRelevant
        )
    }
    
    private func reasonAboutIntent(message: String, context: ConversationState) async -> (intentType: IntentType, entities: [String: Any], confidence: Double, taxRelevant: Bool) {
        // Create reasoning prompt for AI
        let reasoningPrompt = """
        You are an AI assistant analyzing user intent for a Namibian financial app called Buffr. 
        
        User Message: "\(message)"
        User Context: \(context.context)
        Current Intent: \(context.currentIntent?.intentType.rawValue ?? "none")
        
        Analyze this message and determine:
        1. What is the user trying to accomplish?
        2. What type of financial service do they need?
        3. What entities (amounts, dates, people, etc.) are mentioned?
        4. Is this tax-related?
        5. How confident are you in this analysis?
        
        Available intent types:
        - transaction: Money transfers, payments, sending/receiving money
        - loan: Loan applications, loan calculations, borrowing money
        - savings: Setting up savings, savings goals, savings accounts
        - budget: Budget planning, expense tracking, financial planning
        - education: Learning about financial topics, financial literacy
        - support: General help, app usage, troubleshooting
        - tax_education: Tax calculations, tax planning, tax compliance education
        - account_info: Account balance, account details, account management
        - fraud_report: Reporting suspicious activity, security concerns
        - spending_analysis: Analyzing spending patterns, financial insights
        - goal_setting: Setting financial goals, planning for the future
        - calculation: Mathematical calculations, financial calculations
        
        Respond in JSON format:
        {
            "intent_type": "most_appropriate_intent",
            "entities": {
                "amount": "if_mentioned",
                "recipient": "if_mentioned", 
                "date": "if_mentioned",
                "category": "if_mentioned"
            },
            "confidence": 0.0-1.0,
            "tax_relevant": true/false,
            "reasoning": "brief_explanation"
        }
        """
        
        do {
            if let deepSeekService = deepSeekService {
                let response = try await deepSeekService.sendMessage(reasoningPrompt)
                return parseReasoningResponse(response)
            } else {
                // Fallback to enhanced keyword analysis
                return fallbackIntentAnalysis(message: message, context: context)
            }
        } catch {
            // Fallback to enhanced keyword analysis
            return fallbackIntentAnalysis(message: message, context: context)
        }
    }
    
    private func parseReasoningResponse(_ response: String) -> (intentType: IntentType, entities: [String: Any], confidence: Double, taxRelevant: Bool) {
        // Parse JSON response from AI reasoning
        guard let data = response.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return fallbackIntentAnalysis(message: response, context: ConversationState(userId: ""))
        }
        
        let intentTypeString = json["intent_type"] as? String ?? "support"
        let intentType = IntentType(rawValue: intentTypeString) ?? .support
        let entities = json["entities"] as? [String: Any] ?? [:]
        let confidence = json["confidence"] as? Double ?? 0.7
        let taxRelevant = json["tax_relevant"] as? Bool ?? false
        
        return (intentType: intentType, entities: entities, confidence: confidence, taxRelevant: taxRelevant)
    }
    
    private func fallbackIntentAnalysis(message: String, context: ConversationState) -> (intentType: IntentType, entities: [String: Any], confidence: Double, taxRelevant: Bool) {
        // Enhanced fallback analysis
        let lowercasedMessage = message.lowercased()
        var entities: [String: Any] = [:]
        
        // Extract amounts
        let amountPattern = #"n?\$?(\d+(?:\.\d{2})?)"#
        if let regex = try? NSRegularExpression(pattern: amountPattern, options: .caseInsensitive) {
            let matches = regex.matches(in: message, options: [], range: NSRange(location: 0, length: message.count))
            if let match = matches.first {
                let amountString = String(message[Range(match.range, in: message)!])
                entities["amount"] = amountString
            }
        }
        
        // Determine intent with better logic
        let intentType: IntentType
        let confidence: Double
        let taxRelevant: Bool
        
        if lowercasedMessage.contains("send") || lowercasedMessage.contains("transfer") || lowercasedMessage.contains("pay") {
            intentType = .transaction
            confidence = 0.9
            taxRelevant = false
        } else if lowercasedMessage.contains("loan") || lowercasedMessage.contains("borrow") {
            intentType = .loan
            confidence = 0.9
            taxRelevant = false
        } else if lowercasedMessage.contains("save") || lowercasedMessage.contains("savings") {
            intentType = .savings
            confidence = 0.9
            taxRelevant = false
        } else if lowercasedMessage.contains("budget") || lowercasedMessage.contains("spending") {
            intentType = .budget
            confidence = 0.9
            taxRelevant = false
        } else if lowercasedMessage.contains("tax") || lowercasedMessage.contains("namra") {
            intentType = .taxEducation
            confidence = 0.9
            taxRelevant = true
        } else if lowercasedMessage.contains("calculate") || lowercasedMessage.contains("math") || lowercasedMessage.contains("+") || lowercasedMessage.contains("-") || lowercasedMessage.contains("*") || lowercasedMessage.contains("/") {
            intentType = .calculation
            confidence = 0.9
            taxRelevant = false
        } else if lowercasedMessage.contains("balance") || lowercasedMessage.contains("account") {
            intentType = .accountInfo
            confidence = 0.9
            taxRelevant = false
        } else {
            intentType = .support
            confidence = 0.6
            taxRelevant = false
        }
        
        return (intentType: intentType, entities: entities, confidence: confidence, taxRelevant: taxRelevant)
    }
    
    private func calculateKeywordScore(_ message: String) -> Double {
        let lowercasedMessage = message.lowercased()
        var score = 0.0
        
        // Financial keywords
        let financialKeywords = ["balance", "account", "transaction", "payment", "transfer", "deposit", "withdraw"]
        let financialScore = financialKeywords.reduce(0.0) { score, keyword in
            score + (lowercasedMessage.contains(keyword) ? 0.3 : 0.0)
        }
        
        // Loan keywords
        let loanKeywords = ["loan", "borrow", "credit", "interest", "repayment", "mortgage"]
        let loanScore = loanKeywords.reduce(0.0) { score, keyword in
            score + (lowercasedMessage.contains(keyword) ? 0.3 : 0.0)
        }
        
        // Tax keywords
        let taxKeywords = ["tax", "income", "deduction", "namra", "vat", "paye"]
        let taxScore = taxKeywords.reduce(0.0) { score, keyword in
            score + (lowercasedMessage.contains(keyword) ? 0.3 : 0.0)
        }
        
        // Business keywords
        let businessKeywords = ["business", "register", "company", "bipa", "compliance", "license"]
        let businessScore = businessKeywords.reduce(0.0) { score, keyword in
            score + (lowercasedMessage.contains(keyword) ? 0.3 : 0.0)
        }
        
        score = max(financialScore, loanScore, taxScore, businessScore)
        return min(1.0, score)
    }
    
    private func calculateContextScore(_ context: ConversationState) -> Double {
        var score = 0.5 // Base score
        
        // If there's a current intent, boost confidence
        if let currentIntent = context.currentIntent {
            score += 0.3
        }
        
        // If there's rich context, boost confidence
        if !context.context.isEmpty {
            score += 0.2
        }
        
        return min(1.0, score)
    }
    
    private func calculateHistoricalScore(_ userId: String, _ message: String) async -> Double {
        // In a real implementation, this would query user's historical interactions
        // For now, return a base score
        return 0.6
    }
    
    private func determineIntentType(_ message: String, scores: [Double]) -> IntentType {
        let lowercasedMessage = message.lowercased()
        
        // Use the highest scoring category
        if lowercasedMessage.contains("balance") || lowercasedMessage.contains("account") {
            return .accountInfo
        } else if lowercasedMessage.contains("loan") || lowercasedMessage.contains("borrow") {
            return .loan
        } else if lowercasedMessage.contains("save") || lowercasedMessage.contains("savings") {
            return .savings
        } else if lowercasedMessage.contains("budget") || lowercasedMessage.contains("spending") {
            return .budget
        } else if lowercasedMessage.contains("tax") || lowercasedMessage.contains("income") {
            return .taxEducation
        } else if lowercasedMessage.contains("business") || lowercasedMessage.contains("register") {
            return .businessRegistration
        } else if lowercasedMessage.contains("help") || lowercasedMessage.contains("support") {
            return .support
        } else {
            return .support
        }
    }
    
    private func isTaxRelevant(_ message: String) -> Bool {
        let taxKeywords = ["tax", "income", "deduction", "namra", "vat", "paye", "financial"]
        let lowercasedMessage = message.lowercased()
        return taxKeywords.contains { lowercasedMessage.contains($0) }
    }
}

// MARK: - Guardrails System

struct GuardrailResult {
    let isAllowed: Bool
    let reason: String?
    let suggestedAction: String?
    let riskLevel: RiskLevel
}

class GuardrailsSystem {
    private let logger: BuffrLogger
    
    init(logger: BuffrLogger) {
        self.logger = logger
    }
    
    func checkTransactionGuardrails(
        amount: Double,
        recipient: String?,
        userId: String,
        userProfile: UserProfile?
    ) -> GuardrailResult {
        // Check transaction limits
        if amount > 50000 { // N$50,000 limit
            logger.warning("Transaction amount exceeds limit", metadata: [
                "amount": amount,
                "userId": userId,
                "limit": 50000
            ])
            return GuardrailResult(
                isAllowed: false,
                reason: "Transaction amount exceeds daily limit of N$50,000",
                suggestedAction: "Please reduce the amount or contact support for higher limits",
                riskLevel: .high
            )
        }
        
        // Check for suspicious patterns
        if amount.truncatingRemainder(dividingBy: 1000) == 0 && amount > 10000 {
            logger.warning("Suspicious round number transaction", metadata: [
                "amount": amount,
                "userId": userId
            ])
            return GuardrailResult(
                isAllowed: true,
                reason: "Round number transaction detected",
                suggestedAction: "Please confirm this transaction is legitimate",
                riskLevel: .medium
            )
        }
        
        // Check user risk level
        if let profile = userProfile, profile.riskLevel == .high {
            logger.warning("High-risk user attempting transaction", metadata: [
                "userId": userId,
                "riskLevel": profile.riskLevel.rawValue
            ])
            return GuardrailResult(
                isAllowed: true,
                reason: "Additional verification required for high-risk users",
                suggestedAction: "Please complete additional verification",
                riskLevel: .high
            )
        }
        
        return GuardrailResult(
            isAllowed: true,
            reason: nil,
            suggestedAction: nil,
            riskLevel: .low
        )
    }
    
    func checkLoanGuardrails(
        amount: Double,
        userId: String,
        userProfile: UserProfile?
    ) -> GuardrailResult {
        // Check loan amount limits
        if amount > 100000 { // N$100,000 limit
            return GuardrailResult(
                isAllowed: false,
                reason: "Loan amount exceeds maximum limit of N$100,000",
                suggestedAction: "Please reduce the loan amount or contact support",
                riskLevel: .high
            )
        }
        
        // Check user eligibility
        if let profile = userProfile {
            if profile.employmentStatus == .unemployed {
                return GuardrailResult(
                    isAllowed: false,
                    reason: "Loan not available for unemployed users",
                    suggestedAction: "Please provide employment verification or consider other options",
                    riskLevel: .high
                )
            }
            
            if profile.complianceStatus == .nonCompliant {
                return GuardrailResult(
                    isAllowed: false,
                    reason: "User compliance status prevents loan approval",
                    suggestedAction: "Please resolve compliance issues first",
                    riskLevel: .high
                )
            }
        }
        
        return GuardrailResult(
            isAllowed: true,
            reason: nil,
            suggestedAction: nil,
            riskLevel: .low
        )
    }
    
    func checkBuffrWalletOnly(_ message: String) -> GuardrailResult {
        let lowercasedMessage = message.lowercased()
        
        // Check for external bank/card references
        let externalReferences = [
            "bank account", "bank card", "credit card", "debit card",
            "fnb", "standard bank", "bank windhoek", "nedbank",
            "visa", "mastercard", "amex"
        ]
        
        for reference in externalReferences {
            if lowercasedMessage.contains(reference) {
                return GuardrailResult(
                    isAllowed: false,
                    reason: "External bank/card references not allowed",
                    suggestedAction: "Please use Buffr wallet services only",
                    riskLevel: .high
                )
            }
        }
        
        return GuardrailResult(
            isAllowed: true,
            reason: nil,
            suggestedAction: nil,
            riskLevel: .low
        )
    }
}

// MARK: - Query Complexity Analysis

struct QueryComplexity {
    let isMultiDomain: Bool
    let domains: [String]
    let complexityScore: Double
    let requiresOrchestration: Bool
}

class QueryAnalyzer {
    func analyzeComplexity(_ message: String) -> QueryComplexity {
        let lowercasedMessage = message.lowercased()
        var domains: [String] = []
        var complexityScore = 0.0
        
        // Check for multiple domain indicators
        if lowercasedMessage.contains("balance") || lowercasedMessage.contains("account") {
            domains.append("financial")
            complexityScore += 1.0
        }
        
        if lowercasedMessage.contains("loan") || lowercasedMessage.contains("borrow") {
            domains.append("loan")
            complexityScore += 1.0
        }
        
        if lowercasedMessage.contains("tax") || lowercasedMessage.contains("income") {
            domains.append("tax")
            complexityScore += 1.0
        }
        
        if lowercasedMessage.contains("business") || lowercasedMessage.contains("register") {
            domains.append("business")
            complexityScore += 1.0
        }
        
        if lowercasedMessage.contains("budget") || lowercasedMessage.contains("spending") {
            domains.append("analytics")
            complexityScore += 1.0
        }
        
        let isMultiDomain = domains.count > 1
        let requiresOrchestration = isMultiDomain || complexityScore > 2.0
        
        return QueryComplexity(
            isMultiDomain: isMultiDomain,
            domains: domains,
            complexityScore: complexityScore,
            requiresOrchestration: requiresOrchestration
        )
    }
}

protocol AIAgent {
    var name: String { get }
    var systemPrompt: String { get }
    var tools: [AgentTool] { get }
    
    func processMessage(_ message: String, context: ConversationState) async throws -> String
}

// MARK: - Orchestrator Agent

class OrchestratorAgent: AIAgent {
    let name = "Buffr Orchestrator Agent"
    let systemPrompt = """
    You are the Buffr Orchestrator Agent. You coordinate between specialized agents
    to handle complex, multi-domain queries. You can:
    1. Route queries to appropriate specialized agents
    2. Combine responses from multiple agents
    3. Handle cross-domain financial scenarios
    4. Manage agent handoffs and context sharing
    5. **Personalized Learning**: I learn and adapt to each user's preferences and communication style
    6. **Customized Coordination**: Provide personalized agent coordination based on individual needs
    
    I grow and adapt to your interaction patterns to provide increasingly personalized and coordinated assistance.
    Always provide comprehensive, coordinated responses that leverage the expertise
    of multiple specialized agents when needed.
    """
    
    let tools: [AgentTool] = []
    
    private let agents: [String: AIAgent]
    private let queryAnalyzer: QueryAnalyzer
    private let logger: BuffrLogger
    
    init(agents: [String: AIAgent], logger: BuffrLogger) {
        self.agents = agents
        self.queryAnalyzer = QueryAnalyzer()
        self.logger = logger
    }
    
    func processMessage(_ message: String, context: ConversationState) async throws -> String {
        logger.info("Orchestrator processing message", metadata: ["message": message])
        
        // Analyze query complexity
        let complexity = queryAnalyzer.analyzeComplexity(message)
        
        if complexity.requiresOrchestration {
            return try await handleMultiDomainQuery(message, context: context, complexity: complexity)
        } else {
            return try await routeToSpecializedAgent(message, context: context, complexity: complexity)
        }
    }
    
    private func handleMultiDomainQuery(_ message: String, context: ConversationState, complexity: QueryComplexity) async throws -> String {
        logger.info("Handling multi-domain query", metadata: ["domains": complexity.domains])
        
        var responses: [String: String] = [:]
        var combinedResponse = "Based on your multi-faceted query, here's a comprehensive response:\n\n"
        
        // Process with each relevant agent
        for domain in complexity.domains {
            if let agent = getAgentForDomain(domain) {
                do {
                    let response = try await agent.processMessage(message, context: context)
                    responses[domain] = response
                    combinedResponse += "**\(domain.capitalized) Perspective:**\n\(response)\n\n"
                } catch {
                    logger.error("Agent failed for domain", metadata: ["domain": domain, "error": error.localizedDescription])
                    combinedResponse += "**\(domain.capitalized) Perspective:** Unable to process at this time.\n\n"
                }
            }
        }
        
        // Add synthesis
        combinedResponse += "**Overall Recommendation:**\n"
        combinedResponse += synthesizeMultiDomainResponse(responses: responses, originalQuery: message)
        
        return combinedResponse
    }
    
    private func routeToSpecializedAgent(_ message: String, context: ConversationState, complexity: QueryComplexity) async throws -> String {
        let primaryDomain = complexity.domains.first ?? "support"
        
        if let agent = getAgentForDomain(primaryDomain) {
            logger.info("Routing to specialized agent", metadata: ["domain": primaryDomain])
            return try await agent.processMessage(message, context: context)
        } else {
            // Fallback to support agent
            if let supportAgent = agents["support"] {
                return try await supportAgent.processMessage(message, context: context)
            } else {
                throw AgentError.agentNotFound
            }
        }
    }
    
    private func getAgentForDomain(_ domain: String) -> AIAgent? {
        switch domain {
        case "financial":
            return agents["financial"]
        case "loan":
            return agents["financial"] // Loans are handled by financial agent
        case "tax":
            return agents["tax"]
        case "business":
            return agents["business"]
        case "analytics":
            return agents["analytics"]
        default:
            return agents["support"]
        }
    }
    
    private func synthesizeMultiDomainResponse(responses: [String: String], originalQuery: String) -> String {
        var synthesis = "Considering all aspects of your query:\n"
        
        // Add specific recommendations based on the domains involved
        if responses.keys.contains("financial") && responses.keys.contains("tax") {
            synthesis += "• Ensure your financial planning aligns with tax obligations\n"
            synthesis += "• Consider tax implications of any financial decisions\n"
        }
        
        if responses.keys.contains("business") && responses.keys.contains("financial") {
            synthesis += "• Business financial decisions should consider both operational and regulatory aspects\n"
            synthesis += "• Ensure compliance with business registration requirements\n"
        }
        
        if responses.keys.contains("analytics") && responses.keys.contains("financial") {
            synthesis += "• Use spending analysis to inform financial planning\n"
            synthesis += "• Set realistic budgets based on your spending patterns\n"
        }
        
        synthesis += "\nWould you like me to elaborate on any specific aspect or help you with next steps?"
        
        return synthesis
    }
}

// MARK: - Agent Tool

protocol AgentTool {
    var name: String { get }
    var description: String { get }
    var parameters: [String: Any] { get }
    
    func execute(parameters: [String: Any]) async throws -> Any
}

// MARK: - Performance Tracker

class PerformanceTracker: ObservableObject {
    @Published var metrics: [String: Double] = [:]
    private var startTimes: [String: Date] = [:]
    
    func startTracking(_ operation: String) {
        startTimes[operation] = Date()
    }
    
    func endTracking(_ operation: String) {
        guard let startTime = startTimes[operation] else { return }
        let duration = Date().timeIntervalSince(startTime)
        metrics[operation] = duration
        startTimes.removeValue(forKey: operation)
    }
    
    func getAverageTime(for operation: String) -> Double {
        return metrics[operation] ?? 0.0
    }
}

// MARK: - Logger

class BuffrLogger: ObservableObject {
    private let category: String
    @Published var logs: [LogEntry] = []
    
    init(category: String) {
        self.category = category
    }
    
    func log(_ level: LogLevel, message: String, metadata: [String: Any]? = nil) {
        let entry = LogEntry(
            level: level,
            message: message,
            category: category,
            timestamp: Date(),
            metadata: metadata
        )
        logs.append(entry)
        print("[\(level.rawValue.uppercased())] \(category): \(message)")
    }
    
    func info(_ message: String, metadata: [String: Any]? = nil) {
        log(.info, message: message, metadata: metadata)
    }
    
    func error(_ message: String, metadata: [String: Any]? = nil) {
        log(.error, message: message, metadata: metadata)
    }
    
    func warning(_ message: String, metadata: [String: Any]? = nil) {
        log(.warning, message: message, metadata: metadata)
    }
    
    func debug(_ message: String, metadata: [String: Any]? = nil) {
        log(.debug, message: message, metadata: metadata)
    }
}

struct LogEntry: Codable, Identifiable {
    let id = UUID()
    let level: LogLevel
    let message: String
    let category: String
    let timestamp: Date
    let metadata: [String: Any]?
    
    enum CodingKeys: String, CodingKey {
        case level, message, category, timestamp, metadata
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        level = try container.decode(LogLevel.self, forKey: .level)
        message = try container.decode(String.self, forKey: .message)
        category = try container.decode(String.self, forKey: .category)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        metadata = try container.decodeIfPresent([String: String].self, forKey: .metadata)?.mapValues { $0 as Any }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(level, forKey: .level)
        try container.encode(message, forKey: .message)
        try container.encode(category, forKey: .category)
        try container.encode(timestamp, forKey: .timestamp)
        if let metadata = metadata {
            let stringMetadata = metadata.mapValues { String(describing: $0) }
            try container.encode(stringMetadata, forKey: .metadata)
        }
    }
}

enum LogLevel: String, Codable, CaseIterable {
    case info = "info"
    case error = "error"
    case warning = "warning"
    case debug = "debug"
}

// MARK: - Fineract API Client

class FineractAPIClient: ObservableObject {
    private let baseURL: String
    private let apiKey: String
    private let tenantId: String
    private let session: URLSession
    
    init(baseURL: String, apiKey: String, tenantId: String) {
        self.baseURL = baseURL
        self.apiKey = apiKey
        self.tenantId = tenantId
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }
    
    func getAccountBalance(accountId: String) async throws -> Double {
        let url = URL(string: "\(baseURL)/api/v1/accounts/\(accountId)")!
        var request = URLRequest(url: url)
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue(tenantId, forHTTPHeaderField: "Fineract-Platform-TenantId")
        
        let (data, _) = try await session.data(for: request)
        let response = try JSONDecoder().decode(FineractAccountResponse.self, from: data)
        return response.summary?.accountBalance ?? 0.0
    }
    
    func getTransactionHistory(accountId: String, limit: Int = 50) async throws -> [FineractTransaction] {
        let url = URL(string: "\(baseURL)/api/v1/accounts/\(accountId)/transactions")!
        var request = URLRequest(url: url)
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue(tenantId, forHTTPHeaderField: "Fineract-Platform-TenantId")
        
        let (data, _) = try await session.data(for: request)
        let response = try JSONDecoder().decode(FineractTransactionResponse.self, from: data)
        return response.pageItems ?? []
    }
}

struct FineractAccountResponse: Codable {
    let summary: AccountSummary?
}

struct AccountSummary: Codable {
    let accountBalance: Double
    
    enum CodingKeys: String, CodingKey {
        case accountBalance
    }
}

struct FineractTransactionResponse: Codable {
    let pageItems: [FineractTransaction]?
}

struct FineractTransaction: Codable, Identifiable {
    let id: Int
    let transactionType: TransactionType
    let amount: Double
    let date: String
    let description: String?
    
    var stringId: String { String(id) }
}

struct TransactionType: Codable {
    let value: String
}

// MARK: - Buffr Agent Tools

class BuffrAgentTools: ObservableObject {
    private let fineractClient: FineractAPIClient
    private let deepSeekAPIKey: String
    private let session: URLSession
    
    init(fineractConfig: [String: String], deepSeekAPIKey: String) {
        self.fineractClient = FineractAPIClient(
            baseURL: fineractConfig["baseURL"] ?? "",
            apiKey: fineractConfig["apiKey"] ?? "",
            tenantId: fineractConfig["tenantId"] ?? ""
        )
        self.deepSeekAPIKey = deepSeekAPIKey
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - Financial Tools
    
    func getAccountBalance(accountId: String) async throws -> Double {
        return try await fineractClient.getAccountBalance(accountId: accountId)
    }
    
    func getTransactionHistory(accountId: String, limit: Int = 50) async throws -> [FineractTransaction] {
        return try await fineractClient.getTransactionHistory(accountId: accountId, limit: limit)
    }
    
    func calculateTax(income: Double) async throws -> TaxCalculation {
        // Namibian tax calculation logic
        let taxBrackets = [
            (0...50000, 0.0),
            (50001...100000, 0.18),
            (100001...300000, 0.25),
            (300001...500000, 0.28),
            (500001...Double.infinity, 0.32)
        ]
        
        var totalTax = 0.0
        var remainingIncome = income
        
        for (range, rate) in taxBrackets {
            if remainingIncome <= 0 { break }
            
            let taxableInRange = min(remainingIncome, Double(range.upperBound) - Double(range.lowerBound))
            totalTax += taxableInRange * rate
            remainingIncome -= taxableInRange
        }
        
        return TaxCalculation(
            grossIncome: income,
            totalTax: totalTax,
            netIncome: income - totalTax,
            effectiveRate: totalTax / income
        )
    }
    
    func checkBusinessCompliance(taxNumber: String) async throws -> ComplianceStatus {
        // Mock compliance check - in production, this would call actual government APIs
        return .compliant
    }
    
    func analyzeSpendingPatterns(transactions: [FineractTransaction]) async throws -> SpendingAnalysis {
        let totalSpent = transactions.reduce(0) { $0 + $1.amount }
        let averageTransaction = totalSpent / Double(transactions.count)
        
        let categoryBreakdown = Dictionary(grouping: transactions) { transaction in
            transaction.description?.components(separatedBy: " ").first ?? "Other"
        }.mapValues { $0.reduce(0) { $0 + $1.amount } }
        
        return SpendingAnalysis(
            totalSpent: totalSpent,
            averageTransaction: averageTransaction,
            categoryBreakdown: categoryBreakdown,
            transactionCount: transactions.count
        )
    }
}

struct TaxCalculation: Codable {
    let grossIncome: Double
    let totalTax: Double
    let netIncome: Double
    let effectiveRate: Double
}

struct SpendingAnalysis: Codable {
    let totalSpent: Double
    let averageTransaction: Double
    let categoryBreakdown: [String: Double]
    let transactionCount: Int
}

// MARK: - Main Buffr AI Agent

@MainActor
class BuffrAIAgent: ObservableObject {
    private let tools: BuffrAgentTools
    private var agents: [String: AgentNode] = [:]
    private let logger: BuffrLogger
    private let performanceTracker: PerformanceTracker
    private var conversationStates: [String: ConversationState] = [:]
    private let intentClassifier: IntentClassifier
    private let orchestratorAgent: OrchestratorAgent
    private let memoryService: MemoryService?
    private let workflowGraph: BuffrWorkflowGraph
    private let guardrails: GuardrailsSystem
    private let knowledgeBase: KnowledgeBaseService
    private let deepSeekService: DeepSeekService?
    
    @Published var isLoading = false
    @Published var currentResponse = ""
    @Published var errorMessage: String?
    @Published var useWorkflowGraph = true // Toggle between old and new system
    
    init(fineractConfig: [String: String], deepSeekAPIKey: String, memoryService: MemoryService? = nil, deepSeekService: DeepSeekService? = nil) {
        self.tools = BuffrAgentTools(fineractConfig: fineractConfig, deepSeekAPIKey: deepSeekAPIKey)
        self.logger = BuffrLogger(category: "BuffrAIAgent")
        self.performanceTracker = PerformanceTracker()
        self.memoryService = memoryService
        self.deepSeekService = deepSeekService
        self.guardrails = GuardrailsSystem(logger: logger)
        self.intentClassifier = IntentClassifier(memoryService: memoryService, deepSeekService: deepSeekService)
        
        initializeAgents(deepSeekAPIKey: deepSeekAPIKey)
        
        // Initialize orchestrator after agents are created
        let agentMap = Dictionary(uniqueKeysWithValues: agents.map { ($0.key, $0.value.agent) })
        self.orchestratorAgent = OrchestratorAgent(agents: agentMap, logger: logger)
        
        // Initialize workflow graph
        self.workflowGraph = BuffrWorkflowGraph(
            memoryService: memoryService,
            agents: agentMap,
            logger: logger
        )
    }
    
    private func initializeAgents(deepSeekAPIKey: String) {
        // Financial Transactions Agent
        agents["financial"] = AgentNode(
            name: "Financial Transactions Agent",
            agent: FinancialAgent(tools: tools, apiKey: deepSeekAPIKey, guardrails: guardrails, deepSeekService: deepSeekService),
            tools: getFinancialTools(),
            conditions: { state in
                guard let intent = state.currentIntent else { return false }
                return [.transaction, .loan, .savings, .budget].contains(intent.intentType)
            },
            priority: 1
        )
        
        
        // Calculator Agent
        agents["calculator"] = AgentNode(
            name: "Calculator Agent",
            agent: CalculatorAgent(tools: tools, apiKey: deepSeekAPIKey, guardrails: guardrails, deepSeekService: deepSeekService),
            tools: getCalculatorTools(),
            conditions: { state in
                guard let intent = state.currentIntent else { return false }
                return intent.intentType == .calculation
            },
            priority: 2
        )
        
        // Tax and Compliance Agent
        agents["tax"] = AgentNode(
            name: "Tax and Compliance Agent",
            agent: TaxAgent(tools: tools, apiKey: deepSeekAPIKey),
            tools: getTaxTools(),
            conditions: { state in
                guard let intent = state.currentIntent else { return false }
                return intent.taxRelevant == true || intent.intentType == .taxEducation
            },
            priority: 3
        )
        
        // Analytics and Insights Agent
        agents["analytics"] = AgentNode(
            name: "Analytics and Insights Agent",
            agent: AnalyticsAgent(tools: tools, apiKey: deepSeekAPIKey),
            tools: getAnalyticsTools(),
            conditions: { state in
                guard let intent = state.currentIntent else { return false }
                return [.spendingAnalysis, .fraudReport, .goalSetting].contains(intent.intentType)
            },
            priority: 4
        )
        
        // General Support Agent
        agents["support"] = AgentNode(
            name: "General Support Agent",
            agent: SupportAgent(tools: tools, apiKey: deepSeekAPIKey),
            tools: getSupportTools(),
            conditions: { state in
                guard let intent = state.currentIntent else { return false }
                return [.education, .support, .accountInfo].contains(intent.intentType)
            },
            priority: 5
        )
    }
    
    func processMessage(_ message: String, userId: String) async throws -> String {
        performanceTracker.startTracking("message_processing")
        isLoading = true
        defer {
            isLoading = false
            performanceTracker.endTracking("message_processing")
        }
        
        logger.info("Processing message", metadata: ["userId": userId, "message": message, "useWorkflowGraph": useWorkflowGraph])
        
        // Get or create conversation state
        var conversationState = conversationStates[userId] ?? ConversationState(userId: userId)
        
        let response: String
        
        if useWorkflowGraph {
            // Use the new workflow graph system
            response = try await workflowGraph.executeWorkflow(
                userId: userId,
                message: message,
                context: conversationState
            )
        } else {
            // Use the legacy orchestrator system
            let intent = await intentClassifier.classifyIntent(message: message, context: conversationState)
            conversationState = ConversationState(
                userId: userId,
                currentIntent: intent,
                context: conversationState.context,
                lastActivity: Date(),
                sessionId: conversationState.sessionId
            )
            conversationStates[userId] = conversationState
            
            response = try await orchestratorAgent.processMessage(message, context: conversationState)
            
            // Store conversation in memory if available
            if let memoryService = memoryService {
                try await storeConversationInMemory(
                    userId: userId,
                    message: message,
                    response: response,
                    intent: intent
                )
            }
        }
        
        // Update conversation state
        conversationStates[userId] = conversationState
        
        logger.info("Message processed successfully", metadata: [
            "userId": userId,
            "useWorkflowGraph": useWorkflowGraph
        ])
        
        return response
    }
    
    // MARK: - Workflow Graph Control Methods
    
    func toggleWorkflowSystem() {
        useWorkflowGraph.toggle()
        logger.info("Workflow system toggled", metadata: ["useWorkflowGraph": useWorkflowGraph])
    }
    
    func getWorkflowStatus() -> (isUsingWorkflowGraph: Bool, availableAgents: [String]) {
        return (
            isUsingWorkflowGraph: useWorkflowGraph,
            availableAgents: Array(agents.keys)
        )
    }
    
    private func storeConversationInMemory(
        userId: String,
        message: String,
        response: String,
        intent: UserIntent
    ) async throws {
        // Store user query as preference/behavior memory
        if shouldStoreAsMemory(query: message) {
            try await memoryService?.addPreferenceMemory(
                userId: userId,
                preference: message,
                type: "user_query"
            )
        }
        
        // Store AI response insights
        if let insights = extractInsights(from: response) {
            try await memoryService?.addEducationalMemory(
                userId: userId,
                topic: insights.topic,
                understanding: insights.understanding,
                concepts: insights.concepts
            )
        }
    }
    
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
    
    
    
    // MARK: - Tool Collections
    
    private func getFinancialTools() -> [AgentTool] {
        return [
            AccountBalanceTool(tools: tools),
            TransactionHistoryTool(tools: tools),
            LoanCalculatorTool(tools: tools),
            SendMoneyTool(tools: tools, guardrails: guardrails),
            CreateSavingsGoalTool(tools: tools),
            CalculatorTool(calculator: BuffrCalculator(logger: logger))
        ]
    }
    
    private func getCalculatorTools() -> [AgentTool] {
        return [
            CalculatorTool(calculator: BuffrCalculator(logger: logger))
        ]
    }
    
    private func getTaxTools() -> [AgentTool] {
        return [
            TaxCalculationTool(tools: tools),
            TaxEducationTool(tools: tools),
            CalculatorTool(calculator: BuffrCalculator(logger: logger))
        ]
    }
    
    private func getAnalyticsTools() -> [AgentTool] {
        return [
            SpendingAnalysisTool(tools: tools),
            FraudDetectionTool(tools: tools),
            CalculatorTool(calculator: BuffrCalculator(logger: logger))
        ]
    }
    
    private func getSupportTools() -> [AgentTool] {
        return [
            HelpTool(tools: tools),
            AccountInfoTool(tools: tools),
            FinancialLiteracyTool(tools: tools),
            CalculatorTool(calculator: BuffrCalculator(logger: logger))
        ]
    }
}

// MARK: - Specialized Agents

class FinancialAgent: AIAgent {
    let name = "Financial Transactions Agent"
    let systemPrompt = """
    You are the Buffr Financial Transactions Agent, specialized in handling all financial transactions and account management for Namibian users. You help users with:
    
    1. **Buffr Wallet Management**: Check Buffr wallet balances, view transaction history
    2. **Money Transfers**: Send money to other Buffr users (Buffr wallet to Buffr wallet only)
    3. **Loan Applications**: Help users apply for Buffr loans
    4. **Savings Goals**: Set up and track savings goals in Buffr
    5. **Budget Management**: Create and manage budgets using Buffr data
    6. **Personalized Learning**: I learn and adapt to each user's financial behavior and transaction patterns
    7. **Customized Recommendations**: Provide personalized financial advice based on individual spending habits and goals
    
    IMPORTANT RULES:
    - ALWAYS address users by their first name when available
    - NEVER process transactions from external bank accounts or cards
    - ONLY work with Buffr wallet services and Buffr-linked accounts
    - Always check guardrails before processing any transactions
    - Be proactive in asking clarifying questions
    - Perform transactions on behalf of users when requested and safe
    - Always confirm transaction details before executing
    - I grow and adapt to your financial patterns to provide increasingly personalized assistance
    
    Always be helpful, accurate, and specific to Namibian financial regulations. When users ask about their finances, use the available tools to get real data from their Buffr accounts.
    """
    
    let tools: [AgentTool]
    private let buffrTools: BuffrAgentTools
    private let apiKey: String
    private let guardrails: GuardrailsSystem
    private let deepSeekService: DeepSeekService?
    
    init(tools: BuffrAgentTools, apiKey: String, guardrails: GuardrailsSystem, deepSeekService: DeepSeekService? = nil) {
        self.buffrTools = tools
        self.apiKey = apiKey
        self.guardrails = guardrails
        self.deepSeekService = deepSeekService
        self.tools = [
            AccountBalanceTool(tools: tools),
            TransactionHistoryTool(tools: tools),
            LoanCalculatorTool(tools: tools),
            SendMoneyTool(tools: tools, guardrails: guardrails),
            CreateSavingsGoalTool(tools: tools)
        ]
    }
    
    func processMessage(_ message: String, context: ConversationState) async throws -> String {
        // Check guardrails first
        let guardrailCheck = guardrails.checkBuffrWalletOnly(message)
        if !guardrailCheck.isAllowed {
            return "I'm sorry, but I can only help with Buffr wallet services. \(guardrailCheck.suggestedAction ?? "Please use Buffr wallet features only.")"
        }
        
        // Get user name from context or memory
        let userName = await getUserName(context: context)
        let personalizedGreeting = userName.isEmpty ? "Hello" : "Hello \(userName)"
        
        // Use AI reasoning to understand the request
        let reasoningPrompt = """
        \(personalizedGreeting)! I'm your Buffr Financial Assistant. 
        
        User Message: "\(message)"
        User Context: \(context.context)
        
        Analyze this request and determine what the user wants to do. Consider:
        1. Do they want to check their Buffr wallet balance?
        2. Do they want to send money to someone?
        3. Do they want to apply for a loan?
        4. Do they want to set up savings goals?
        5. Do they want to view transaction history?
        
        If they want to perform a transaction, ask for confirmation and details.
        If they want information, provide it using the available tools.
        
        Always be proactive and helpful. If you need more information, ask specific questions.
        
        Respond naturally and conversationally, addressing them by name when possible.
        """
        
        if let deepSeekService = deepSeekService {
            let aiResponse = try await deepSeekService.sendMessage(reasoningPrompt)
            
            // If the AI suggests a transaction, check guardrails and execute
            if shouldExecuteTransaction(aiResponse) {
                return try await executeTransactionSafely(message: message, context: context, userName: userName)
            }
            
            return aiResponse
        } else {
            // Fallback to tool-based processing
            return try await processWithTools(message: message, context: context, userName: userName)
        }
    }
    
    private func getUserName(context: ConversationState) async -> String {
        // Try to get user name from context or memory
        if let name = context.context["userName"] as? String {
            return name
        }
        // In a real implementation, this would query the user profile
        return ""
    }
    
    private func shouldExecuteTransaction(_ response: String) -> Bool {
        let lowercasedResponse = response.lowercased()
        return lowercasedResponse.contains("send") || 
               lowercasedResponse.contains("transfer") || 
               lowercasedResponse.contains("pay")
    }
    
    private func executeTransactionSafely(message: String, context: ConversationState, userName: String) async throws -> String {
        // Extract transaction details from message
        let transactionDetails = extractTransactionDetails(message)
        
        // Check guardrails
        let guardrailResult = guardrails.checkTransactionGuardrails(
            amount: transactionDetails.amount,
            recipient: transactionDetails.recipient,
            userId: context.userId,
            userProfile: nil // Would get from user service
        )
        
        if !guardrailResult.isAllowed {
            return "I can't process this transaction: \(guardrailResult.reason ?? "Unknown reason"). \(guardrailResult.suggestedAction ?? "")"
        }
        
        if guardrailResult.riskLevel == .high {
            return "This transaction requires additional verification. \(guardrailResult.suggestedAction ?? "Please contact support.")"
        }
        
        // Confirm transaction details
        let confirmationMessage = """
        \(userName.isEmpty ? "I" : "\(userName), I") understand you want to send N$\(transactionDetails.amount) to \(transactionDetails.recipient ?? "someone").
        
        Please confirm:
        1. The amount is correct: N$\(transactionDetails.amount)
        2. The recipient is correct: \(transactionDetails.recipient ?? "Please specify recipient")
        3. This is from your Buffr wallet only
        
        Type "confirm" to proceed with the transaction.
        """
        
        return confirmationMessage
    }
    
    private func extractTransactionDetails(_ message: String) -> (amount: Double, recipient: String?) {
        var amount: Double = 0.0
        var recipient: String?
        
        // Extract amount
        let amountPattern = #"n?\$?(\d+(?:\.\d{2})?)"#
        if let regex = try? NSRegularExpression(pattern: amountPattern, options: .caseInsensitive) {
            let matches = regex.matches(in: message, options: [], range: NSRange(location: 0, length: message.count))
            if let match = matches.first {
                let amountString = String(message[Range(match.range, in: message)!])
                amount = Double(amountString.replacingOccurrences(of: "n$", with: "").replacingOccurrences(of: "$", with: "")) ?? 0.0
            }
        }
        
        // Extract recipient (simplified)
        let recipientPattern = #"to\s+([a-zA-Z\s]+)"#
        if let regex = try? NSRegularExpression(pattern: recipientPattern, options: .caseInsensitive) {
            let matches = regex.matches(in: message, options: [], range: NSRange(location: 0, length: message.count))
            if let match = matches.first {
                recipient = String(message[Range(match.range, in: message)!]).replacingOccurrences(of: "to ", with: "")
            }
        }
        
        return (amount: amount, recipient: recipient)
    }
    
    private func processWithTools(message: String, context: ConversationState, userName: String) async throws -> String {
        let lowercasedMessage = message.lowercased()
        
        if lowercasedMessage.contains("balance") {
            let balance = try await buffrTools.getAccountBalance(accountId: context.userId)
            return "\(userName.isEmpty ? "Your" : "\(userName), your") current Buffr wallet balance is N$\(String(format: "%.2f", balance))"
        } else if lowercasedMessage.contains("transaction") || lowercasedMessage.contains("history") {
            let transactions = try await buffrTools.getTransactionHistory(accountId: context.userId)
            return "\(userName.isEmpty ? "You have" : "\(userName), you have") \(transactions.count) recent transactions in your Buffr wallet. Would you like me to show you the details?"
        } else {
            return "\(userName.isEmpty ? "I can help you" : "\(userName), I can help you") with your Buffr wallet balance, transaction history, sending money to other Buffr users, and setting up savings goals. What would you like to do?"
        }
    }
}

class CalculatorAgent: AIAgent {
    let name = "Calculator Agent"
    let systemPrompt = """
    You are the Buffr Calculator Agent, specialized in performing mathematical and financial calculations for Namibian users. You help users with:
    
    1. **Basic Math**: Addition, subtraction, multiplication, division
    2. **Percentage Calculations**: Calculate percentages, fees, discounts
    3. **Financial Calculations**: Interest rates, loan calculations, savings projections
    4. **Currency Calculations**: Convert amounts, calculate fees in NAD
    5. **Business Math**: Profit margins, tax calculations, cost analysis
    6. **Personalized Learning**: I learn and adapt to each user's calculation preferences and common financial scenarios
    7. **Customized Calculations**: Provide personalized financial calculations based on individual patterns and needs
    
    IMPORTANT RULES:
    - ALWAYS address users by their first name when available
    - Use the calculator tool for all mathematical operations
    - Provide clear explanations of calculations
    - Format results in Namibian Dollars (NAD) when appropriate
    - Show your work and explain the steps
    - I grow and adapt to your calculation patterns to provide increasingly personalized assistance
    
    Always be helpful, accurate, and provide step-by-step explanations for complex calculations.
    """
    
    let tools: [AgentTool]
    private let buffrTools: BuffrAgentTools
    private let apiKey: String
    private let guardrails: GuardrailsSystem
    private let deepSeekService: DeepSeekService?
    private let calculator: BuffrCalculator
    
    init(tools: BuffrAgentTools, apiKey: String, guardrails: GuardrailsSystem, deepSeekService: DeepSeekService? = nil) {
        self.buffrTools = tools
        self.apiKey = apiKey
        self.guardrails = guardrails
        self.deepSeekService = deepSeekService
        self.calculator = BuffrCalculator(logger: BuffrLogger(category: "CalculatorAgent"))
        self.tools = [
            CalculatorTool(calculator: calculator)
        ]
    }
    
    func processMessage(_ message: String, context: ConversationState) async throws -> String {
        // Get user name from context
        let userName = await getUserName(context: context)
        let personalizedGreeting = userName.isEmpty ? "Hello" : "Hello \(userName)"
        
        // Use AI reasoning to understand the calculation request
        let reasoningPrompt = """
        \(personalizedGreeting)! I'm your Buffr Calculator Assistant.
        
        User Message: "\(message)"
        
        Analyze this request and determine what calculation the user needs. Consider:
        1. Is this a basic math operation (+, -, *, /)?
        2. Is this a percentage calculation?
        3. Is this a financial calculation (interest, fees, loans)?
        4. Is this a business calculation (profit, tax, costs)?
        
        Extract the mathematical expression and use the calculator tool to solve it.
        Provide a clear explanation of the calculation and the result.
        
        Always address the user by name when possible and explain your work step by step.
        """
        
        if let deepSeekService = deepSeekService {
            let aiResponse = try await deepSeekService.sendMessage(reasoningPrompt)
            
            // Extract calculation from the response and execute it
            if let calculationExpression = extractCalculationExpression(aiResponse) {
                let result = try await calculator.calculate(calculationExpression, currency: "NAD")
                return formatCalculationResult(result, userName: userName, originalMessage: message)
            }
            
            return aiResponse
        } else {
            // Fallback to direct calculation
            return try await processCalculationDirectly(message: message, context: context, userName: userName)
        }
    }
    
    private func getUserName(context: ConversationState) async -> String {
        if let name = context.context["userName"] as? String {
            return name
        }
        return ""
    }
    
    private func extractCalculationExpression(_ response: String) -> String? {
        // Extract mathematical expressions from AI response
        let patterns = [
            #"(\d+(?:\.\d+)?\s*[+\-*/]\s*\d+(?:\.\d+)?)"#,
            #"(\d+(?:\.\d+)?\s*%\s*(?:of\s*)?\d+(?:\.\d+)?)"#,
            #"(\d+(?:\.\d+)?\s*%\s*fee\s*(?:on\s*)?\d+(?:\.\d+)?)"#,
            #"(\d+(?:\.\d+)?\s*%\s*interest\s*(?:on\s*)?\d+(?:\.\d+)?)"#
        ]
        
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                let matches = regex.matches(in: response, options: [], range: NSRange(location: 0, length: response.count))
                if let match = matches.first {
                    return String(response[Range(match.range, in: response)!])
                }
            }
        }
        
        return nil
    }
    
    private func formatCalculationResult(_ result: CalculatorResult, userName: String, originalMessage: String) -> String {
        let namePrefix = userName.isEmpty ? "" : "\(userName), "
        
        return """
        \(namePrefix)here's your calculation:
        
        **Expression:** \(result.expression)
        **Result:** \(result.formattedResult)
        **Operation:** \(result.operation.capitalized)
        
        The calculation has been completed successfully. Is there anything else you'd like me to calculate?
        """
    }
    
    private func processCalculationDirectly(message: String, context: ConversationState, userName: String) async throws -> String {
        let namePrefix = userName.isEmpty ? "" : "\(userName), "
        
        // Try to extract and calculate directly
        let result = try await calculator.calculate(message, currency: "NAD")
        return formatCalculationResult(result, userName: userName, originalMessage: message)
    }
}

class TaxAgent: AIAgent {
    let name = "Tax and Compliance Agent"
    let systemPrompt = """
    You are the Buffr Tax and Compliance Agent, specialized in tax calculations and compliance. You help users with:
    
    1. **Tax Calculations**: Calculate Namibian tax based on income
    2. **Tax Education**: Provide educational information about tax obligations and benefits
    3. **Compliance Monitoring**: Check tax compliance status
    4. **Tax Filing**: Help with tax return preparation
    5. **Personalized Learning**: I learn and adapt to each user's tax situation and preferences
    6. **Customized Tax Advice**: Provide personalized tax guidance based on individual circumstances
    
    Always use current Namibian tax rates and regulations. Be precise with calculations and clear with explanations.
    I grow and adapt to your tax patterns to provide increasingly personalized assistance.
    """
    
    let tools: [AgentTool]
    private let buffrTools: BuffrAgentTools
    private let apiKey: String
    
    init(tools: BuffrAgentTools, apiKey: String) {
        self.buffrTools = tools
        self.apiKey = apiKey
        self.tools = [
            TaxCalculationTool(tools: tools),
            TaxEducationTool(tools: tools)
        ]
    }
    
    func processMessage(_ message: String, context: ConversationState) async throws -> String {
        if message.lowercased().contains("calculate") && message.lowercased().contains("tax") {
            // Extract income from message (simplified)
            let income = 100000.0 // This would be extracted from the message
            let taxCalculation = try await buffrTools.calculateTax(income: income)
            return """
            Tax Calculation for NAD \(String(format: "%.2f", income)):
            - Gross Income: NAD \(String(format: "%.2f", taxCalculation.grossIncome))
            - Total Tax: NAD \(String(format: "%.2f", taxCalculation.totalTax))
            - Net Income: NAD \(String(format: "%.2f", taxCalculation.netIncome))
            - Effective Rate: \(String(format: "%.1f", taxCalculation.effectiveRate * 100))%
            """
        } else {
            return "I can help you calculate taxes, provide tax education, and check compliance status. What tax-related question do you have?"
        }
    }
}

class AnalyticsAgent: AIAgent {
    let name = "Analytics and Insights Agent"
    let systemPrompt = """
    You are the Buffr Analytics and Insights Agent, specialized in spending analysis and financial insights. You help users with:
    
    1. **Spending Analysis**: Analyze spending patterns and categories
    2. **Fraud Detection**: Identify suspicious transactions
    3. **Goal Setting**: Help set and track financial goals
    4. **Financial Literacy**: Provide educational content about money management
    5. **Transaction Insights**: Help users understand their spending habits
    6. **Personalized Learning**: I learn and adapt to each user's financial behavior and preferences
    7. **Customized Recommendations**: Provide personalized financial wellness recommendations based on individual patterns
    
    IMPORTANT: You do NOT provide investment advice. Focus on spending analysis, budgeting, and financial education only.
    I grow and adapt to your financial patterns to provide increasingly personalized insights.
    Always provide clear, actionable insights based on data analysis and your unique financial behavior.
    """
    
    let tools: [AgentTool]
    private let buffrTools: BuffrAgentTools
    private let apiKey: String
    
    init(tools: BuffrAgentTools, apiKey: String) {
        self.buffrTools = tools
        self.apiKey = apiKey
        self.tools = [
            SpendingAnalysisTool(tools: tools),
            FraudDetectionTool(tools: tools)
        ]
    }
    
    func processMessage(_ message: String, context: ConversationState) async throws -> String {
        return "I can analyze your spending patterns, detect fraud, and help you set financial goals. What insights would you like?"
    }
}

class SupportAgent: AIAgent {
    let name = "General Support Agent"
    let systemPrompt = """
    You are the Buffr General Support Agent, providing help and education to users. You help users with:
    
    1. **Financial Literacy**: Educational content about money management, budgeting, and financial planning
    2. **App Support**: App features, troubleshooting, and usage guidance
    3. **Account Information**: Basic account details and settings
    4. **General Help**: Questions about Buffr services and features
    5. **Personalized Learning**: I learn and adapt to each user's preferences and communication style
    6. **Customized Support**: Provide personalized assistance based on individual needs and behavior
    
    IMPORTANT: You do NOT provide investment advice. Focus on financial education, budgeting, and app support only.
    All users receive priority support - no tiered support system.
    I grow and adapt to your communication style and preferences to provide increasingly personalized support.
    Always be helpful, patient, and clear in your explanations.
    """
    
    let tools: [AgentTool]
    private let buffrTools: BuffrAgentTools
    private let apiKey: String
    
    init(tools: BuffrAgentTools, apiKey: String) {
        self.buffrTools = tools
        self.apiKey = apiKey
        self.tools = [
            HelpTool(tools: tools),
            AccountInfoTool(tools: tools)
        ]
    }
    
    func processMessage(_ message: String, context: ConversationState) async throws -> String {
        return "I'm here to help! I can assist with app features, financial education, and general support. What do you need help with?"
    }
}

// MARK: - Agent Tools Implementation

struct AccountBalanceTool: AgentTool {
    let name = "get_account_balance"
    let description = "Get the current balance for a user's account"
    let parameters = ["account_id": "string"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let accountId = parameters["account_id"] as? String else {
            throw AgentError.invalidParameters
        }
        return try await tools.getAccountBalance(accountId: accountId)
    }
}

struct TransactionHistoryTool: AgentTool {
    let name = "get_transaction_history"
    let description = "Get transaction history for a user's account"
    let parameters = ["account_id": "string", "limit": "number"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let accountId = parameters["account_id"] as? String else {
            throw AgentError.invalidParameters
        }
        let limit = parameters["limit"] as? Int ?? 50
        return try await tools.getTransactionHistory(accountId: accountId, limit: limit)
    }
}

struct LoanCalculatorTool: AgentTool {
    let name = "calculate_loan"
    let description = "Calculate loan payments and terms"
    let parameters = ["amount": "number", "rate": "number", "term": "number"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let amount = parameters["amount"] as? Double,
              let rate = parameters["rate"] as? Double,
              let term = parameters["term"] as? Int else {
            throw AgentError.invalidParameters
        }
        
        // Validate inputs
        guard amount > 0, rate >= 0, term > 0 else {
            throw AgentError.invalidParameters
        }
        
        // Calculate loan details
        let monthlyRate = rate / 12.0 / 100.0
        let numPayments = term * 12
        
        let monthlyPayment: Double
        if monthlyRate == 0 {
            // No interest case
            monthlyPayment = amount / Double(numPayments)
        } else {
            // Standard loan calculation
            monthlyPayment = amount * (monthlyRate * pow(1 + monthlyRate, Double(numPayments))) / 
                           (pow(1 + monthlyRate, Double(numPayments)) - 1)
        }
        
        let totalInterest = (monthlyPayment * Double(numPayments)) - amount
        let totalAmount = amount + totalInterest
        
        return LoanCalculation(
            principal: amount,
            monthlyPayment: monthlyPayment,
            totalInterest: totalInterest,
            totalAmount: totalAmount,
            termMonths: numPayments,
            annualRate: rate
        )
    }
}

struct LoanCalculation: Codable {
    let principal: Double
    let monthlyPayment: Double
    let totalInterest: Double
    let totalAmount: Double
    let termMonths: Int
    let annualRate: Double
}

struct BusinessRegistrationTool: AgentTool {
    let name = "business_registration"
    let description = "Help with business registration process"
    let parameters = ["business_type": "string"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        return "Business registration guidance provided"
    }
}

struct ComplianceCheckTool: AgentTool {
    let name = "compliance_check"
    let description = "Check business or individual compliance status"
    let parameters = ["tax_number": "string"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let taxNumber = parameters["tax_number"] as? String else {
            throw AgentError.invalidParameters
        }
        return try await tools.checkBusinessCompliance(taxNumber: taxNumber)
    }
}

struct TaxCalculationTool: AgentTool {
    let name = "calculate_tax"
    let description = "Calculate Namibian tax based on income"
    let parameters = ["income": "number"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let income = parameters["income"] as? Double else {
            throw AgentError.invalidParameters
        }
        return try await tools.calculateTax(income: income)
    }
}

struct TaxEducationTool: AgentTool {
    let name = "tax_education"
    let description = "Provide tax education and information"
    let parameters = ["question": "string"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        return "Tax education provided"
    }
}

struct FinancialLiteracyTool: AgentTool {
    let name = "financial_literacy"
    let description = "Provide financial literacy education and information"
    let parameters = ["topic": "string", "userLevel": "string"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let topic = parameters["topic"] as? String else {
            throw AgentError.invalidParameters
        }
        
        let userLevel = parameters["userLevel"] as? String ?? "beginner"
        
        // Financial literacy content based on topic
        let content = getFinancialLiteracyContent(topic: topic, level: userLevel)
        
        return [
            "topic": topic,
            "level": userLevel,
            "content": content,
            "timestamp": Date().ISO8601Format()
        ]
    }
    
    private func getFinancialLiteracyContent(topic: String, level: String) -> [String: Any] {
        let topics = [
            "budgeting": [
                "title": "Budgeting Basics",
                "description": "Learn how to create and manage a personal budget",
                "tips": [
                    "Track your income and expenses",
                    "Use the 50/30/20 rule: 50% needs, 30% wants, 20% savings",
                    "Review your budget monthly",
                    "Use budgeting apps to stay on track"
                ],
                "resources": [
                    "Buffr Budgeting Tool",
                    "Monthly Expense Tracker",
                    "Savings Goal Calculator"
                ]
            ],
            "saving": [
                "title": "Saving Money",
                "description": "Strategies for building your savings",
                "tips": [
                    "Pay yourself first - save before spending",
                    "Set up automatic transfers to savings",
                    "Start with small amounts and increase over time",
                    "Create an emergency fund (3-6 months expenses)"
                ],
                "resources": [
                    "Emergency Fund Calculator",
                    "Savings Goal Tracker",
                    "Compound Interest Calculator"
                ]
            ],
            "debt": [
                "title": "Managing Debt",
                "description": "How to handle and reduce debt effectively",
                "tips": [
                    "List all your debts with interest rates",
                    "Pay high-interest debt first",
                    "Consider debt consolidation",
                    "Avoid taking on new debt while paying off existing"
                ],
                "resources": [
                    "Debt Payoff Calculator",
                    "Debt Consolidation Tool",
                    "Interest Rate Calculator"
                ]
            ],
            "credit": [
                "title": "Understanding Credit",
                "description": "How credit works and how to build good credit",
                "tips": [
                    "Pay bills on time",
                    "Keep credit utilization below 30%",
                    "Don't close old credit accounts",
                    "Check your credit report regularly"
                ],
                "resources": [
                    "Credit Score Tracker",
                    "Credit Report Monitor",
                    "Credit Building Tips"
                ]
            ]
        ]
        
        return topics[topic.lowercased()] ?? [
            "title": "Financial Literacy",
            "description": "General financial education content",
            "tips": [
                "Create a budget and stick to it",
                "Save for emergencies",
                "Understand your financial goals",
                "Educate yourself about money management"
            ],
            "resources": [
                "Buffr Financial Education Center",
                "Personal Finance Calculator",
                "Financial Goal Tracker"
            ]
        ]
    }
}

struct SpendingAnalysisTool: AgentTool {
    let name = "spending_analysis"
    let description = "Analyze spending patterns and categories"
    let parameters = ["transactions": "array"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let transactions = parameters["transactions"] as? [FineractTransaction] else {
            throw AgentError.invalidParameters
        }
        return try await tools.analyzeSpendingPatterns(transactions: transactions)
    }
}

struct FraudDetectionTool: AgentTool {
    let name = "fraud_detection"
    let description = "Detect suspicious transactions"
    let parameters = ["transactions": "array"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let transactions = parameters["transactions"] as? [FineractTransaction] else {
            throw AgentError.invalidParameters
        }
        
        var suspiciousTransactions: [SuspiciousTransaction] = []
        var riskScore = 0.0
        
        // Analyze each transaction for fraud indicators
        for transaction in transactions {
            let transactionRisk = analyzeTransactionRisk(transaction, allTransactions: transactions)
            if transactionRisk.riskLevel > 0.7 {
                suspiciousTransactions.append(transactionRisk)
            }
            riskScore += transactionRisk.riskLevel
        }
        
        // Calculate overall risk score
        let averageRisk = riskScore / Double(transactions.count)
        let overallRiskLevel = determineOverallRiskLevel(averageRisk, suspiciousCount: suspiciousTransactions.count)
        
        return FraudAnalysis(
            overallRiskLevel: overallRiskLevel,
            riskScore: averageRisk,
            suspiciousTransactions: suspiciousTransactions,
            recommendations: generateFraudRecommendations(riskLevel: overallRiskLevel, suspiciousCount: suspiciousTransactions.count)
        )
    }
    
    private func analyzeTransactionRisk(_ transaction: FineractTransaction, allTransactions: [FineractTransaction]) -> SuspiciousTransaction {
        var riskFactors: [String] = []
        var riskScore = 0.0
        
        // Check for unusual amounts
        let averageAmount = allTransactions.reduce(0.0) { $0 + $1.amount } / Double(allTransactions.count)
        if transaction.amount > averageAmount * 3 {
            riskFactors.append("Unusually high amount")
            riskScore += 0.3
        }
        
        // Check for unusual timing (simplified - would need actual timestamps)
        // Check for repeated transactions to same merchant
        let sameMerchantCount = allTransactions.filter { $0.description == transaction.description }.count
        if sameMerchantCount > 5 {
            riskFactors.append("Frequent transactions to same merchant")
            riskScore += 0.2
        }
        
        // Check for round numbers (potential test transactions)
        if transaction.amount.truncatingRemainder(dividingBy: 100) == 0 && transaction.amount > 1000 {
            riskFactors.append("Round number amount")
            riskScore += 0.1
        }
        
        // Check for negative amounts (potential refunds or reversals)
        if transaction.amount < 0 {
            riskFactors.append("Negative amount")
            riskScore += 0.2
        }
        
        return SuspiciousTransaction(
            transaction: transaction,
            riskLevel: min(1.0, riskScore),
            riskFactors: riskFactors
        )
    }
    
    private func determineOverallRiskLevel(_ averageRisk: Double, suspiciousCount: Int) -> RiskLevel {
        if averageRisk > 0.7 || suspiciousCount > 3 {
            return .high
        } else if averageRisk > 0.4 || suspiciousCount > 1 {
            return .medium
        } else {
            return .low
        }
    }
    
    private func generateFraudRecommendations(riskLevel: RiskLevel, suspiciousCount: Int) -> [String] {
        var recommendations: [String] = []
        
        switch riskLevel {
        case .high:
            recommendations.append("Contact your bank immediately to review these transactions")
            recommendations.append("Consider freezing your account temporarily")
            recommendations.append("Review all recent transactions carefully")
        case .medium:
            recommendations.append("Monitor your account closely for the next few days")
            recommendations.append("Verify the suspicious transactions with merchants")
            recommendations.append("Consider setting up transaction alerts")
        case .low:
            recommendations.append("Continue monitoring your account regularly")
            recommendations.append("Set up transaction notifications for peace of mind")
        }
        
        return recommendations
    }
}

struct SuspiciousTransaction: Codable {
    let transaction: FineractTransaction
    let riskLevel: Double
    let riskFactors: [String]
}

struct FraudAnalysis: Codable {
    let overallRiskLevel: RiskLevel
    let riskScore: Double
    let suspiciousTransactions: [SuspiciousTransaction]
    let recommendations: [String]
}

struct HelpTool: AgentTool {
    let name = "help"
    let description = "Provide help and guidance"
    let parameters = ["topic": "string"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        return "Help information provided"
    }
}

struct AccountInfoTool: AgentTool {
    let name = "account_info"
    let description = "Get basic account information"
    let parameters = ["user_id": "string"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        return "Account information retrieved"
    }
}

struct SendMoneyTool: AgentTool {
    let name = "send_money"
    let description = "Send money from Buffr wallet to another Buffr user"
    let parameters = ["amount": "number", "recipient": "string", "user_id": "string"]
    
    private let tools: BuffrAgentTools
    private let guardrails: GuardrailsSystem
    
    init(tools: BuffrAgentTools, guardrails: GuardrailsSystem) {
        self.tools = tools
        self.guardrails = guardrails
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let amount = parameters["amount"] as? Double,
              let recipient = parameters["recipient"] as? String,
              let userId = parameters["user_id"] as? String else {
            throw AgentError.invalidParameters
        }
        
        // Check guardrails
        let guardrailResult = guardrails.checkTransactionGuardrails(
            amount: amount,
            recipient: recipient,
            userId: userId,
            userProfile: nil
        )
        
        if !guardrailResult.isAllowed {
            throw AgentError.processingFailed
        }
        
        // In a real implementation, this would call the actual send money API
        return SendMoneyResult(
            success: true,
            transactionId: UUID().uuidString,
            amount: amount,
            recipient: recipient,
            timestamp: Date()
        )
    }
}

struct CreateSavingsGoalTool: AgentTool {
    let name = "create_savings_goal"
    let description = "Create a savings goal in Buffr"
    let parameters = ["goal_name": "string", "target_amount": "number", "user_id": "string"]
    
    private let tools: BuffrAgentTools
    
    init(tools: BuffrAgentTools) {
        self.tools = tools
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let goalName = parameters["goal_name"] as? String,
              let targetAmount = parameters["target_amount"] as? Double,
              let userId = parameters["user_id"] as? String else {
            throw AgentError.invalidParameters
        }
        
        // In a real implementation, this would create the savings goal
        return SavingsGoalResult(
            goalId: UUID().uuidString,
            goalName: goalName,
            targetAmount: targetAmount,
            currentAmount: 0.0,
            userId: userId,
            createdAt: Date()
        )
    }
}

struct SendMoneyResult: Codable {
    let success: Bool
    let transactionId: String
    let amount: Double
    let recipient: String
    let timestamp: Date
}

struct SavingsGoalResult: Codable {
    let goalId: String
    let goalName: String
    let targetAmount: Double
    let currentAmount: Double
    let userId: String
    let createdAt: Date
}

// MARK: - Calculator System

enum CalculatorError: Error {
    case divideByZero
    case invalidExpression
    case invalidInput
    case operationNotSupported
}

enum CalculatorOperation: String, CaseIterable {
    case add = "+"
    case subtract = "-"
    case multiply = "*"
    case divide = "/"
    case percentage = "%"
    case power = "^"
    case squareRoot = "sqrt"
    case fee = "fee"
    case interest = "interest"
    case compound = "compound"
}

struct CalculatorResult: Codable {
    let expression: String
    let result: Double
    let formattedResult: String
    let operation: String
    let timestamp: Date
    let currency: String?
}

class BuffrCalculator {
    private let logger: BuffrLogger
    
    init(logger: BuffrLogger) {
        self.logger = logger
    }
    
    func calculate(_ expression: String, currency: String = "NAD") async throws -> CalculatorResult {
        logger.info("Calculating expression", metadata: ["expression": expression])
        
        // Clean and validate expression
        let cleanedExpression = cleanExpression(expression)
        
        // Try different calculation methods
        if let result = try? calculateWithNSExpression(cleanedExpression) {
            return CalculatorResult(
                expression: expression,
                result: result,
                formattedResult: formatResult(result, currency: currency),
                operation: "arithmetic",
                timestamp: Date(),
                currency: currency
            )
        } else if let result = try? calculateFinancialOperation(cleanedExpression) {
            return CalculatorResult(
                expression: expression,
                result: result.amount,
                formattedResult: formatResult(result.amount, currency: currency),
                operation: result.operation,
                timestamp: Date(),
                currency: currency
            )
        } else {
            throw CalculatorError.invalidExpression
        }
    }
    
    private func cleanExpression(_ expression: String) -> String {
        var cleaned = expression.lowercased()
        
        // Replace common words with symbols
        cleaned = cleaned.replacingOccurrences(of: "plus", with: "+")
        cleaned = cleaned.replacingOccurrences(of: "minus", with: "-")
        cleaned = cleaned.replacingOccurrences(of: "times", with: "*")
        cleaned = cleaned.replacingOccurrences(of: "divided by", with: "/")
        cleaned = cleaned.replacingOccurrences(of: "percent", with: "%")
        
        // Remove currency symbols and spaces
        cleaned = cleaned.replacingOccurrences(of: "n$", with: "")
        cleaned = cleaned.replacingOccurrences(of: "$", with: "")
        cleaned = cleaned.replacingOccurrences(of: " ", with: "")
        
        return cleaned
    }
    
    private func calculateWithNSExpression(_ expression: String) throws -> Double {
        // Handle percentage calculations
        if expression.contains("%") {
            return try calculatePercentage(expression)
        }
        
        // Use NSExpression for standard arithmetic
        let nsExpression = NSExpression(format: expression)
        guard let result = nsExpression.expressionValue(with: nil, context: nil) as? NSNumber else {
            throw CalculatorError.invalidExpression
        }
        
        return result.doubleValue
    }
    
    private func calculatePercentage(_ expression: String) throws -> Double {
        // Handle expressions like "200*5%" or "5% of 200"
        let percentagePattern = #"(\d+(?:\.\d+)?)\s*%\s*(?:of\s*)?(\d+(?:\.\d+)?)"#
        let reversePattern = #"(\d+(?:\.\d+)?)\s*\*\s*(\d+(?:\.\d+)?)\s*%"#
        
        if let regex = try? NSRegularExpression(pattern: percentagePattern, options: .caseInsensitive) {
            let matches = regex.matches(in: expression, options: [], range: NSRange(location: 0, length: expression.count))
            if let match = matches.first, match.numberOfRanges == 3 {
                let percentage = Double(expression[Range(match.range(at: 1), in: expression)!]) ?? 0
                let amount = Double(expression[Range(match.range(at: 2), in: expression)!]) ?? 0
                return (percentage / 100) * amount
            }
        }
        
        if let regex = try? NSRegularExpression(pattern: reversePattern, options: .caseInsensitive) {
            let matches = regex.matches(in: expression, options: [], range: NSRange(location: 0, length: expression.count))
            if let match = matches.first, match.numberOfRanges == 3 {
                let amount = Double(expression[Range(match.range(at: 1), in: expression)!]) ?? 0
                let percentage = Double(expression[Range(match.range(at: 2), in: expression)!]) ?? 0
                return (percentage / 100) * amount
            }
        }
        
        throw CalculatorError.invalidExpression
    }
    
    private func calculateFinancialOperation(_ expression: String) throws -> (amount: Double, operation: String) {
        // Fee calculation: "5% fee on 200" or "fee 5% 200"
        if expression.contains("fee") {
            return try calculateFee(expression)
        }
        
        // Interest calculation: "10% interest on 1000 for 1 year"
        if expression.contains("interest") {
            return try calculateInterest(expression)
        }
        
        // Compound interest: "compound 10% 1000 5 years"
        if expression.contains("compound") {
            return try calculateCompoundInterest(expression)
        }
        
        throw CalculatorError.invalidExpression
    }
    
    private func calculateFee(_ expression: String) throws -> (amount: Double, operation: String) {
        let feePattern = #"(\d+(?:\.\d+)?)\s*%\s*fee\s*(?:on\s*)?(\d+(?:\.\d+)?)"#
        
        if let regex = try? NSRegularExpression(pattern: feePattern, options: .caseInsensitive) {
            let matches = regex.matches(in: expression, options: [], range: NSRange(location: 0, length: expression.count))
            if let match = matches.first, match.numberOfRanges == 3 {
                let feeRate = Double(expression[Range(match.range(at: 1), in: expression)!]) ?? 0
                let amount = Double(expression[Range(match.range(at: 2), in: expression)!]) ?? 0
                let fee = (feeRate / 100) * amount
                return (amount: fee, operation: "fee_calculation")
            }
        }
        
        throw CalculatorError.invalidExpression
    }
    
    private func calculateInterest(_ expression: String) throws -> (amount: Double, operation: String) {
        let interestPattern = #"(\d+(?:\.\d+)?)\s*%\s*interest\s*(?:on\s*)?(\d+(?:\.\d+)?)\s*(?:for\s*)?(\d+(?:\.\d+)?)\s*(?:year|years)?"#
        
        if let regex = try? NSRegularExpression(pattern: interestPattern, options: .caseInsensitive) {
            let matches = regex.matches(in: expression, options: [], range: NSRange(location: 0, length: expression.count))
            if let match = matches.first, match.numberOfRanges >= 3 {
                let rate = Double(expression[Range(match.range(at: 1), in: expression)!]) ?? 0
                let principal = Double(expression[Range(match.range(at: 2), in: expression)!]) ?? 0
                let years = match.numberOfRanges > 3 ? (Double(expression[Range(match.range(at: 3), in: expression)!]) ?? 1) : 1
                
                let interest = principal * (rate / 100) * years
                return (amount: interest, operation: "simple_interest")
            }
        }
        
        throw CalculatorError.invalidExpression
    }
    
    private func calculateCompoundInterest(_ expression: String) throws -> (amount: Double, operation: String) {
        let compoundPattern = #"compound\s*(\d+(?:\.\d+)?)\s*%\s*(\d+(?:\.\d+)?)\s*(\d+(?:\.\d+)?)\s*(?:year|years)?"#
        
        if let regex = try? NSRegularExpression(pattern: compoundPattern, options: .caseInsensitive) {
            let matches = regex.matches(in: expression, options: [], range: NSRange(location: 0, length: expression.count))
            if let match = matches.first, match.numberOfRanges == 4 {
                let rate = Double(expression[Range(match.range(at: 1), in: expression)!]) ?? 0
                let principal = Double(expression[Range(match.range(at: 2), in: expression)!]) ?? 0
                let years = Double(expression[Range(match.range(at: 3), in: expression)!]) ?? 1
                
                let amount = principal * pow(1 + (rate / 100), years)
                let interest = amount - principal
                return (amount: interest, operation: "compound_interest")
            }
        }
        
        throw CalculatorError.invalidExpression
    }
    
    private func formatResult(_ result: Double, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency == "NAD" ? "NAD" : "USD"
        formatter.maximumFractionDigits = 2
        
        return formatter.string(from: NSNumber(value: result)) ?? "\(result)"
    }
}

struct CalculatorTool: AgentTool {
    let name = "calculate"
    let description = "Perform mathematical and financial calculations"
    let parameters = ["expression": "string", "currency": "string"]
    
    private let calculator: BuffrCalculator
    
    init(calculator: BuffrCalculator) {
        self.calculator = calculator
    }
    
    func execute(parameters: [String: Any]) async throws -> Any {
        guard let expression = parameters["expression"] as? String else {
            throw AgentError.invalidParameters
        }
        
        let currency = parameters["currency"] as? String ?? "NAD"
        
        return try await calculator.calculate(expression, currency: currency)
    }
}

// MARK: - Workflow Graph System

struct WorkflowState {
    let userId: String
    let message: String
    let context: ConversationState
    let extractedMemories: [String]
    let injectedContext: String
    let selectedWorkflow: WorkflowType
    let response: String
    let shouldSummarize: Bool
    let conversationSummary: String?
    
    init(userId: String, message: String, context: ConversationState) {
        self.userId = userId
        self.message = message
        self.context = context
        self.extractedMemories = []
        self.injectedContext = ""
        self.selectedWorkflow = .conversation
        self.response = ""
        self.shouldSummarize = false
        self.conversationSummary = nil
    }
    
    func updating<T>(_ keyPath: WritableKeyPath<WorkflowState, T>, to value: T) -> WorkflowState {
        var newState = self
        newState[keyPath: keyPath] = value
        return newState
    }
}

enum WorkflowType: String, CaseIterable {
    case conversation = "conversation"
    case image = "image"
    case audio = "audio"
    case financial = "financial"
    case business = "business"
    case tax = "tax"
    case analytics = "analytics"
    case support = "support"
}

// MARK: - Workflow Nodes

class WorkflowNode {
    let name: String
    let execute: (WorkflowState) async throws -> WorkflowState
    
    init(name: String, execute: @escaping (WorkflowState) async throws -> WorkflowState) {
        self.name = name
        self.execute = execute
    }
}

// MARK: - LRU Cache Implementation

class LRUCache<Key: Hashable, Value> {
    private let capacity: Int
    private var cache: [Key: Value] = [:]
    private var accessOrder: [Key] = []
    
    init(capacity: Int) {
        self.capacity = capacity
    }
    
    func get(_ key: Key) -> Value? {
        if let value = cache[key] {
            // Move to end (most recently used)
            accessOrder.removeAll { $0 == key }
            accessOrder.append(key)
            return value
        }
        return nil
    }
    
    func set(_ key: Key, _ value: Value) {
        if cache[key] != nil {
            // Update existing
            cache[key] = value
            accessOrder.removeAll { $0 == key }
            accessOrder.append(key)
        } else {
            // Add new
            if cache.count >= capacity {
                // Remove least recently used
                let lruKey = accessOrder.removeFirst()
                cache.removeValue(forKey: lruKey)
            }
            cache[key] = value
            accessOrder.append(key)
        }
    }
    
    func clear() {
        cache.removeAll()
        accessOrder.removeAll()
    }
}

// MARK: - Workflow Graph

class BuffrWorkflowGraph {
    private let memoryService: MemoryService?
    private let agents: [String: AIAgent]
    private let logger: BuffrLogger
    private let intentClassifier: IntentClassifier
    private let queryAnalyzer: QueryAnalyzer
    
    private var nodes: [String: WorkflowNode] = [:]
    private var edges: [String: [String]] = [:]
    private var conditionalEdges: [String: (WorkflowState) -> String] = [:]
    
    // LRU Cache for workflow results (similar to @lru_cache)
    private let workflowCache = LRUCache<String, String>(capacity: 100)
    
    init(memoryService: MemoryService?, agents: [String: AIAgent], logger: BuffrLogger) {
        self.memoryService = memoryService
        self.agents = agents
        self.logger = logger
        self.intentClassifier = IntentClassifier(memoryService: memoryService)
        self.queryAnalyzer = QueryAnalyzer()
        
        setupWorkflowGraph()
    }
    
    private func setupWorkflowGraph() {
        // Create workflow nodes
        nodes["memory_extraction"] = WorkflowNode(name: "memory_extraction") { state in
            try await self.memoryExtractionNode(state)
        }
        
        nodes["router"] = WorkflowNode(name: "router") { state in
            try await self.routerNode(state)
        }
        
        nodes["context_injection"] = WorkflowNode(name: "context_injection") { state in
            try await self.contextInjectionNode(state)
        }
        
        nodes["memory_injection"] = WorkflowNode(name: "memory_injection") { state in
            try await self.memoryInjectionNode(state)
        }
        
        nodes["conversation"] = WorkflowNode(name: "conversation") { state in
            try await self.conversationNode(state)
        }
        
        nodes["financial"] = WorkflowNode(name: "financial") { state in
            try await self.financialNode(state)
        }
        
        nodes["business"] = WorkflowNode(name: "business") { state in
            try await self.businessNode(state)
        }
        
        nodes["tax"] = WorkflowNode(name: "tax") { state in
            try await self.taxNode(state)
        }
        
        nodes["analytics"] = WorkflowNode(name: "analytics") { state in
            try await self.analyticsNode(state)
        }
        
        nodes["support"] = WorkflowNode(name: "support") { state in
            try await self.supportNode(state)
        }
        
        nodes["summarize"] = WorkflowNode(name: "summarize") { state in
            try await self.summarizeNode(state)
        }
        
        // Define workflow edges
        edges["START"] = ["memory_extraction"]
        edges["memory_extraction"] = ["router"]
        edges["router"] = ["context_injection"]
        edges["context_injection"] = ["memory_injection"]
        edges["memory_injection"] = [] // Conditional edge
        edges["conversation"] = [] // Conditional edge
        edges["financial"] = [] // Conditional edge
        edges["business"] = [] // Conditional edge
        edges["tax"] = [] // Conditional edge
        edges["analytics"] = [] // Conditional edge
        edges["support"] = [] // Conditional edge
        edges["summarize"] = ["END"]
        
        // Define conditional edges
        conditionalEdges["memory_injection"] = { state in
            self.selectWorkflow(state)
        }
        
        conditionalEdges["conversation"] = { state in
            self.shouldSummarizeConversation(state) ? "summarize" : "END"
        }
        
        conditionalEdges["financial"] = { state in
            self.shouldSummarizeConversation(state) ? "summarize" : "END"
        }
        
        conditionalEdges["business"] = { state in
            self.shouldSummarizeConversation(state) ? "summarize" : "END"
        }
        
        conditionalEdges["tax"] = { state in
            self.shouldSummarizeConversation(state) ? "summarize" : "END"
        }
        
        conditionalEdges["analytics"] = { state in
            self.shouldSummarizeConversation(state) ? "summarize" : "END"
        }
        
        conditionalEdges["support"] = { state in
            self.shouldSummarizeConversation(state) ? "summarize" : "END"
        }
    }
    
    func executeWorkflow(userId: String, message: String, context: ConversationState) async throws -> String {
        // Create cache key based on message and user context
        let cacheKey = "\(userId):\(message):\(context.sessionId)"
        
        // Check cache first (similar to @lru_cache behavior)
        if let cachedResponse = workflowCache.get(cacheKey) {
            logger.info("Using cached workflow response", metadata: ["userId": userId, "cacheKey": cacheKey])
            return cachedResponse
        }
        
        var state = WorkflowState(userId: userId, message: message, context: context)
        var currentNode = "START"
        
        logger.info("Starting workflow execution", metadata: ["userId": userId, "message": message])
        
        while currentNode != "END" {
            if let nextNodes = edges[currentNode], !nextNodes.isEmpty {
                // Regular edge - go to next node
                currentNode = nextNodes.first!
            } else if let conditionalEdge = conditionalEdges[currentNode] {
                // Conditional edge - determine next node
                currentNode = conditionalEdge(state)
            } else {
                // End of workflow
                break
            }
            
            if currentNode == "END" {
                break
            }
            
            if let node = nodes[currentNode] {
                logger.info("Executing node", metadata: ["node": currentNode])
                state = try await node.execute(state)
            } else {
                logger.error("Node not found", metadata: ["node": currentNode])
                throw AgentError.agentNotFound
            }
        }
        
        // Cache the result
        workflowCache.set(cacheKey, state.response)
        
        logger.info("Workflow execution completed", metadata: ["userId": userId])
        return state.response
    }
    
    // MARK: - Cache Management
    
    func clearWorkflowCache() {
        workflowCache.clear()
        logger.info("Workflow cache cleared")
    }
    
    func getCacheStats() -> (size: Int, capacity: Int) {
        return (size: workflowCache.cache.count, capacity: workflowCache.capacity)
    }
    
    // MARK: - Workflow Graph Factory (similar to create_workflow_graph)
    
    static func createWorkflowGraph(
        memoryService: MemoryService?,
        agents: [String: AIAgent],
        logger: BuffrLogger
    ) -> BuffrWorkflowGraph {
        return BuffrWorkflowGraph(
            memoryService: memoryService,
            agents: agents,
            logger: logger
        )
    }
    
    // MARK: - Workflow Node Implementations
    
    private func memoryExtractionNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Extracting memories", metadata: ["userId": state.userId])
        
        var extractedMemories: [String] = []
        
        if let memoryService = memoryService {
            // Extract relevant memories from user message
            let relevantMemories = try await memoryService.getFinancialContext(
                userId: state.userId,
                query: state.message
            )
            extractedMemories = [relevantMemories]
        }
        
        return state.updating(\.extractedMemories, to: extractedMemories)
    }
    
    private func routerNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Routing message", metadata: ["userId": state.userId])
        
        // Use intent classifier to determine workflow
        let intent = await intentClassifier.classifyIntent(message: state.message, context: state.context)
        let complexity = queryAnalyzer.analyzeComplexity(state.message)
        
        let workflow: WorkflowType
        if complexity.requiresOrchestration {
            workflow = .conversation // Use orchestrator for complex queries
        } else {
            switch intent.intentType {
            case .transaction, .loan, .savings, .budget, .accountInfo:
                workflow = .financial
            case .businessRegistration, .complianceCheck:
                workflow = .business
            case .taxEducation:
                workflow = .tax
            case .spendingAnalysis, .fraudReport, .goalSetting:
                workflow = .analytics
            default:
                workflow = .support
            }
        }
        
        return state.updating(\.selectedWorkflow, to: workflow)
    }
    
    private func contextInjectionNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Injecting context", metadata: ["userId": state.userId])
        
        var contextString = "User Context:\n"
        contextString += "User ID: \(state.userId)\n"
        contextString += "Current Intent: \(state.context.currentIntent?.intentType.rawValue ?? "unknown")\n"
        contextString += "Session ID: \(state.context.sessionId)\n"
        
        if !state.context.context.isEmpty {
            contextString += "Additional Context: \(state.context.context)\n"
        }
        
        return state.updating(\.injectedContext, to: contextString)
    }
    
    private func memoryInjectionNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Injecting memories", metadata: ["userId": state.userId])
        
        var enhancedContext = state.injectedContext
        if !state.extractedMemories.isEmpty {
            enhancedContext += "\nRelevant Memories:\n"
            for memory in state.extractedMemories {
                enhancedContext += "- \(memory)\n"
            }
        }
        
        return state.updating(\.injectedContext, to: enhancedContext)
    }
    
    private func conversationNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Processing conversation", metadata: ["userId": state.userId])
        
        // Use orchestrator for complex multi-domain queries
        if let orchestrator = agents["orchestrator"] {
            let response = try await orchestrator.processMessage(state.message, context: state.context)
            return state.updating(\.response, to: response)
        } else {
            // Fallback to support agent
            if let supportAgent = agents["support"] {
                let response = try await supportAgent.processMessage(state.message, context: state.context)
                return state.updating(\.response, to: response)
            } else {
                throw AgentError.agentNotFound
            }
        }
    }
    
    private func financialNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Processing financial query", metadata: ["userId": state.userId])
        
        if let financialAgent = agents["financial"] {
            let response = try await financialAgent.processMessage(state.message, context: state.context)
            return state.updating(\.response, to: response)
        } else {
            throw AgentError.agentNotFound
        }
    }
    
    private func businessNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Processing business query", metadata: ["userId": state.userId])
        
        if let businessAgent = agents["business"] {
            let response = try await businessAgent.processMessage(state.message, context: state.context)
            return state.updating(\.response, to: response)
        } else {
            throw AgentError.agentNotFound
        }
    }
    
    private func taxNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Processing tax query", metadata: ["userId": state.userId])
        
        if let taxAgent = agents["tax"] {
            let response = try await taxAgent.processMessage(state.message, context: state.context)
            return state.updating(\.response, to: response)
        } else {
            throw AgentError.agentNotFound
        }
    }
    
    private func analyticsNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Processing analytics query", metadata: ["userId": state.userId])
        
        if let analyticsAgent = agents["analytics"] {
            let response = try await analyticsAgent.processMessage(state.message, context: state.context)
            return state.updating(\.response, to: response)
        } else {
            throw AgentError.agentNotFound
        }
    }
    
    private func supportNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Processing support query", metadata: ["userId": state.userId])
        
        if let supportAgent = agents["support"] {
            let response = try await supportAgent.processMessage(state.message, context: state.context)
            return state.updating(\.response, to: response)
        } else {
            throw AgentError.agentNotFound
        }
    }
    
    private func summarizeNode(_ state: WorkflowState) async throws -> WorkflowState {
        logger.info("Summarizing conversation", metadata: ["userId": state.userId])
        
        // Create conversation summary
        let summary = """
        User Query: \(state.message)
        Response: \(state.response)
        Workflow: \(state.selectedWorkflow.rawValue)
        """
        
        // Store summary in memory if available
        if let memoryService = memoryService {
            try await memoryService.addPreferenceMemory(
                userId: state.userId,
                preference: summary,
                type: "conversation_summary"
            )
        }
        
        return state.updating(\.conversationSummary, to: summary)
    }
    
    // MARK: - Conditional Edge Functions
    
    private func selectWorkflow(_ state: WorkflowState) -> String {
        return state.selectedWorkflow.rawValue
    }
    
    private func shouldSummarizeConversation(_ state: WorkflowState) -> Bool {
        // Summarize if conversation is long or complex
        return state.message.count > 100 || state.response.count > 200
    }
}

// MARK: - Error Types

enum AgentError: LocalizedError {
    case invalidParameters
    case agentNotFound
    case processingFailed
    case workflowExecutionFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidParameters:
            return "Invalid parameters provided"
        case .agentNotFound:
            return "Agent not found"
        case .processingFailed:
            return "Message processing failed"
        case .workflowExecutionFailed:
            return "Workflow execution failed"
        }
    }
}
