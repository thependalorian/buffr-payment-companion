import Foundation

/// SavingsGoal model representing user's savings objectives and progress
struct SavingsGoal: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let title: String
    let description: String
    let targetAmount: Double
    let currentAmount: Double
    let currency: String
    let category: SavingsCategory
    let priority: Priority
    let targetDate: Date
    let status: GoalStatus
    let autoSave: Bool
    let autoSaveAmount: Double?
    let autoSaveFrequency: SaveFrequency?
    let milestones: [SavingsMilestone]
    let createdAt: Date
    let updatedAt: Date
    let completedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, userId, title, description
        case targetAmount = "target_amount"
        case currentAmount = "current_amount"
        case currency, category, priority
        case targetDate = "target_date"
        case status, autoSave = "auto_save"
        case autoSaveAmount = "auto_save_amount"
        case autoSaveFrequency = "auto_save_frequency"
        case milestones
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case completedAt = "completed_at"
    }
    
    /// Calculate progress percentage
    var progressPercentage: Double {
        guard targetAmount > 0 else { return 0 }
        return min(currentAmount / targetAmount, 1.0)
    }
    
    /// Calculate remaining amount
    var remainingAmount: Double {
        return max(targetAmount - currentAmount, 0)
    }
    
    /// Calculate days remaining
    var daysRemaining: Int {
        let calendar = Calendar.current
        let today = Date()
        let days = calendar.dateComponents([.day], from: today, to: targetDate).day ?? 0
        return max(days, 0)
    }
    
    /// Check if goal is on track
    var isOnTrack: Bool {
        let daysElapsed = Calendar.current.dateComponents([.day], from: createdAt, to: Date()).day ?? 1
        let totalDays = Calendar.current.dateComponents([.day], from: createdAt, to: targetDate).day ?? 1
        let expectedProgress = Double(daysElapsed) / Double(totalDays)
        return progressPercentage >= expectedProgress * 0.9 // 90% tolerance
    }
}

/// Categories of savings goals
enum SavingsCategory: String, Codable, CaseIterable {
    case emergency = "emergency"
    case vacation = "vacation"
    case education = "education"
    case home = "home"
    case vehicle = "vehicle"
    case wedding = "wedding"
    case retirement = "retirement"
    case business = "business"
    case health = "health"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .emergency: return "Emergency Fund"
        case .vacation: return "Vacation"
        case .education: return "Education"
        case .home: return "Home Purchase"
        case .vehicle: return "Vehicle"
        case .wedding: return "Wedding"
        case .retirement: return "Retirement"
        case .business: return "Business"
        case .health: return "Health"
        case .other: return "Other"
        }
    }
    
    var icon: String {
        switch self {
        case .emergency: return "exclamationmark.triangle"
        case .vacation: return "airplane"
        case .education: return "graduationcap"
        case .home: return "house"
        case .vehicle: return "car"
        case .wedding: return "heart"
        case .retirement: return "clock"
        case .business: return "briefcase"
        case .health: return "cross"
        case .other: return "star"
        }
    }
}

/// Status of savings goals
enum GoalStatus: String, Codable, CaseIterable {
    case active = "active"
    case completed = "completed"
    case paused = "paused"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .active: return "Active"
        case .completed: return "Completed"
        case .paused: return "Paused"
        case .cancelled: return "Cancelled"
        }
    }
}

/// Frequency of automatic savings
enum SaveFrequency: String, Codable, CaseIterable {
    case daily = "daily"
    case weekly = "weekly"
    case biweekly = "biweekly"
    case monthly = "monthly"
    case quarterly = "quarterly"
    
    var displayName: String {
        switch self {
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        case .biweekly: return "Bi-weekly"
        case .monthly: return "Monthly"
        case .quarterly: return "Quarterly"
        }
    }
    
    var daysInterval: Int {
        switch self {
        case .daily: return 1
        case .weekly: return 7
        case .biweekly: return 14
        case .monthly: return 30
        case .quarterly: return 90
        }
    }
}

/// Milestones within a savings goal
struct SavingsMilestone: Codable, Identifiable {
    let id: UUID
    let goalId: UUID
    let title: String
    let targetAmount: Double
    let achievedAt: Date?
    let reward: String?
    
    enum CodingKeys: String, CodingKey {
        case id, goalId = "goal_id"
        case title
        case targetAmount = "target_amount"
        case achievedAt = "achieved_at"
        case reward
    }
    
    var isAchieved: Bool {
        return achievedAt != nil
    }
}

/// Savings transaction record
struct SavingsTransaction: Codable, Identifiable {
    let id: UUID
    let goalId: UUID
    let userId: UUID
    let amount: Double
    let currency: String
    let type: TransactionType
    let source: TransactionSource
    let description: String
    let date: Date
    let balanceAfter: Double
    
    enum CodingKeys: String, CodingKey {
        case id, goalId = "goal_id"
        case userId = "user_id"
        case amount, currency, type, source, description, date
        case balanceAfter = "balance_after"
    }
}

/// Types of savings transactions
enum TransactionType: String, Codable, CaseIterable {
    case deposit = "deposit"
    case withdrawal = "withdrawal"
    case interest = "interest"
    case bonus = "bonus"
    case penalty = "penalty"
    
    var displayName: String {
        switch self {
        case .deposit: return "Deposit"
        case .withdrawal: return "Withdrawal"
        case .interest: return "Interest"
        case .bonus: return "Bonus"
        case .penalty: return "Penalty"
        }
    }
}

/// Sources of savings transactions
enum TransactionSource: String, Codable, CaseIterable {
    case manual = "manual"
    case autoSave = "auto_save"
    case transfer = "transfer"
    case cashback = "cashback"
    case reward = "reward"
    case system = "system"
    
    var displayName: String {
        switch self {
        case .manual: return "Manual"
        case .autoSave: return "Auto Save"
        case .transfer: return "Transfer"
        case .cashback: return "Cashback"
        case .reward: return "Reward"
        case .system: return "System"
        }
    }
}

/// Savings analytics and insights
struct SavingsAnalytics: Codable {
    let totalSaved: Double
    let totalGoals: Int
    let completedGoals: Int
    let activeGoals: Int
    let averageGoalAmount: Double
    let averageCompletionTime: Int // in days
    let monthlySavingsTrend: [MonthlySavingsData]
    let categoryBreakdown: [CategorySavingsData]
    let insights: [String]
    let recommendations: [String]
    
    enum CodingKeys: String, CodingKey {
        case totalSaved = "total_saved"
        case totalGoals = "total_goals"
        case completedGoals = "completed_goals"
        case activeGoals = "active_goals"
        case averageGoalAmount = "average_goal_amount"
        case averageCompletionTime = "average_completion_time"
        case monthlySavingsTrend = "monthly_savings_trend"
        case categoryBreakdown = "category_breakdown"
        case insights, recommendations
    }
}

/// Monthly savings data for trend analysis
struct MonthlySavingsData: Codable {
    let month: String
    let year: Int
    let amount: Double
    let goalsCreated: Int
    let goalsCompleted: Int
    
    enum CodingKeys: String, CodingKey {
        case month, year, amount
        case goalsCreated = "goals_created"
        case goalsCompleted = "goals_completed"
    }
}

/// Category-based savings breakdown
struct CategorySavingsData: Codable {
    let category: SavingsCategory
    let totalAmount: Double
    let goalCount: Int
    let averageAmount: Double
    
    enum CodingKeys: String, CodingKey {
        case category
        case totalAmount = "total_amount"
        case goalCount = "goal_count"
        case averageAmount = "average_amount"
    }
}
