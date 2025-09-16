/**
 * Comprehensive Fraud Detection System
 * Implements multi-layered fraud detection with ML models and graph analytics
 * Converted from TypeScript to Swift for iOS integration
 */

import Foundation
import Combine

// MARK: - Data Models

struct Transaction: Codable, Identifiable {
    let id: String
    let userId: String
    let amount: Double
    let description: String
    let category: String
    let date: String
    let merchant: String?
    let location: String?
    let type: TransactionType
    let deviceId: String?
    let ipAddress: String?
    let timestamp: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case amount
        case description
        case category
        case date
        case merchant
        case location
        case type
        case deviceId = "device_id"
        case ipAddress = "ip_address"
        case timestamp
    }
}

enum TransactionType: String, Codable, CaseIterable {
    case credit = "credit"
    case debit = "debit"
}

struct FraudAlert: Codable, Identifiable {
    let id: String
    let userId: String
    let transactionId: String
    let riskScore: Double
    let riskLevel: FraudRiskLevel
    let description: String
    let timestamp: Date
    let resolved: Bool
    let falsePositive: Bool
    let investigationNotes: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case transactionId = "transaction_id"
        case riskScore = "risk_score"
        case riskLevel = "risk_level"
        case description
        case timestamp
        case resolved
        case falsePositive = "false_positive"
        case investigationNotes = "investigation_notes"
    }
}

enum FraudRiskLevel: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
}

struct UserBehaviorProfile: Codable {
    let userId: String
    let typicalAmounts: [Double]
    let typicalMerchants: [String]
    let typicalLocations: [String]
    let typicalTimes: [Int]
    let deviceFingerprints: [String]
    let ipAddresses: [String]
    let transactionFrequency: Double
    let averageTransactionAmount: Double
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case typicalAmounts = "typical_amounts"
        case typicalMerchants = "typical_merchants"
        case typicalLocations = "typical_locations"
        case typicalTimes = "typical_times"
        case deviceFingerprints = "device_fingerprints"
        case ipAddresses = "ip_addresses"
        case transactionFrequency = "transaction_frequency"
        case averageTransactionAmount = "average_transaction_amount"
    }
}

struct GraphNode: Codable, Identifiable {
    let id: String
    let type: NodeType
    let userId: String?
    let merchant: String?
    let location: String?
    let deviceId: String?
    let ipAddress: String?
    let riskScore: Double
    let lastSeen: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case type
        case userId = "user_id"
        case merchant
        case location
        case deviceId = "device_id"
        case ipAddress = "ip_address"
        case riskScore = "risk_score"
        case lastSeen = "last_seen"
    }
}

enum NodeType: String, Codable, CaseIterable {
    case user = "user"
    case merchant = "merchant"
    case location = "location"
    case device = "device"
    case ipAddress = "ip_address"
}

struct GraphEdge: Codable, Identifiable {
    let id: String
    let fromNodeId: String
    let toNodeId: String
    let relationship: RelationshipType
    let weight: Double
    let timestamp: Date
    
    var id: String { "\(fromNodeId)-\(toNodeId)-\(relationship.rawValue)" }
    
    enum CodingKeys: String, CodingKey {
        case id
        case fromNodeId = "from_node_id"
        case toNodeId = "to_node_id"
        case relationship
        case weight
        case timestamp
    }
}

enum RelationshipType: String, Codable, CaseIterable {
    case transactedAt = "transacted_at"
    case usedDevice = "used_device"
    case fromIp = "from_ip"
    case sameLocation = "same_location"
    case similarAmount = "similar_amount"
}

struct FraudPattern: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let riskLevel: FraudRiskLevel
    let indicators: [String]
    let mitigation: [String]
    let examples: [String]
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case riskLevel = "risk_level"
        case indicators
        case mitigation
        case examples
    }
}

struct FraudReport: Codable {
    let totalAlerts: Int
    let resolvedAlerts: Int
    let falsePositives: Int
    let truePositives: Int
    let averageRiskScore: Double
    let topRiskFactors: [String]
    let timeRange: DateInterval
    
    enum CodingKeys: String, CodingKey {
        case totalAlerts = "total_alerts"
        case resolvedAlerts = "resolved_alerts"
        case falsePositives = "false_positives"
        case truePositives = "true_positives"
        case averageRiskScore = "average_risk_score"
        case topRiskFactors = "top_risk_factors"
        case timeRange = "time_range"
    }
}

