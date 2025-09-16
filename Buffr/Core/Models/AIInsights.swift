import Foundation

/// AIInsights model for AI-powered financial recommendations and analysis
struct AIInsights: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let type: InsightType
    let category: InsightCategory
    let title: String
    let description: String
    let confidence: Double
    let priority: InsightPriority
    let actionable: Bool
    let actionItems: [ActionItem]
    let data: [String: AnyCodable]
    let generatedAt: Date
    let expiresAt: Date?
    let isRead: Bool
    let isDismissed: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, userId, type, category, title, description, confidence, priority, actionable
        case actionItems = "action_items"
        case data, generatedAt = "generated_at"
        case expiresAt = "expires_at"
        case isRead = "is_read"
        case isDismissed = "is_dismissed"
    }
}

/// Types of AI insights
enum InsightType: String, Codable, CaseIterable {
    case spending = "spending"
    case savings = "savings"
    case debt = "debt"
    case budget = "budget"
    case goal = "goal"
    case risk = "risk"
    case opportunity = "opportunity"
    case alert = "alert"
    case recommendation = "recommendation"
    
    var displayName: String {
        switch self {
        case .spending: return "Spending Analysis"
        case .savings: return "Savings Optimization"
        case .debt: return "Debt Management"
        case .budget: return "Budget Planning"
        case .goal: return "Goal Achievement"
        case .risk: return "Risk Assessment"
        case .opportunity: return "Opportunity"
        case .alert: return "Alert"
        case .recommendation: return "Recommendation"
        }
    }
    
    var icon: String {
        switch self {
        case .spending: return "chart.line.uptrend.xyaxis"
        case .savings: return "piggybank"
        case .debt: return "exclamationmark.triangle"
        case .budget: return "list.clipboard"
        case .goal: return "target"
        case .risk: return "shield"
        case .opportunity: return "lightbulb"
        case .alert: return "bell"
        case .recommendation: return "star"
        }
    }
}

/// Categories of insights
enum InsightCategory: String, Codable, CaseIterable {
    case financial = "financial"
    case behavioral = "behavioral"
    case personal = "personal"
    case security = "security"
    case educational = "educational"
    
    var displayName: String {
        switch self {
        case .financial: return "Financial"
        case .behavioral: return "Behavioral"
        case .personal: return "Personal"
        case .security: return "Security"
        case .educational: return "Educational"
        }
    }
}

/// Priority levels for insights
enum InsightPriority: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        case .critical: return "Critical"
        }
    }
    
    var color: String {
        switch self {
        case .low: return "gray"
        case .medium: return "blue"
        case .high: return "orange"
        case .critical: return "red"
        }
    }
}

/// Actionable items within insights
struct ActionItem: Codable, Identifiable {
    let id: UUID
    let title: String
    let description: String
    let type: ActionType
    let priority: ActionPriority
    let estimatedImpact: Double
    let estimatedTime: Int // in minutes
    let difficulty: Difficulty
    let isCompleted: Bool
    let completedAt: Date?
    let deepLink: String?
    
    enum CodingKeys: String, CodingKey {
        case id, title, description, type, priority
        case estimatedImpact = "estimated_impact"
        case estimatedTime = "estimated_time"
        case difficulty
        case isCompleted = "is_completed"
        case completedAt = "completed_at"
        case deepLink = "deep_link"
    }
}

/// Types of actions
enum ActionType: String, Codable, CaseIterable {
    case transfer = "transfer"
    case save = "save"
    case invest = "invest"
    case pay = "pay"
    case budget = "budget"
    case learn = "learn"
    case contact = "contact"
    case review = "review"
    case update = "update"
    
    var displayName: String {
        switch self {
        case .transfer: return "Transfer Money"
        case .save: return "Save Money"
        case .invest: return "Invest"
        case .pay: return "Make Payment"
        case .budget: return "Update Budget"
        case .learn: return "Learn More"
        case .contact: return "Contact Support"
        case .review: return "Review"
        case .update: return "Update Settings"
        }
    }
}

/// Priority levels for actions
enum ActionPriority: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case urgent = "urgent"
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        case .urgent: return "Urgent"
        }
    }
}

/// Difficulty levels for actions
enum Difficulty: String, Codable, CaseIterable {
    case easy = "easy"
    case medium = "medium"
    case hard = "hard"
    
