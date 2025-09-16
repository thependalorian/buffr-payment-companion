import Foundation

/// Gamification model for user engagement and rewards
struct Gamification: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let totalPoints: Int
    let level: Int
    let experience: Int
    let experienceToNextLevel: Int
    let achievements: [Achievement]
    let badges: [Badge]
    let challenges: [Challenge]
    let rewards: [Reward]
    let streak: Streak
    let lastUpdated: Date
    
    enum CodingKeys: String, CodingKey {
        case id, userId, totalPoints = "total_points"
        case level, experience
        case experienceToNextLevel = "experience_to_next_level"
        case achievements, badges, challenges, rewards, streak
        case lastUpdated = "last_updated"
    }
    
    var levelProgress: Double {
        guard experienceToNextLevel > 0 else { return 1.0 }
        return Double(experience) / Double(experienceToNextLevel)
    }
    
    var nextLevelPoints: Int {
        return experienceToNextLevel - experience
    }
}

/// User achievements
struct Achievement: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let title: String
    let description: String
    let category: AchievementCategory
    let points: Int
    let icon: String
    let rarity: Rarity
    let unlockedAt: Date
    let progress: Int
    let target: Int
    let isUnlocked: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, userId, title, description, category, points, icon, rarity
        case unlockedAt = "unlocked_at"
        case progress, target
        case isUnlocked = "is_unlocked"
    }
    
    var progressPercentage: Double {
        guard target > 0 else { return 0 }
        return min(Double(progress) / Double(target), 1.0)
    }
}

/// Categories of achievements
enum AchievementCategory: String, Codable, CaseIterable {
    case financial = "financial"
    case social = "social"
    case learning = "learning"
    case security = "security"
    case savings = "savings"
    case payments = "payments"
    case loans = "loans"
    case streak = "streak"
    case exploration = "exploration"
    
    var displayName: String {
        switch self {
        case .financial: return "Financial"
        case .social: return "Social"
        case .learning: return "Learning"
        case .security: return "Security"
        case .savings: return "Savings"
        case .payments: return "Payments"
        case .loans: return "Loans"
        case .streak: return "Streak"
        case .exploration: return "Exploration"
        }
    }
}

/// Rarity levels for achievements and rewards
enum Rarity: String, Codable, CaseIterable {
    case common = "common"
    case uncommon = "uncommon"
    case rare = "rare"
    case epic = "epic"
    case legendary = "legendary"
    
    var displayName: String {
        switch self {
        case .common: return "Common"
        case .uncommon: return "Uncommon"
        case .rare: return "Rare"
        case .epic: return "Epic"
        case .legendary: return "Legendary"
        }
    }
    
    var color: String {
        switch self {
        case .common: return "gray"
        case .uncommon: return "green"
        case .rare: return "blue"
        case .epic: return "purple"
        case .legendary: return "gold"
        }
    }
}

/// User badges
struct Badge: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let name: String
    let description: String
    let icon: String
    let category: BadgeCategory
    let rarity: Rarity
    let earnedAt: Date
    let isDisplayed: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, userId, name, description, icon, category, rarity
        case earnedAt = "earned_at"
        case isDisplayed = "is_displayed"
    }
}

/// Categories of badges
enum BadgeCategory: String, Codable, CaseIterable {
    case milestone = "milestone"
    case behavior = "behavior"
    case social = "social"
    case special = "special"
    case seasonal = "seasonal"
    
    var displayName: String {
        switch self {
        case .milestone: return "Milestone"
        case .behavior: return "Behavior"
        case .social: return "Social"
        case .special: return "Special"
        case .seasonal: return "Seasonal"
        }
    }
}

/// User challenges
struct Challenge: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let title: String
    let description: String
    let category: ChallengeCategory
    let type: ChallengeType
    let difficulty: Difficulty
    let points: Int
    let startDate: Date
    let endDate: Date
    let status: ChallengeStatus
    let progress: Int
    let target: Int
    let rewards: [Reward]
    let isActive: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, userId, title, description, category, type, difficulty, points
        case startDate = "start_date"
        case endDate = "end_date"
        case status, progress, target, rewards
        case isActive = "is_active"
    }
    
    var progressPercentage: Double {
        guard target > 0 else { return 0 }
        return min(Double(progress) / Double(target), 1.0)
    }
    
    var daysRemaining: Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: Date(), to: endDate).day ?? 0
        return max(days, 0)
    }
    
    var isExpired: Bool {
        return Date() > endDate
    }
}

/// Categories of challenges
enum ChallengeCategory: String, Codable, CaseIterable {
    case savings = "savings"
    case payments = "payments"
    case learning = "learning"
    case social = "social"
    case security = "security"
    case exploration = "exploration"
    
    var displayName: String {
        switch self {
        case .savings: return "Savings"
        case .payments: return "Payments"
        case .learning: return "Learning"
        case .social: return "Social"
        case .security: return "Security"
        case .exploration: return "Exploration"
        }
    }
}

/// Types of challenges
enum ChallengeType: String, Codable, CaseIterable {
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    case oneTime = "one_time"
    case streak = "streak"
    case social = "social"
    