// MARK: - Fraud Detection Service

@MainActor
class FraudDetectionService: ObservableObject {
    private let session: URLSession
    private let baseURL: String
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var activeAlerts: [FraudAlert] = []
    @Published var fraudPatterns: [FraudPattern] = []
    
    init(baseURL: String = "https://api.buffr.com") {
        self.baseURL = baseURL
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - Real-time Fraud Detection
    
    func detectFraud(transaction: Transaction, userProfile: UserBehaviorProfile) async throws -> FraudAlert? {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Calculate risk score using multiple factors
            let riskScore = calculateRiskScore(transaction: transaction, userProfile: userProfile)
            
            // Determine risk level
            let riskLevel = determineRiskLevel(score: riskScore)
            
            // Only create alert if risk is medium or higher
            guard riskLevel != .low else {
                return nil
            }
            
            // Generate alert description
            let description = generateAlertDescription(transaction: transaction, riskScore: riskScore, riskLevel: riskLevel)
            
            let alert = FraudAlert(
                id: UUID().uuidString,
                userId: transaction.userId,
                transactionId: transaction.id,
                riskScore: riskScore,
                riskLevel: riskLevel,
                description: description,
                timestamp: Date(),
                resolved: false,
                falsePositive: false,
                investigationNotes: nil
            )
            
            // Store alert
            try await storeFraudAlert(alert)
            
            return alert
        } catch {
            errorMessage = "Failed to detect fraud: \(error.localizedDescription)"
            throw error
        }
    }
    
    // MARK: - Batch Fraud Detection
    
    func detectBatchFraud(transactions: [Transaction], userProfiles: [String: UserBehaviorProfile]) async throws -> [FraudAlert] {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/fraud-detection/batch")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "transactions": transactions,
            "user_profiles": userProfiles
        ] as [String: Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw FraudDetectionError.batchDetectionFailed
        }
        