    var displayName: String {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }
}

/// AI companion chat message
struct AICompanionMessage: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let content: String
    let type: MessageType
    let timestamp: Date
    let isFromUser: Bool
    let attachments: [MessageAttachment]?
    let suggestions: [String]?
    
    enum CodingKeys: String, CodingKey {
        case id, userId, content, type, timestamp
        case isFromUser = "is_from_user"
        case attachments, suggestions
    }
}

/// Types of messages
enum MessageType: String, Codable, CaseIterable {
    case text = "text"
    case image = "image"
    case document = "document"
    case link = "link"
    case suggestion = "suggestion"
    case insight = "insight"
    
    var displayName: String {
        switch self {
        case .text: return "Text"
        case .image: return "Image"
        case .document: return "Document"
        case .link: return "Link"
        case .suggestion: return "Suggestion"
        case .insight: return "Insight"
        }
    }
}

/// Message attachments
struct MessageAttachment: Codable, Identifiable {
    let id: UUID
    let type: AttachmentType
    let url: String
    let filename: String
    let size: Int
    let mimeType: String
    
    enum CodingKeys: String, CodingKey {
        case id, type, url, filename, size
        case mimeType = "mime_type"
    }
}

/// Types of attachments
enum AttachmentType: String, Codable, CaseIterable {
    case image = "image"
    case document = "document"
    case video = "video"
    case audio = "audio"
    
    var displayName: String {
        switch self {
        case .image: return "Image"
        case .document: return "Document"
        case .video: return "Video"
        case .audio: return "Audio"
        }
    }
}

/// AI model configuration
struct AIModelConfig: Codable {
    let modelName: String
    let version: String
    let parameters: [String: AnyCodable]
    let lastUpdated: Date
    let isActive: Bool
    
    enum CodingKeys: String, CodingKey {
        case modelName = "model_name"
        case version, parameters
        case lastUpdated = "last_updated"
        case isActive = "is_active"
    }
}

/// AI analytics and performance metrics
struct AIAnalytics: Codable {
    let totalInsights: Int
    let insightsByType: [InsightType: Int]
    let insightsByCategory: [InsightCategory: Int]
    let averageConfidence: Double
    let actionCompletionRate: Double
    let userSatisfactionScore: Double
    let responseTime: Double
    let accuracy: Double
    let lastUpdated: Date
    
    enum CodingKeys: String, CodingKey {
        case totalInsights = "total_insights"
        case insightsByType = "insights_by_type"
        case insightsByCategory = "insights_by_category"
        case averageConfidence = "average_confidence"
        case actionCompletionRate = "action_completion_rate"
        case userSatisfactionScore = "user_satisfaction_score"
        case responseTime = "response_time"
        case accuracy
        case lastUpdated = "last_updated"
    }
}

/// Helper for encoding/decoding Any type
struct AnyCodable: Codable {
    let value: Any
    
    init(_ value: Any) {
        self.value = value
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let intValue = try? container.decode(Int.self) {
            value = intValue
        } else if let doubleValue = try? container.decode(Double.self) {
            value = doubleValue
        } else if let stringValue = try? container.decode(String.self) {
            value = stringValue
        } else if let boolValue = try? container.decode(Bool.self) {
            value = boolValue
        } else if let arrayValue = try? container.decode([AnyCodable].self) {
            value = arrayValue.map { $0.value }
        } else if let dictValue = try? container.decode([String: AnyCodable].self) {
            value = dictValue.mapValues { $0.value }
        } else {
            throw DecodingError.typeMismatch(AnyCodable.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Unsupported type"))
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        if let intValue = value as? Int {
            try container.encode(intValue)
        } else if let doubleValue = value as? Double {
            try container.encode(doubleValue)
        } else if let stringValue = value as? String {
            try container.encode(stringValue)
        } else if let boolValue = value as? Bool {
            try container.encode(boolValue)
        } else if let arrayValue = value as? [Any] {
            try container.encode(arrayValue.map { AnyCodable($0) })
        } else if let dictValue = value as? [String: Any] {
            try container.encode(dictValue.mapValues { AnyCodable($0) })
        } else {
            throw EncodingError.invalidValue(value, EncodingError.Context(codingPath: encoder.codingPath, debugDescription: "Unsupported type"))
        }
    }
}
