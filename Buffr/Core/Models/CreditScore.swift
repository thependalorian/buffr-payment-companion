import Foundation

/// CreditScore model representing user's creditworthiness and financial health
struct CreditScore: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let score: Int
    let maxScore: Int
    let category: CreditCategory
    let factors: [CreditFactor]
    let lastUpdated: Date
    let nextUpdate: Date
    let aiInsights: [String]
    let recommendations: [String]
    
    enum CodingKeys: String, CodingKey {
        case id, userId, score, maxScore, category, factors
        case lastUpdated = "last_updated"
        case nextUpdate = "next_update"
        case aiInsights = "ai_insights"
        case recommendations
    }
}

/// Credit score categories based on score ranges
enum CreditCategory: String, Codable, CaseIterable {
    case excellent = "excellent"
    case good = "good"
    case fair = "fair"
    case poor = "poor"
    case veryPoor = "very_poor"
    
    var displayName: String {
        switch self {
        case .excellent: return "Excellent"
        case .good: return "Good"
        case .fair: return "Fair"
        case .poor: return "Poor"
        case .veryPoor: return "Very Poor"
        }
    }
    
    var color: String {
        switch self {
        case .excellent: return "green"
        case .good: return "blue"
        case .fair: return "yellow"
        case .poor: return "orange"
        case .veryPoor: return "red"
        }
    }
    
    var range: String {
        switch self {
        case .excellent: return "800-850"
        case .good: return "700-799"
        case .fair: return "600-699"
        case .poor: return "500-599"
        case .veryPoor: return "300-499"
        }
    }
}

/// Individual factors that contribute to credit score
struct CreditFactor: Codable, Identifiable {
    let id: UUID
    let name: String
    let description: String
    let impact: FactorImpact
    let weight: Double
    let currentValue: Double
    let targetValue: Double
    let trend: TrendDirection
    let lastUpdated: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, impact, weight
        case currentValue = "current_value"
        case targetValue = "target_value"
        case trend
        case lastUpdated = "last_updated"
    }
}

/// Impact level of a credit factor
enum FactorImpact: String, Codable {
    case high = "high"
    case medium = "medium"
    case low = "low"
    
    var displayName: String {
        switch self {
        case .high: return "High Impact"
        case .medium: return "Medium Impact"
        case .low: return "Low Impact"
        }
    }
}

/// Trend direction for credit factors
enum TrendDirection: String, Codable {
    case improving = "improving"
    case stable = "stable"
    case declining = "declining"
    
    var displayName: String {
        switch self {
        case .improving: return "Improving"
        case .stable: return "Stable"
        case .declining: return "Declining"
        }
    }
    
    var icon: String {
        switch self {
        case .improving: return "arrow.up"
        case .stable: return "minus"
        case .declining: return "arrow.down"
        }
    }
}

/// Credit score history for tracking changes over time
struct CreditScoreHistory: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let score: Int
    let category: CreditCategory
    let date: Date
    let factors: [CreditFactor]
    let notes: String?
    
    enum CodingKeys: String, CodingKey {
        case id, userId, score, category, date, factors, notes
    }
}

/// Credit score improvement plan
struct CreditImprovementPlan: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let targetScore: Int
    let targetDate: Date
    let actions: [ImprovementAction]
    let estimatedImpact: Int
    let priority: Priority
    let status: PlanStatus
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, userId, targetScore = "target_score"
        case targetDate = "target_date"
        case actions, estimatedImpact = "estimated_impact"
        case priority, status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

/// Individual action in credit improvement plan
struct ImprovementAction: Codable, Identifiable {
    let id: UUID
    let title: String
    let description: String
    let category: ActionCategory
    let priority: Priority
    let estimatedImpact: Int
    let deadline: Date?
    let status: ActionStatus
    let completedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, title, description, category, priority
        case estimatedImpact = "estimated_impact"
        case deadline, status
        case completedAt = "completed_at"
    }
}

/// Categories of improvement actions
enum ActionCategory: String, Codable, CaseIterable {
    case paymentHistory = "payment_history"
    case creditUtilization = "credit_utilization"
    case creditHistory = "credit_history"
    case newCredit = "new_credit"
    case creditMix = "credit_mix"
    case financialBehavior = "financial_behavior"
    
    var displayName: String {
        switch self {
        case .paymentHistory: return "Payment History"
        case .creditUtilization: return "Credit Utilization"
        case .creditHistory: return "Credit History"
        case .newCredit: return "New Credit"
        case .creditMix: return "Credit Mix"
        case .financialBehavior: return "Financial Behavior"
        }
    }
}

/// Priority levels for actions and plans
enum Priority: String, Codable, CaseIterable {
    case high = "high"
    case medium = "medium"
    case low = "low"
    
    var displayName: String {
        switch self {
        case .high: return "High Priority"
        case .medium: return "Medium Priority"
        case .low: return "Low Priority"
        }
    }
}

/// Status of improvement plans
enum PlanStatus: String, Codable, CaseIterable {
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

/// Status of individual actions
enum ActionStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case inProgress = "in_progress"
    case completed = "completed"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .inProgress: return "In Progress"
        case .completed: return "Completed"
        case .cancelled: return "Cancelled"
        }
    }
}
