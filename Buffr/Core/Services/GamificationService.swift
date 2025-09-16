/**
 * Advanced Gamification with Buffr Points System
 * Implements AI-powered challenge generation, multi-dimensional leveling, and virtual economy
 * Converted from TypeScript to Swift for iOS integration
 */

import Foundation
import Combine

// MARK: - Data Models

struct UserProfile: Codable, Identifiable {
    let userId: String
    let name: String
    let age: Int?
    let income: Double?
    let riskTolerance: RiskTolerance?
    let informalTrader: Bool
    let location: String?
    
    var id: String { userId }
}

enum RiskTolerance: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
}

struct BuffrPoints: Codable, Identifiable {
    let userId: String
    let totalPoints: Int
    let level: Int
    let totalEarned: Int
    let totalSpent: Int
    let lastActivityAt: Date
    let createdAt: Date
    let updatedAt: Date
    
    var id: String { userId }
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case totalPoints = "total_points"
        case level
        case totalEarned = "total_earned"
        case totalSpent = "total_spent"
        case lastActivityAt = "last_activity_at"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct Challenge: Codable, Identifiable {
    let id: String
    let userId: String
    let type: ChallengeType
    let title: String
    let description: String
    let difficulty: ChallengeDifficulty
    let pointsReward: Int
    let status: ChallengeStatus
    let startDate: Date
    let endDate: Date
    let progress: Double
    let requirements: [String: Any]
    let aiGenerated: Bool
    let personalized: Bool
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case type
        case title
        case description
        case difficulty
        case pointsReward = "points_reward"
        case status
        case startDate = "start_date"
        case endDate = "end_date"
        case progress
        case requirements
        case aiGenerated = "ai_generated"
        case personalized
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        userId = try container.decode(String.self, forKey: .userId)
        type = try container.decode(ChallengeType.self, forKey: .type)
        title = try container.decode(String.self, forKey: .title)
        description = try container.decode(String.self, forKey: .description)
        difficulty = try container.decode(ChallengeDifficulty.self, forKey: .difficulty)
        pointsReward = try container.decode(Int.self, forKey: .pointsReward)
        status = try container.decode(ChallengeStatus.self, forKey: .status)
        startDate = try container.decode(Date.self, forKey: .startDate)
        endDate = try container.decode(Date.self, forKey: .endDate)
        progress = try container.decode(Double.self, forKey: .progress)
        aiGenerated = try container.decode(Bool.self, forKey: .aiGenerated)
        personalized = try container.decode(Bool.self, forKey: .personalized)
        requirements = try container.decodeIfPresent([String: String].self, forKey: .requirements)?.mapValues { $0 as Any } ?? [:]
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(userId, forKey: .userId)
        try container.encode(type, forKey: .type)
        try container.encode(title, forKey: .title)
        try container.encode(description, forKey: .description)
        try container.encode(difficulty, forKey: .difficulty)
        try container.encode(pointsReward, forKey: .pointsReward)
        try container.encode(status, forKey: .status)
        try container.encode(startDate, forKey: .startDate)
        try container.encode(endDate, forKey: .endDate)
        try container.encode(progress, forKey: .progress)
        try container.encode(aiGenerated, forKey: .aiGenerated)
        try container.encode(personalized, forKey: .personalized)
        let stringRequirements = requirements.mapValues { String(describing: $0) }
        try container.encode(stringRequirements, forKey: .requirements)
    }
}

enum ChallengeType: String, Codable, CaseIterable {
    case microSavings = "micro_savings"
    case spendingOptimization = "spending_optimization"
    case financialEducation = "financial_education"
    case socialChallenge = "social_challenge"
    case habitBuilding = "habit_building"
}

enum ChallengeDifficulty: String, Codable, CaseIterable {
    case easy = "easy"
    case medium = "medium"
    case hard = "hard"
    case expert = "expert"
}

enum ChallengeStatus: String, Codable, CaseIterable {
    case active = "active"
    case completed = "completed"
    case expired = "expired"
    case failed = "failed"
}

struct Achievement: Codable, Identifiable {
    let id: String
    let userId: String
    let type: AchievementType
    let title: String
    let description: String
    let icon: String
    let pointsReward: Int
    let rarity: AchievementRarity
    let unlockedAt: Date
    let category: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case type
        case title
        case description
        case icon
        case pointsReward = "points_reward"
        case rarity
        case unlockedAt = "unlocked_at"
        case category
    }
}