        return try JSONDecoder().decode([FraudAlert].self, from: data)
    }
    
    // MARK: - User Behavior Analysis
    
    func buildUserBehaviorProfile(userId: String, transactions: [Transaction]) async throws -> UserBehaviorProfile {
        isLoading = true
        defer { isLoading = false }
        
        // Analyze transaction patterns
        let typicalAmounts = analyzeTypicalAmounts(transactions: transactions)
        let typicalMerchants = analyzeTypicalMerchants(transactions: transactions)
        let typicalLocations = analyzeTypicalLocations(transactions: transactions)
        let typicalTimes = analyzeTypicalTimes(transactions: transactions)
        let deviceFingerprints = analyzeDeviceFingerprints(transactions: transactions)
        let ipAddresses = analyzeIpAddresses(transactions: transactions)
        let transactionFrequency = calculateTransactionFrequency(transactions: transactions)
        let averageTransactionAmount = calculateAverageTransactionAmount(transactions: transactions)
        
        return UserBehaviorProfile(
            userId: userId,
            typicalAmounts: typicalAmounts,
            typicalMerchants: typicalMerchants,
            typicalLocations: typicalLocations,
            typicalTimes: typicalTimes,
            deviceFingerprints: deviceFingerprints,
            ipAddresses: ipAddresses,
            transactionFrequency: transactionFrequency,
            averageTransactionAmount: averageTransactionAmount
        )
    }
    
    // MARK: - Graph Analytics
    
    func buildTransactionGraph(transactions: [Transaction]) async throws -> (nodes: [GraphNode], edges: [GraphEdge]) {
        isLoading = true
        defer { isLoading = false }
        
        var nodes: [GraphNode] = []
        var edges: [GraphEdge] = []
        
        for transaction in transactions {
            // Create user node
            let userNode = GraphNode(
                id: "user_\(transaction.userId)",
                type: .user,
                userId: transaction.userId,
                merchant: nil,
                location: nil,
                deviceId: nil,
                ipAddress: nil,
                riskScore: 0.0,
                lastSeen: transaction.timestamp
            )
            nodes.append(userNode)
            
            // Create merchant node if exists
            if let merchant = transaction.merchant {
                let merchantNode = GraphNode(
                    id: "merchant_\(merchant)",
                    type: .merchant,
                    userId: nil,
                    merchant: merchant,
                    location: nil,
                    deviceId: nil,
                    ipAddress: nil,
                    riskScore: 0.0,
                    lastSeen: transaction.timestamp
                )
                nodes.append(merchantNode)
                
                // Create edge between user and merchant
                let edge = GraphEdge(
                    id: UUID().uuidString,
                    fromNodeId: userNode.id,
                    toNodeId: merchantNode.id,
                    relationship: .transactedAt,
                    weight: transaction.amount,
                    timestamp: transaction.timestamp
                )
                edges.append(edge)
            }
            
            // Create location node if exists
            if let location = transaction.location {
                let locationNode = GraphNode(
                    id: "location_\(location)",
                    type: .location,
                    userId: nil,
                    merchant: nil,
                    location: location,
                    deviceId: nil,
                    ipAddress: nil,
                    riskScore: 0.0,
                    lastSeen: transaction.timestamp
                )
                nodes.append(locationNode)
                
                // Create edge between user and location
                let edge = GraphEdge(
                    id: UUID().uuidString,
                    fromNodeId: userNode.id,
                    toNodeId: locationNode.id,
                    relationship: .sameLocation,
                    weight: 1.0,
                    timestamp: transaction.timestamp
                )
                edges.append(edge)
            }
        }
        
        return (nodes, edges)
    }
    
    // MARK: - Alert Management
    
    func getActiveAlerts(userId: String? = nil) async throws -> [FraudAlert] {
        isLoading = true
        defer { isLoading = false }
        
        var urlString = "\(baseURL)/api/fraud-detection/alerts"
        if let userId = userId {
            urlString += "/\(userId)"
        }
        
        let url = URL(string: urlString)!
        let (data, _) = try await session.data(from: url)
        
        let alerts = try JSONDecoder().decode([FraudAlert].self, from: data)
        activeAlerts = alerts
        return alerts
    }
    
    func resolveAlert(alertId: String, isFalsePositive: Bool, notes: String? = nil) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/fraud-detection/alerts/\(alertId)/resolve")!
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "false_positive": isFalsePositive,
            "investigation_notes": notes ?? ""
        ] as [String: Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw FraudDetectionError.alertResolutionFailed
        }
    }
    
    // MARK: - Fraud Patterns
    
    func getFraudPatterns() async throws -> [FraudPattern] {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/fraud-detection/patterns")!
        let (data, _) = try await session.data(from: url)
        
        let patterns = try JSONDecoder().decode([FraudPattern].self, from: data)
        fraudPatterns = patterns
        return patterns
    }
    
    // MARK: - Reporting
    
    func generateFraudReport(startDate: Date, endDate: Date) async throws -> FraudReport {
        isLoading = true
        defer { isLoading = false }
        
        var components = URLComponents(string: "\(baseURL)/api/fraud-detection/report")!
        components.queryItems = [
            URLQueryItem(name: "start_date", value: ISO8601DateFormatter().string(from: startDate)),
            URLQueryItem(name: "end_date", value: ISO8601DateFormatter().string(from: endDate))
        ]
        
        let url = components.url!
        let (data, _) = try await session.data(from: url)
        
        return try JSONDecoder().decode(FraudReport.self, from: data)
    }
    
    // MARK: - Private Helper Methods
    
    private func calculateRiskScore(transaction: Transaction, userProfile: UserBehaviorProfile) -> Double {
        var riskScore = 0.0
        
        // Amount-based risk
        if transaction.amount > userProfile.averageTransactionAmount * 3 {
            riskScore += 0.3
        }
        
        // Merchant-based risk
        if let merchant = transaction.merchant, !userProfile.typicalMerchants.contains(merchant) {
            riskScore += 0.2
        }
        
        // Location-based risk
        if let location = transaction.location, !userProfile.typicalLocations.contains(location) {
            riskScore += 0.2
        }
        
        // Time-based risk
        let hour = Calendar.current.component(.hour, from: transaction.timestamp)
        if !userProfile.typicalTimes.contains(hour) {
            riskScore += 0.1
        }
        
        // Device-based risk
        if let deviceId = transaction.deviceId, !userProfile.deviceFingerprints.contains(deviceId) {
            riskScore += 0.2
        }
        
        // IP-based risk
        if let ipAddress = transaction.ipAddress, !userProfile.ipAddresses.contains(ipAddress) {
            riskScore += 0.1
        }
        
        return min(riskScore, 1.0)
    }
    
    private func determineRiskLevel(score: Double) -> FraudRiskLevel {
        if score >= 0.8 {
            return .critical
        } else if score >= 0.6 {
            return .high
        } else if score >= 0.4 {
            return .medium
        } else {
            return .low
        }
    }
    
    private func generateAlertDescription(transaction: Transaction, riskScore: Double, riskLevel: FraudRiskLevel) -> String {
        var description = "Suspicious transaction detected: "
        
        if riskScore >= 0.8 {
            description += "Critical risk - immediate attention required"
        } else if riskScore >= 0.6 {
            description += "High risk - review recommended"
        } else {
            description += "Medium risk - monitor closely"
        }
        
        description += " (Score: \(String(format: "%.2f", riskScore)))"
        
        return description
    }
    
    private func storeFraudAlert(_ alert: FraudAlert) async throws {
        let url = URL(string: "\(baseURL)/api/fraud-detection/alerts")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.httpBody = try JSONEncoder().encode(alert)
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 201 else {
            throw FraudDetectionError.alertStorageFailed
        }
    }
    
    private func analyzeTypicalAmounts(transactions: [Transaction]) -> [Double] {
        let amounts = transactions.map { $0.amount }
        let sortedAmounts = amounts.sorted()
        let count = min(10, sortedAmounts.count)
        return Array(sortedAmounts.prefix(count))
    }
    
    private func analyzeTypicalMerchants(transactions: [Transaction]) -> [String] {
        let merchants = transactions.compactMap { $0.merchant }
        let merchantCounts = Dictionary(grouping: merchants) { $0 }
            .mapValues { $0.count }
            .sorted { $0.value > $1.value }
        
        return Array(merchantCounts.prefix(10).map { $0.key })
    }
    
    private func analyzeTypicalLocations(transactions: [Transaction]) -> [String] {
        let locations = transactions.compactMap { $0.location }
        let locationCounts = Dictionary(grouping: locations) { $0 }
            .mapValues { $0.count }
            .sorted { $0.value > $1.value }
        
        return Array(locationCounts.prefix(10).map { $0.key })
    }
    
    private func analyzeTypicalTimes(transactions: [Transaction]) -> [Int] {
        let hours = transactions.map { Calendar.current.component(.hour, from: $0.timestamp) }
        let hourCounts = Dictionary(grouping: hours) { $0 }
            .mapValues { $0.count }
            .sorted { $0.value > $1.value }
        
        return Array(hourCounts.prefix(5).map { $0.key })
    }
    
    private func analyzeDeviceFingerprints(transactions: [Transaction]) -> [String] {
        return Array(Set(transactions.compactMap { $0.deviceId }))
    }
    
    private func analyzeIpAddresses(transactions: [Transaction]) -> [String] {
        return Array(Set(transactions.compactMap { $0.ipAddress }))
    }
    
    private func calculateTransactionFrequency(transactions: [Transaction]) -> Double {
        guard transactions.count > 1 else { return 0.0 }
        
        let sortedTransactions = transactions.sorted { $0.timestamp < $1.timestamp }
        let timeSpan = sortedTransactions.last!.timestamp.timeIntervalSince(sortedTransactions.first!.timestamp)
        let days = timeSpan / (24 * 60 * 60)
        
        return Double(transactions.count) / days
    }
    
    private func calculateAverageTransactionAmount(transactions: [Transaction]) -> Double {
        guard !transactions.isEmpty else { return 0.0 }
        
        let total = transactions.reduce(0) { $0 + $1.amount }
        return total / Double(transactions.count)
    }
}

// MARK: - Error Types

enum FraudDetectionError: LocalizedError {
    case detectionFailed
    case batchDetectionFailed
    case alertStorageFailed
    case alertResolutionFailed
    case profileBuildingFailed
    case graphBuildingFailed
    case reportGenerationFailed
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .detectionFailed:
            return "Failed to detect fraud"
        case .batchDetectionFailed:
            return "Failed to perform batch fraud detection"
        case .alertStorageFailed:
            return "Failed to store fraud alert"
        case .alertResolutionFailed:
            return "Failed to resolve fraud alert"
        case .profileBuildingFailed:
            return "Failed to build user behavior profile"
        case .graphBuildingFailed:
            return "Failed to build transaction graph"
        case .reportGenerationFailed:
            return "Failed to generate fraud report"
        case .networkError:
            return "Network error occurred"
        }
    }
}
