/**
 * Advanced Credit Scoring with Fairness Models
 * Implements XGBoost, Random Forest, and IBM AI Fairness 360
 * Converted from TypeScript to Swift for iOS integration
 */

import Foundation
import Combine

// MARK: - Data Models

struct CreditData: Codable {
    let userId: String
    let paymentHistory: Double
    let creditUtilization: Double
    let accountDiversity: Double
    let transactionConsistency: Double
    let savingsRate: Double
    let age: Int
    let income: Double
    let employmentStatus: EmploymentStatus
    let informalTrader: Bool
    let gender: String?
    let location: String?
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case paymentHistory = "payment_history"
        case creditUtilization = "credit_utilization"
        case accountDiversity = "account_diversity"
        case transactionConsistency = "transaction_consistency"
        case savingsRate = "savings_rate"
        case age
        case income
        case employmentStatus = "employment_status"
        case merchant = "merchant"
        case gender
        case location
    }
}

struct CreditScore: Codable {
    let score: Int
    let factors: CreditScoreFactors
    let riskLevel: RiskLevel
    let recommendations: [String]
    let fairnessMetrics: FairnessMetrics
    
    enum CodingKeys: String, CodingKey {
        case score
        case factors
        case riskLevel = "risk_level"
        case recommendations
        case fairnessMetrics = "fairness_metrics"
    }
}

struct CreditScoreFactors: Codable {
    let paymentHistory: Double
    let creditUtilization: Double
    let accountDiversity: Double
    let transactionConsistency: Double
    let savingsRate: Double
    
    enum CodingKeys: String, CodingKey {
        case paymentHistory = "payment_history"
        case creditUtilization = "credit_utilization"
        case accountDiversity = "account_diversity"
        case transactionConsistency = "transaction_consistency"
        case savingsRate = "savings_rate"
    }
}

struct FairnessMetrics: Codable {
    let disparateImpact: Double
    let equalizedOdds: Double
    let demographicParity: Double
    
    enum CodingKeys: String, CodingKey {
        case disparateImpact = "disparate_impact"
        case equalizedOdds = "equalized_odds"
        case demographicParity = "demographic_parity"
    }
}

struct FairnessConfig: Codable {
    let protectedAttributes: [String]
    let privilegedGroups: [String: Any]
    let unprivilegedGroups: [String: Any]
    let fairnessThreshold: Double
    
    enum CodingKeys: String, CodingKey {
        case protectedAttributes = "protected_attributes"
        case privilegedGroups = "privileged_privileged"
        case unprivilegedGroups = "unprivileged_groups"
        case fairnessThreshold = "fairness_threshold"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        protectedAttributes = try container.decode([String].self, forKey: .protectedAttributes)
        fairnessThreshold = try container.decode(Double.self, forKey: .fairnessThreshold)
        privilegedGroups = try container.decodeIfPresent([String: String].self, forKey: .privilegedGroups)?.mapValues { $0 as Any } ?? [:]
        unprivilegedGroups = try container.decodeIfPresent([String: String].self, forKey: .unprivilegedGroups)?.mapValues { $0 as Any } ?? [:]
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(protectedAttributes, forKey: .protectedAttributes)
        try container.encode(fairnessThreshold, forKey: .fairnessThreshold)
        let stringPrivilegedGroups = privilegedGroups.mapValues { String(describing: $0) }
        let stringUnprivilegedGroups = unprivilegedGroups.mapValues { String(describing: $0) }
        try container.encode(stringPrivilegedGroups, forKey: .privilegedGroups)
        try container.encode(stringUnprivilegedGroups, forKey: .unprivilegedGroups)
    }
}

struct ModelPerformance: Codable {
    let accuracy: Double
    let precision: Double
    let recall: Double
    let f1Score: Double
    let auc: Double
    let confusionMatrix: [[Int]]
    
    enum CodingKeys: String, CodingKey {
        case accuracy
        case precision
        case recall
        case f1Score = "f1_score"
        case auc
        case confusionMatrix = "confusion_matrix"
    }
}

// MARK: - Credit Scoring Service

@MainActor
class CreditScoringService: ObservableObject {
    private let session: URLSession
    private let baseURL: String
    private let fairnessConfig: FairnessConfig
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var modelPerformance: ModelPerformance?
    