enum AchievementType: String, Codable, CaseIterable {
    case savings = "savings"
    case spending = "spending"
    case education = "education"
    case social = "social"
    case streak = "streak"
    case milestone = "milestone"
}

enum AchievementRarity: String, Codable, CaseIterable {
    case common = "common"
    case uncommon = "uncommon"
    case rare = "rare"
    case epic = "epic"
    case legendary = "legendary"
}

struct LeaderboardEntry: Codable, Identifiable {
    let userId: String
    let name: String
    let points: Int
    let level: Int
    let rank: Int
    let avatar: String?
    
    var id: String { userId }
}

struct GamificationEvent: Codable {
    let type: EventType
    let userId: String
    let points: Int
    let description: String
    let timestamp: Date
    let metadata: [String: Any]?
    
    enum CodingKeys: String, CodingKey {
        case type
        case userId = "user_id"
        case points
        case description
        case timestamp
        case metadata
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        type = try container.decode(EventType.self, forKey: .type)
        userId = try container.decode(String.self, forKey: .userId)
        points = try container.decode(Int.self, forKey: .points)
        description = try container.decode(String.self, forKey: .description)
        timestamp = try container.decode(Date.self, forKey: .timestamp)
        metadata = try container.decodeIfPresent([String: String].self, forKey: .metadata)?.mapValues { $0 as Any }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(type, forKey: .type)
        try container.encode(userId, forKey: .userId)
        try container.encode(points, forKey: .points)
        try container.encode(description, forKey: .description)
        try container.encode(timestamp, forKey: .timestamp)
        if let metadata = metadata {
            let stringMetadata = metadata.mapValues { String(describing: $0) }
            try container.encode(stringMetadata, forKey: .metadata)
        }
    }
}

enum EventType: String, Codable, CaseIterable {
    case transaction = "transaction"
    case savings = "savings"
    case challenge = "challenge"
    case achievement = "achievement"
    case education = "education"
    case social = "social"
}

// MARK: - Gamification Service

@MainActor
class GamificationService: ObservableObject {
    private let session: URLSession
    private let baseURL: String
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var userPoints: BuffrPoints?
    @Published var activeChallenges: [Challenge] = []
    @Published var achievements: [Achievement] = []
    
    init(baseURL: String = "https://api.buffr.com") {
        self.baseURL = baseURL
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - Points Management
    
    func getUserPoints(userId: String) async throws -> BuffrPoints {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/gamification/points/\(userId)")!
        let (data, _) = try await session.data(from: url)
        
        let points = try JSONDecoder().decode(BuffrPoints.self, from: data)
        userPoints = points
        return points
    }
    
    func addPoints(userId: String, points: Int, reason: String, metadata: [String: Any]? = nil) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/gamification/points/add")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "user_id": userId,
            "points": points,
            "reason": reason,
            "metadata": metadata ?? [:]
        ] as [String: Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw GamificationError.pointsUpdateFailed
        }
        