    var displayName: String {
        switch self {
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .oneTime: return "One Time"
        case .streak: return "Streak"
        case .social: return "Social"
        }
    }
}

/// Difficulty levels
enum Difficulty: String, Codable, CaseIterable {
    case easy = "easy"
    case medium = "medium"
    case hard = "hard"
    case expert = "expert"
    
    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        case .expert: return "Expert"
        }
    }
    
    var color: String {
        switch self {
        case .easy: return "green"
        case .medium: return "yellow"
        case .hard: return "orange"
        case .expert: return "red"
        }
    }
}

/// Status of challenges
enum ChallengeStatus: String, Codable, CaseIterable {
    case active = "active"
    case completed = "completed"
    case failed = "failed"
    case expired = "expired"
    case paused = "paused"
    
    var displayName: String {
        switch self {
        case .active: return "Active"
        case .completed: return "Completed"
        case .failed: return "Failed"
        case .expired: return "Expired"
        case .paused: return "Paused"
        }
    }
}

/// Rewards for achievements and challenges
struct Reward: Codable, Identifiable {
    let id: UUID
    let title: String
    let description: String
    let type: RewardType
    let value: Double
    let currency: String?
    let points: Int
    let rarity: Rarity
    let icon: String
    let isClaimed: Bool
    let claimedAt: Date?
    let expiresAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, title, description, type, value, currency, points, rarity, icon
        case isClaimed = "is_claimed"
        case claimedAt = "claimed_at"
        case expiresAt = "expires_at"
    }
    
    var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }
}

/// Types of rewards
enum RewardType: String, Codable, CaseIterable {
    case points = "points"
    case cash = "cash"
    case discount = "discount"
    case badge = "badge"
    case achievement = "achievement"
    case unlock = "unlock"
    case bonus = "bonus"
    
    var displayName: String {
        switch self {
        case .points: return "Points"
        case .cash: return "Cash"
        case .discount: return "Discount"
        case .badge: return "Badge"
        case .achievement: return "Achievement"
        case .unlock: return "Unlock"
        case .bonus: return "Bonus"
        }
    }
}

/// User streak information
struct Streak: Codable {
    let current: Int
    let longest: Int
    let category: StreakCategory
    let lastActivity: Date
    let isActive: Bool
    
    enum CodingKeys: String, CodingKey {
        case current, longest, category
        case lastActivity = "last_activity"
        case isActive = "is_active"
    }
    
    var daysSinceLastActivity: Int {
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: lastActivity, to: Date()).day ?? 0
        return days
    }
}

/// Categories of streaks
enum StreakCategory: String, Codable, CaseIterable {
    case login = "login"
    case savings = "savings"
    case payments = "payments"
    case learning = "learning"
    case social = "social"
    
    var displayName: String {
        switch self {
        case .login: return "Login"
        case .savings: return "Savings"
        case .payments: return "Payments"
        case .learning: return "Learning"
        case .social: return "Social"
        }
    }
}

/// Leaderboard entry
struct LeaderboardEntry: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let username: String
    let avatar: String?
    let points: Int
    let level: Int
    let rank: Int
    let category: LeaderboardCategory
    let period: LeaderboardPeriod
    
    enum CodingKeys: String, CodingKey {
        case id, userId, username, avatar, points, level, rank, category, period
    }
}

/// Categories of leaderboards
enum LeaderboardCategory: String, Codable, CaseIterable {
    case overall = "overall"
    case savings = "savings"
    case payments = "payments"
    case learning = "learning"
    case social = "social"
    case challenges = "challenges"
    
    var displayName: String {
        switch self {
        case .overall: return "Overall"
        case .savings: return "Savings"
        case .payments: return "Payments"
        case .learning: return "Learning"
        case .social: return "Social"
        case .challenges: return "Challenges"
        }
    }
}

/// Time periods for leaderboards
enum LeaderboardPeriod: String, Codable, CaseIterable {
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    case yearly = "yearly"
    case allTime = "all_time"
    
    var displayName: String {
        switch self {
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .yearly: return "Yearly"
        case .allTime: return "All Time"
        }
    }
}

/// Gamification analytics
struct GamificationAnalytics: Codable {
    let totalUsers: Int
    let activeUsers: Int
    let averageLevel: Double
    let totalPointsAwarded: Int
    let achievementsUnlocked: Int
    let challengesCompleted: Int
    let rewardsClaimed: Int
    let engagementRate: Double
    let retentionRate: Double
    let categoryBreakdown: [String: Int]
    
    enum CodingKeys: String, CodingKey {
        case totalUsers = "total_users"
        case activeUsers = "active_users"
        case averageLevel = "average_level"
        case totalPointsAwarded = "total_points_awarded"
        case achievementsUnlocked = "achievements_unlocked"
        case challengesCompleted = "challenges_completed"
        case rewardsClaimed = "rewards_claimed"
        case engagementRate = "engagement_rate"
        case retentionRate = "retention_rate"
        case categoryBreakdown = "category_breakdown"
    }
}