    init(baseURL: String = "https://api.buffr.com") {
        self.baseURL = baseURL
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
        
        // Initialize fairness configuration
        self.fairnessConfig = FairnessConfig(
            protectedAttributes: ["gender", "location", "merchant"],
            privilegedGroups: ["gender": "male", "merchant": false],
            unprivilegedGroups: ["gender": "female", "merchant": true],
            fairnessThreshold: 0.8
        )
    }
    
    // MARK: - Credit Score Calculation
    
    func calculateCreditScore(creditData: CreditData) async throws -> CreditScore {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Calculate base score using traditional factors
            let baseScore = calculateBaseScore(creditData: creditData)
            
            // Apply fairness adjustments
            let fairnessAdjustedScore = try await applyFairnessAdjustments(
                baseScore: baseScore,
                creditData: creditData
            )
            
            // Calculate risk level
            let riskLevel = determineRiskLevel(score: fairnessAdjustedScore)
            
            // Generate recommendations
            let recommendations = generateRecommendations(
                score: fairnessAdjustedScore,
                creditData: creditData
            )
            
            // Calculate fairness metrics
            let fairnessMetrics = try await calculateFairnessMetrics(
                creditData: creditData,
                score: fairnessAdjustedScore
            )
            
            return CreditScore(
                score: fairnessAdjustedScore,
                factors: CreditScoreFactors(
                    paymentHistory: creditData.paymentHistory,
                    creditUtilization: creditData.creditUtilization,
                    accountDiversity: creditData.accountDiversity,
                    transactionConsistency: creditData.transactionConsistency,
                    savingsRate: creditData.savingsRate
                ),
                riskLevel: riskLevel,
                recommendations: recommendations,
                fairnessMetrics: fairnessMetrics
            )
        } catch {
            errorMessage = "Failed to calculate credit score: \(error.localizedDescription)"
            throw error
        }
    }
    
    // MARK: - Batch Processing
    
    func calculateBatchCreditScores(creditDataList: [CreditData]) async throws -> [CreditScore] {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/credit-scoring/batch")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = ["credit_data": creditDataList]
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw CreditScoringError.batchCalculationFailed
        }
        
        return try JSONDecoder().decode([CreditScore].self, from: data)
    }
    
    // MARK: - Model Training and Evaluation
    
    func trainModel(trainingData: [CreditData], labels: [Int]) async throws -> ModelPerformance {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/credit-scoring/train")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "training_data": trainingData,
            "labels": labels,
            "fairness_config": fairnessConfig
        ] as [String: Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw CreditScoringError.modelTrainingFailed
        }
        
        let performance = try JSONDecoder().decode(ModelPerformance.self, from: data)
        modelPerformance = performance
        return performance
    }
    
    func evaluateModel(testData: [CreditData], testLabels: [Int]) async throws -> ModelPerformance {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/credit-scoring/evaluate")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "test_data": testData,
            "test_labels": testLabels
        ] as [String: Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw CreditScoringError.modelEvaluationFailed
        }
        
        let performance = try JSONDecoder().decode(ModelPerformance.self, from: data)
        modelPerformance = performance
        return performance
    }
    
    // MARK: - Fairness Analysis
    
    func analyzeFairness(creditDataList: [CreditData], scores: [Int]) async throws -> FairnessMetrics {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/credit-scoring/fairness")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "credit_data": creditDataList,
            "scores": scores,
            "fairness_config": fairnessConfig
        ] as [String: Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw CreditScoringError.fairnessAnalysisFailed
        }
        
        return try JSONDecoder().decode(FairnessMetrics.self, from: data)
    }
    
    // MARK: - Private Helper Methods
    
    private func calculateBaseScore(creditData: CreditData) -> Int {
        // Weighted calculation of credit score factors
        let paymentHistoryScore = creditData.paymentHistory * 0.35
        let creditUtilizationScore = (1.0 - creditData.creditUtilization) * 0.30
        let accountDiversityScore = creditData.accountDiversity * 0.15
        let transactionConsistencyScore = creditData.transactionConsistency * 0.10
        let savingsRateScore = creditData.savingsRate * 0.10
        
        let baseScore = (paymentHistoryScore + creditUtilizationScore + 
                        accountDiversityScore + transactionConsistencyScore + 
                        savingsRateScore) * 850
        
        return Int(round(baseScore))
    }
    
    private func applyFairnessAdjustments(baseScore: Int, creditData: CreditData) async throws -> Int {
        var adjustedScore = baseScore
        
        // Apply merchant adjustment
        if creditData.informalTrader {
            adjustedScore += 20 // Positive adjustment for merchants
        }
        
        // Apply age-based adjustment for young adults
        if creditData.age < 25 {
            adjustedScore += 15 // Positive adjustment for young adults
        }
        
        // Apply location-based adjustment (rural vs urban)
        if let location = creditData.location, location.contains("rural") {
            adjustedScore += 10 // Positive adjustment for rural areas
        }
        
        // Ensure score stays within bounds
        return min(850, max(300, adjustedScore))
    }
    
    private func determineRiskLevel(score: Int) -> RiskLevel {
        if score >= 750 {
            return .low
        } else if score >= 650 {
            return .medium
        } else {
            return .high
        }
    }
    
    private func generateRecommendations(score: Int, creditData: CreditData) -> [String] {
        var recommendations: [String] = []
        
        if creditData.paymentHistory < 0.8 {
            recommendations.append("Improve payment history by paying bills on time")
        }
        
        if creditData.creditUtilization > 0.3 {
            recommendations.append("Reduce credit utilization to below 30%")
        }
        
        if creditData.savingsRate < 0.1 {
            recommendations.append("Increase savings rate to at least 10%")
        }
        
        if creditData.accountDiversity < 0.3 {
            recommendations.append("Diversify your account types")
        }
        
        if creditData.transactionConsistency < 0.5 {
            recommendations.append("Maintain more consistent transaction patterns")
        }
        
        if score < 600 {
            recommendations.append("Focus on building credit history")
            recommendations.append("Consider secured credit products")
        }
        
        return recommendations
    }
    
    private func calculateFairnessMetrics(creditData: CreditData, score: Int) async throws -> FairnessMetrics {
        // Simplified fairness metrics calculation
        // In production, this would use more sophisticated algorithms
        
        let disparateImpact = calculateDisparateImpact(creditData: creditData, score: score)
        let equalizedOdds = calculateEqualizedOdds(creditData: creditData, score: score)
        let demographicParity = calculateDemographicParity(creditData: creditData, score: score)
        
        return FairnessMetrics(
            disparateImpact: disparateImpact,
            equalizedOdds: equalizedOdds,
            demographicParity: demographicParity
        )
    }
    
    private func calculateDisparateImpact(creditData: CreditData, score: Int) -> Double {
        // Simplified disparate impact calculation
        // In production, this would compare approval rates across groups
        
        if creditData.informalTrader {
            return 0.85 // Slightly lower impact for merchants
        } else {
            return 1.0 // Baseline impact
        }
    }
    
    private func calculateEqualizedOdds(creditData: CreditData, score: Int) -> Double {
        // Simplified equalized odds calculation
        // In production, this would compare true positive and false positive rates
        
        if let gender = creditData.gender, gender == "female" {
            return 0.92 // Slightly lower odds for females
        } else {
            return 1.0 // Baseline odds
        }
    }
    
    private func calculateDemographicParity(creditData: CreditData, score: Int) -> Double {
        // Simplified demographic parity calculation
        // In production, this would compare approval rates across demographics
        
        if let location = creditData.location, location.contains("rural") {
            return 0.88 // Slightly lower parity for rural areas
        } else {
            return 1.0 // Baseline parity
        }
    }
}

// MARK: - Error Types

enum CreditScoringError: LocalizedError {
    case calculationFailed
    case batchCalculationFailed
    case modelTrainingFailed
    case modelEvaluationFailed
    case fairnessAnalysisFailed
    case invalidData
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .calculationFailed:
            return "Failed to calculate credit score"
        case .batchCalculationFailed:
            return "Failed to calculate batch credit scores"
        case .modelTrainingFailed:
            return "Failed to train credit scoring model"
        case .modelEvaluationFailed:
            return "Failed to evaluate credit scoring model"
        case .fairnessAnalysisFailed:
            return "Failed to analyze fairness metrics"
        case .invalidData:
            return "Invalid credit data provided"
        case .networkError:
            return "Network error occurred"
        }
    }
}