        // Refresh user points
        _ = try await getUserPoints(userId: userId)
    }
    
    func spendPoints(userId: String, points: Int, reason: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/gamification/points/spend")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "user_id": userId,
            "points": points,
            "reason": reason
        ] as [String: Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw GamificationError.pointsUpdateFailed
        }
        
        // Refresh user points
        _ = try await getUserPoints(userId: userId)
    }
    
    // MARK: - Challenge Management
    
    func getActiveChallenges(userId: String) async throws -> [Challenge] {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/gamification/challenges/\(userId)/active")!
        let (data, _) = try await session.data(from: url)
        
        let challenges = try JSONDecoder().decode([Challenge].self, from: data)
        activeChallenges = challenges
        return challenges
    }
    
    func createChallenge(userId: String, challenge: Challenge) async throws -> Challenge {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/gamification/challenges")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.httpBody = try JSONEncoder().encode(challenge)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 201 else {
            throw GamificationError.challengeCreationFailed
        }
        
        return try JSONDecoder().decode(Challenge.self, from: data)
    }
    
    func updateChallengeProgress(challengeId: String, progress: Double) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/gamification/challenges/\(challengeId)/progress")!
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = ["progress": progress]
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw GamificationError.challengeUpdateFailed
        }
    }
    
    func completeChallenge(challengeId: String) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/gamification/challenges/\(challengeId)/complete")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw GamificationError.challengeCompletionFailed
        }
    }
    
    // MARK: - Achievement Management
    
    func getUserAchievements(userId: String) async throws -> [Achievement] {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/gamification/achievements/\(userId)")!
        let (data, _) = try await session.data(from: url)
        
        let achievements = try JSONDecoder().decode([Achievement].self, from: data)
        self.achievements = achievements
        return achievements
    }
    
    func checkAndUnlockAchievements(userId: String) async throws -> [Achievement] {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/gamification/achievements/\(userId)/check")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw GamificationError.achievementCheckFailed
        }
        
        return try JSONDecoder().decode([Achievement].self, from: data)
    }
    
    // MARK: - Leaderboard
    
    func getLeaderboard(limit: Int = 50) async throws -> [LeaderboardEntry] {
        isLoading = true
        defer { isLoading = false }
        
        var components = URLComponents(string: "\(baseURL)/api/gamification/leaderboard")!
        components.queryItems = [URLQueryItem(name: "limit", value: "\(limit)")]
        
        let url = components.url!
        let (data, _) = try await session.data(from: url)
        
        return try JSONDecoder().decode([LeaderboardEntry].self, from: data)
    }
    
    // MARK: - AI-Powered Features
    
    func generatePersonalizedChallenges(userId: String, userProfile: UserProfile) async throws -> [Challenge] {
        isLoading = true
        defer { isLoading = false }
        
        let url = URL(string: "\(baseURL)/api/gamification/challenges/generate")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody = [
            "user_id": userId,
            "user_profile": [
                "age": userProfile.age ?? 0,
                "income": userProfile.income ?? 0,
                "risk_tolerance": userProfile.riskTolerance?.rawValue ?? "medium",
                "merchant": userProfile.informalTrader,
                "location": userProfile.location ?? ""
            ]
        ] as [String: Any]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw GamificationError.challengeGenerationFailed
        }
        
        return try JSONDecoder().decode([Challenge].self, from: data)
    }
    
    // MARK: - Event Tracking
    
    func trackEvent(event: GamificationEvent) async throws {
        let url = URL(string: "\(baseURL)/api/gamification/events")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.httpBody = try JSONEncoder().encode(event)
        
        let (_, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 201 else {
            throw GamificationError.eventTrackingFailed
        }
    }
    
    // MARK: - Helper Methods
    
    func calculateLevel(points: Int) -> Int {
        // Level calculation: each level requires 1000 points more than the previous
        var level = 1
        var requiredPoints = 1000
        
        while points >= requiredPoints {
            level += 1
            requiredPoints += 1000
        }
        
        return level
    }
    
    func getPointsToNextLevel(points: Int) -> Int {
        let currentLevel = calculateLevel(points: points)
        let nextLevelPoints = currentLevel * 1000
        return nextLevelPoints - points
    }
    
    func getLevelProgress(points: Int) -> Double {
        let currentLevel = calculateLevel(points: points)
        let currentLevelStart = (currentLevel - 1) * 1000
        let currentLevelEnd = currentLevel * 1000
        let progress = Double(points - currentLevelStart) / Double(currentLevelEnd - currentLevelStart)
        return min(progress, 1.0)
    }
}

// MARK: - Error Types

enum GamificationError: LocalizedError {
    case pointsUpdateFailed
    case challengeCreationFailed
    case challengeUpdateFailed
    case challengeCompletionFailed
    case achievementCheckFailed
    case challengeGenerationFailed
    case eventTrackingFailed
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .pointsUpdateFailed:
            return "Failed to update points"
        case .challengeCreationFailed:
            return "Failed to create challenge"
        case .challengeUpdateFailed:
            return "Failed to update challenge progress"
        case .challengeCompletionFailed:
            return "Failed to complete challenge"
        case .achievementCheckFailed:
            return "Failed to check achievements"
        case .challengeGenerationFailed:
            return "Failed to generate personalized challenges"
        case .eventTrackingFailed:
            return "Failed to track event"
        case .networkError:
            return "Network error occurred"
        }
    }
}
