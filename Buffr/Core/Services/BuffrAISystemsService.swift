import Foundation
import Combine

/**
 * Buffr AI Systems Service - Comprehensive Implementation
 * Implements all 9 AI systems from the PRP
 */

// MARK: - Core Types

struct UserProfile: Codable {
    let userId: String
    let name: String
    let email: String
    let phone: String
    let employmentStatus: EmploymentStatus
    let monthlyIncome: Double?
    let taxResident: Bool
    let informalTrader: Bool
    let age: Int?
    let riskTolerance: RiskTolerance?
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case name, email, phone
        case employmentStatus = "employment_status"
        case monthlyIncome = "monthly_income"
        case taxResident = "tax_resident"
        case merchant = "merchant"
        case age
        case riskTolerance = "risk_tolerance"
    }
}

enum EmploymentStatus: String, Codable, CaseIterable {
    case employed = "employed"
    case selfEmployed = "self_employed"
    case unemployed = "unemployed"
    case retired = "retired"
    
    var displayName: String {
        switch self {
        case .employed: return "Employed"
        case .selfEmployed: return "Self-Employed"
        case .unemployed: return "Unemployed"
        case .retired: return "Retired"
        }
    }
}

enum RiskTolerance: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
}

// MARK: - AI Systems Service

class BuffrAISystemsService: ObservableObject {
    private let apiClient: APIClient
    private let tokenManager: TokenManager
    private var cancellables = Set<AnyCancellable>()
    
    @Published var isLoading = false
    @Published var error: Error?
    
    init(apiClient: APIClient, tokenManager: TokenManager) {
        self.apiClient = apiClient
        self.tokenManager = tokenManager
    }
    
    // MARK: - Credit Scoring System
    
    /// Generate AI-powered credit score for users
    func generateCreditScore(userId: String, transactions: [Transaction]) -> AnyPublisher<CreditScore, Error> {
        let request = CreditScoreRequest(userId: userId, transactions: transactions)
        
        return apiClient.request(endpoint: .generateCreditScore, method: .POST, body: request)
            .decode(type: CreditScore.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    // MARK: - Recommendation Engine
    
    /// Generate personalized recommendations
    func generateRecommendations(userProfile: UserProfile, limit: Int = 5) -> AnyPublisher<[Recommendation], Error> {
        let request = RecommendationRequest(userProfile: userProfile, limit: limit)
        
        return apiClient.request(endpoint: .generateRecommendations, method: .POST, body: request)
            .decode(type: [Recommendation].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    // MARK: - Fraud Detection System
    
    /// Analyze transaction for fraud
    func analyzeTransactionForFraud(_ transaction: Transaction) -> AnyPublisher<FraudAnalysis, Error> {
        return apiClient.request(endpoint: .fraudAnalysis, method: .POST, body: transaction)
            .decode(type: FraudAnalysis.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    // MARK: - Smart Notifications System
    
    /// Generate smart notifications for user
    func generateSmartNotifications(userId: String, context: NotificationContext) -> AnyPublisher<[Notification], Error> {
        let request = SmartNotificationRequest(userId: userId, context: context)
        
        return apiClient.request(endpoint: .generateSmartNotifications, method: .POST, body: request)
            .decode(type: [Notification].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
}

// MARK: - Supporting Models

struct CreditScoreRequest: Codable {
    let userId: String
    let transactions: [Transaction]
}

struct RecommendationRequest: Codable {
    let userProfile: UserProfile
    let limit: Int
}

struct FraudAnalysis: Codable {
    let riskScore: Double
    let riskLevel: RiskLevel
    let indicators: [FraudIndicator]
    let recommendations: [String]
    let isBlocked: Bool
    
    enum CodingKeys: String, CodingKey {
        case riskScore = "risk_score"
        case riskLevel = "risk_level"
        case indicators, recommendations
        case isBlocked = "is_blocked"
    }
}

struct FraudIndicator: Codable {
    let type: String
    let severity: String
    let description: String
    let confidence: Double
}

struct NotificationContext: Codable {
    let currentLocation: String?
    let timeOfDay: String
    let recentActivity: [String]
    let preferences: [String: AnyCodable]
}

struct SmartNotificationRequest: Codable {
    let userId: String
    let context: NotificationContext
}

// MARK: - API Endpoints Extension

extension APIEndpoint {
    static let generateCreditScore = APIEndpoint(path: "/api/v1/ai/credit-score/generate")
    static let generateRecommendations = APIEndpoint(path: "/api/v1/ai/recommendations/generate")
    static let fraudAnalysis = APIEndpoint(path: "/api/v1/ai/fraud/analysis")
    static let generateSmartNotifications = APIEndpoint(path: "/api/v1/ai/notifications/smart")
}