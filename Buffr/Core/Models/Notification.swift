import Foundation

/// Notification model for user alerts and communications
struct Notification: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let title: String
    let message: String
    let type: NotificationType
    let category: NotificationCategory
    let priority: NotificationPriority
    let status: NotificationStatus
    let actionRequired: Bool
    let actionData: [String: String]?
    let deepLink: String?
    let scheduledFor: Date?
    let sentAt: Date?
    let readAt: Date?
    let createdAt: Date
    let expiresAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, userId, title, message, type, category, priority, status
        case actionRequired = "action_required"
        case actionData = "action_data"
        case deepLink = "deep_link"
        case scheduledFor = "scheduled_for"
        case sentAt = "sent_at"
        case readAt = "read_at"
        case createdAt = "created_at"
        case expiresAt = "expires_at"
    }
    
    var isRead: Bool {
        return readAt != nil
    }
    
    var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }
    
    var isScheduled: Bool {
        guard let scheduledFor = scheduledFor else { return false }
        return Date() < scheduledFor
    }
}

/// Types of notifications
enum NotificationType: String, Codable, CaseIterable {
    case push = "push"
    case inApp = "in_app"
    case email = "email"
    case sms = "sms"
    case system = "system"
    
    var displayName: String {
        switch self {
        case .push: return "Push Notification"
        case .inApp: return "In-App Notification"
        case .email: return "Email"
        case .sms: return "SMS"
        case .system: return "System Message"
        }
    }
}

/// Categories of notifications
enum NotificationCategory: String, Codable, CaseIterable {
    case transaction = "transaction"
    case payment = "payment"
    case loan = "loan"
    case savings = "savings"
    case security = "security"
    case promotion = "promotion"
    case reminder = "reminder"
    case achievement = "achievement"
    case system = "system"
    case support = "support"
    
    var displayName: String {
        switch self {
        case .transaction: return "Transaction"
        case .payment: return "Payment"
        case .loan: return "Loan"
        case .savings: return "Savings"
        case .security: return "Security"
        case .promotion: return "Promotion"
        case .reminder: return "Reminder"
        case .achievement: return "Achievement"
        case .system: return "System"
        case .support: return "Support"
        }
    }
    
    var icon: String {
        switch self {
        case .transaction: return "arrow.left.arrow.right"
        case .payment: return "creditcard"
        case .loan: return "banknote"
        case .savings: return "piggybank"
        case .security: return "shield"
        case .promotion: return "megaphone"
        case .reminder: return "bell"
        case .achievement: return "trophy"
        case .system: return "gear"
        case .support: return "questionmark.circle"
        }
    }
}

/// Priority levels for notifications
enum NotificationPriority: String, Codable, CaseIterable {
    case low = "low"
    case normal = "normal"
    case high = "high"
    case urgent = "urgent"
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .normal: return "Normal"
        case .high: return "High"
        case .urgent: return "Urgent"
        }
    }
    
    var color: String {
        switch self {
        case .low: return "gray"
        case .normal: return "blue"
        case .high: return "orange"
        case .urgent: return "red"
        }
    }
}

/// Status of notifications
enum NotificationStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case sent = "sent"
    case delivered = "delivered"
    case read = "read"
    case failed = "failed"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .sent: return "Sent"
        case .delivered: return "Delivered"
        case .read: return "Read"
        case .failed: return "Failed"
        case .cancelled: return "Cancelled"
        }
    }
}

/// Notification preferences for users
struct NotificationPreferences: Codable {
    let userId: UUID
    let pushEnabled: Bool
    let emailEnabled: Bool
    let smsEnabled: Bool
    let inAppEnabled: Bool
    let categories: [NotificationCategory: Bool]
    let quietHours: QuietHours?
    let frequency: NotificationFrequency
    let language: String
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case pushEnabled = "push_enabled"
        case emailEnabled = "email_enabled"
        case smsEnabled = "sms_enabled"
        case inAppEnabled = "in_app_enabled"
        case categories
        case quietHours = "quiet_hours"
        case frequency, language
        case updatedAt = "updated_at"
    }
}

/// Quiet hours configuration
struct QuietHours: Codable {
    let enabled: Bool
    let startTime: String // HH:mm format
    let endTime: String // HH:mm format
    let timezone: String
    let days: [Weekday]
    
    enum CodingKeys: String, CodingKey {
        case enabled
        case startTime = "start_time"
        case endTime = "end_time"
        case timezone, days
    }
}

/// Days of the week
enum Weekday: String, Codable, CaseIterable {
    case monday = "monday"
    case tuesday = "tuesday"
    case wednesday = "wednesday"
    case thursday = "thursday"
    case friday = "friday"
    case saturday = "saturday"
    case sunday = "sunday"
    
    var displayName: String {
        switch self {
        case .monday: return "Monday"
        case .tuesday: return "Tuesday"
        case .wednesday: return "Wednesday"
        case .thursday: return "Thursday"
        case .friday: return "Friday"
        case .saturday: return "Saturday"
        case .sunday: return "Sunday"
        }
    }
}

/// Notification frequency settings
enum NotificationFrequency: String, Codable, CaseIterable {
    case immediate = "immediate"
    case hourly = "hourly"
    case daily = "daily"
    case weekly = "weekly"
    case never = "never"
    
    var displayName: String {
        switch self {
        case .immediate: return "Immediate"
        case .hourly: return "Hourly"
        case .daily: return "Daily"
        case .weekly: return "Weekly"
        case .never: return "Never"
        }
    }
}

/// Notification template for system-generated notifications
struct NotificationTemplate: Codable, Identifiable {
    let id: UUID
    let name: String
    let title: String
    let message: String
    let category: NotificationCategory
    let priority: NotificationPriority
    let type: NotificationType
    let variables: [String]
    let isActive: Bool
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, title, message, category, priority, type, variables
        case isActive = "is_active"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

/// Notification analytics and metrics
struct NotificationAnalytics: Codable {
    let totalSent: Int
    let totalDelivered: Int
    let totalRead: Int
    let totalFailed: Int
    let deliveryRate: Double
    let readRate: Double
    let categoryBreakdown: [NotificationCategory: CategoryMetrics]
    let timeBreakdown: [String: Int] // hour -> count
    let deviceBreakdown: [String: Int] // device type -> count
    
    enum CodingKeys: String, CodingKey {
        case totalSent = "total_sent"
        case totalDelivered = "total_delivered"
        case totalRead = "total_read"
        case totalFailed = "total_failed"
        case deliveryRate = "delivery_rate"
        case readRate = "read_rate"
        case categoryBreakdown = "category_breakdown"
        case timeBreakdown = "time_breakdown"
        case deviceBreakdown = "device_breakdown"
    }
}

/// Metrics for notification categories
struct CategoryMetrics: Codable {
    let sent: Int
    let delivered: Int
    let read: Int
    let failed: Int
    let deliveryRate: Double
    let readRate: Double
    
    enum CodingKeys: String, CodingKey {
        case sent, delivered, read, failed
        case deliveryRate = "delivery_rate"
        case readRate = "read_rate"
    }
}
