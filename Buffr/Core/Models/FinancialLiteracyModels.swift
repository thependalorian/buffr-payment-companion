import Foundation
import SwiftUI

// MARK: - User Profile Models
enum IncomeLevel: String, CaseIterable, Codable {
    case low = "Low (<N$5,000)"
    case middle = "Middle (N$5,000-N$15,000)"
    case high = "High (>N$15,000)"
    
    var displayName: String {
        return self.rawValue
    }
    
    var monthlyIncomeRange: ClosedRange<Double> {
        switch self {
        case .low:
            return 0...5000
        case .middle:
            return 5000...15000
        case .high:
            return 15000...Double.infinity
        }
    }
}

enum EmploymentStatus: String, CaseIterable, Codable {
    case employed = "Employed"
    case selfEmployed = "Self-Employed"
    case unemployed = "Unemployed"
    case student = "Student"
    case retired = "Retired"
    case merchant = "Merchant"
    
    var displayName: String {
        return self.rawValue
    }
}

enum FinancialExperience: String, CaseIterable, Codable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    
    var displayName: String {
        return self.rawValue
    }
    
    var description: String {
        switch self {
        case .beginner:
            return "New to financial planning and digital financial services"
        case .intermediate:
            return "Some experience with basic financial concepts and digital tools"
        case .advanced:
            return "Experienced with complex financial planning and digital financial services"
        }
    }
}

enum LearningPreference: String, CaseIterable, Codable {
    case visual = "Visual"
    case text = "Text"
    case interactive = "Interactive"
    case video = "Video"
    case audio = "Audio"
    
    var displayName: String {
        return self.rawValue
    }
    
    var icon: String {
        switch self {
        case .visual:
            return "eye"
        case .text:
            return "doc.text"
        case .interactive:
            return "hand.tap"
        case .video:
            return "play.rectangle"
        case .audio:
            return "speaker.wave.2"
        }
    }
}

struct UserProfile: Codable, Identifiable {
    let id: UUID
    var firstName: String
    var lastName: String
    var ageGroup: String
    var incomeLevel: IncomeLevel
    var employmentStatus: EmploymentStatus
    var location: String
    var financialExperience: FinancialExperience
    var financialGoals: [String]
    var learningPreferences: [LearningPreference]
    var lastActiveDate: Date
    var completedModules: [String]
    var currentGoals: [FinancialGoal]
    var preferredLanguage: String
    var isMerchant: Bool
    
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
    
    var displayName: String {
        return firstName.isEmpty ? "User" : firstName
    }
    
    init() {
        self.id = UUID()
        self.firstName = ""
        self.lastName = ""
        self.ageGroup = "18-25"
        self.incomeLevel = .low
        self.employmentStatus = .unemployed
        self.location = "Urban"
        self.financialExperience = .beginner
        self.financialGoals = []
        self.learningPreferences = [.interactive, .visual]
        self.lastActiveDate = Date()
        self.completedModules = []
        self.currentGoals = []
        self.preferredLanguage = "English"
        self.isMerchant = false
    }
    
    init(firstName: String, lastName: String, ageGroup: String, incomeLevel: IncomeLevel, employmentStatus: EmploymentStatus, location: String, financialExperience: FinancialExperience, learningPreferences: [LearningPreference], preferredLanguage: String = "English", isMerchant: Bool = false) {
        self.id = UUID()
        self.firstName = firstName
        self.lastName = lastName
        self.ageGroup = ageGroup
        self.incomeLevel = incomeLevel
        self.employmentStatus = employmentStatus
        self.location = location
        self.financialExperience = financialExperience
        self.financialGoals = []
        self.learningPreferences = learningPreferences
        self.lastActiveDate = Date()
        self.completedModules = []
        self.currentGoals = []
        self.preferredLanguage = preferredLanguage
        self.isMerchant = isMerchant
    }
}

struct FinancialGoal: Codable, Identifiable {
    let id: UUID
    var title: String
    var targetAmount: Double
    var currentAmount: Double
    var targetDate: Date
    var category: String
    var priority: GoalPriority
    var isCompleted: Bool
    var createdDate: Date
    var lastUpdatedDate: Date
    
    var progress: Double {
        guard targetAmount > 0 else { return 0 }
        return min(currentAmount / targetAmount, 1.0)
    }
    
    var progressPercentage: Int {
        return Int(progress * 100)
    }
    
    var daysRemaining: Int {
        let calendar = Calendar.current
        let today = Date()
        let components = calendar.dateComponents([.day], from: today, to: targetDate)
        return max(0, components.day ?? 0)
    }
    
    var isOverdue: Bool {
        return targetDate < Date() && !isCompleted
    }
    
    init(title: String, targetAmount: Double, targetDate: Date, category: String, priority: GoalPriority = .medium) {
        self.id = UUID()
        self.title = title
        self.targetAmount = targetAmount
        self.currentAmount = 0
        self.targetDate = targetDate
        self.category = category
        self.priority = priority
        self.isCompleted = false
        self.createdDate = Date()
        self.lastUpdatedDate = Date()
    }
}

enum GoalPriority: String, CaseIterable, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case urgent = "Urgent"
    
    var displayName: String {
        return self.rawValue
    }
    
    var color: Color {
        switch self {
        case .low:
            return .green
        case .medium:
            return .blue
        case .high:
            return .orange
        case .urgent:
            return .red
        }
    }
}

// MARK: - Content Models
struct LearningContent: Codable, Identifiable {
    let id: UUID
    let title: String
    let description: String
    let duration: TimeInterval // in minutes
    let difficulty: FinancialExperience
    let contentType: LearningPreference
    let topics: [String]
    let resourceURL: URL?
    let interactiveElements: [InteractiveElement]
    let language: String
    let isMerchantSpecific: Bool
    let namibianContext: Bool
    
    // Estimated read time for text content
    var estimatedReadTime: TimeInterval {
        // Simple calculation: 200 words per minute
        let wordCount = description.split(separator: " ").count
        return TimeInterval(wordCount) / 200.0 * 60.0
    }
    
    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    init(id: UUID = UUID(), title: String, description: String, duration: TimeInterval, difficulty: FinancialExperience, contentType: LearningPreference, topics: [String], resourceURL: URL? = nil, interactiveElements: [InteractiveElement] = [], language: String = "English", isMerchantSpecific: Bool = false, namibianContext: Bool = true) {
        self.id = id
        self.title = title
        self.description = description
        self.duration = duration
        self.difficulty = difficulty
        self.contentType = contentType
        self.topics = topics
        self.resourceURL = resourceURL
        self.interactiveElements = interactiveElements
        self.language = language
        self.isMerchantSpecific = isMerchantSpecific
        self.namibianContext = namibianContext
    }
}

struct InteractiveElement: Codable {
    let type: String // "calculator", "quiz", "simulation", "budget_planner"
    let data: [String: String]
    let title: String
    let description: String
    
    init(type: String, data: [String: String], title: String, description: String) {
        self.type = type
        self.data = data
        self.title = title
        self.description = description
    }
}

// MARK: - Calendar Event Models
enum CalendarEventType: String, CaseIterable, Codable {
    case dailyMicroLearning = "Daily Micro-Learning"
    case weeklyDeepDive = "Weekly Deep-Dive"
    case monthlyStrategic = "Monthly Strategic Planning"
    case quarterlyReview = "Quarterly Comprehensive Review"
    case seasonalEvent = "Seasonal Event"
    case behavioralTrigger = "Behavioral Trigger"
    case goalMilestone = "Goal Milestone"
    case taxEducation = "Tax Education"
    case merchantTraining = "Merchant Training"
    
    var displayName: String {
        return self.rawValue
    }
    
    var icon: String {
        switch self {
        case .dailyMicroLearning:
            return "sun.max"
        case .weeklyDeepDive:
            return "book"
        case .monthlyStrategic:
            return "chart.line.uptrend.xyaxis"
        case .quarterlyReview:
            return "chart.bar.doc.horizontal"
        case .seasonalEvent:
            return "calendar"
        case .behavioralTrigger:
            return "exclamationmark.triangle"
        case .goalMilestone:
            return "flag"
        case .taxEducation:
            return "doc.text.magnifyingglass"
        case .merchantTraining:
            return "storefront"
        }
    }
    
    var color: Color {
        switch self {
        case .dailyMicroLearning:
            return .blue
        case .weeklyDeepDive:
            return .green
        case .monthlyStrategic:
            return .orange
        case .quarterlyReview:
            return .purple
        case .seasonalEvent:
            return .red
        case .behavioralTrigger:
            return .yellow
        case .goalMilestone:
            return .pink
        case .taxEducation:
            return .indigo
        case .merchantTraining:
            return .brown
        }
    }
}

struct CalendarEvent: Codable, Identifiable {
    let id: UUID
    let title: String
    let type: CalendarEventType
    let scheduledDate: Date
    let duration: TimeInterval
    let content: LearningContent
    let userProfileFilters: [String: String]?
    var isCompleted: Bool
    var completionDate: Date?
    var userRating: Int? // 1-5 stars
    var notes: String?
    let isRecurring: Bool
    let recurrencePattern: RecurrencePattern?
    
    // Check if this event is relevant for a user profile
    func isRelevant(for profile: UserProfile) -> Bool {
        guard let filters = userProfileFilters else { return true }
        
        for (key, value) in filters {
            switch key {
            case "ageGroup":
                if profile.ageGroup != value { return false }
            case "incomeLevel":
                if profile.incomeLevel.rawValue != value { return false }
            case "employmentStatus":
                if profile.employmentStatus.rawValue != value { return false }
            case "financialExperience":
                if profile.financialExperience.rawValue != value { return false }
            case "isMerchant":
                if profile.isMerchant != (value == "true") { return false }
            case "location":
                if profile.location != value { return false }
            default:
                break
            }
        }
        
        return true
    }
    
    var formattedScheduledDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: scheduledDate)
    }
    
    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    init(id: UUID = UUID(), title: String, type: CalendarEventType, scheduledDate: Date, duration: TimeInterval, content: LearningContent, userProfileFilters: [String: String]? = nil, isCompleted: Bool = false, completionDate: Date? = nil, userRating: Int? = nil, notes: String? = nil, isRecurring: Bool = false, recurrencePattern: RecurrencePattern? = nil) {
        self.id = id
        self.title = title
        self.type = type
        self.scheduledDate = scheduledDate
        self.duration = duration
        self.content = content
        self.userProfileFilters = userProfileFilters
        self.isCompleted = isCompleted
        self.completionDate = completionDate
        self.userRating = userRating
        self.notes = notes
        self.isRecurring = isRecurring
        self.recurrencePattern = recurrencePattern
    }
}

struct RecurrencePattern: Codable {
    let frequency: RecurrenceFrequency
    let interval: Int
    let endDate: Date?
    let daysOfWeek: [Int]? // 1 = Sunday, 2 = Monday, etc.
    
    init(frequency: RecurrenceFrequency, interval: Int = 1, endDate: Date? = nil, daysOfWeek: [Int]? = nil) {
        self.frequency = frequency
        self.interval = interval
        self.endDate = endDate
        self.daysOfWeek = daysOfWeek
    }
}

enum RecurrenceFrequency: String, CaseIterable, Codable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
    case yearly = "Yearly"
    
    var displayName: String {
        return self.rawValue
    }
}

// MARK: - User Activity Tracking
struct UserActivity: Codable {
    var spendingAboveAverage: Bool
    var savingsRate: Double
    var recentTransactions: [Transaction]
    var lastLoginDate: Date
    var completedEvents: [CalendarEvent]
    var learningStreak: Int
    var totalLearningTime: TimeInterval
    var favoriteTopics: [String]
    var improvementAreas: [String]
    
    init() {
        self.spendingAboveAverage = false
        self.savingsRate = 0.0
        self.recentTransactions = []
        self.lastLoginDate = Date()
        self.completedEvents = []
        self.learningStreak = 0
        self.totalLearningTime = 0
        self.favoriteTopics = []
        self.improvementAreas = []
    }
}

struct Transaction: Codable, Identifiable {
    let id: UUID
    let amount: Double
    let category: String
    let date: Date
    let description: String
    let isIncome: Bool
    let merchantName: String?
    
    init(id: UUID = UUID(), amount: Double, category: String, date: Date, description: String, isIncome: Bool = false, merchantName: String? = nil) {
        self.id = id
        self.amount = amount
        self.category = category
        self.date = date
        self.description = description
        self.isIncome = isIncome
        self.merchantName = merchantName
    }
}

// MARK: - Progress Tracking
struct UserProgress: Codable {
    var completedEvents: Int
    var totalEvents: Int
    var completionPercentage: Double
    var currentStreak: Int
    var longestStreak: Int
    var totalLearningTime: TimeInterval
    var goalsCompleted: Int
    var totalGoals: Int
    var lastActivityDate: Date
    var achievements: [Achievement]
    
    init() {
        self.completedEvents = 0
        self.totalEvents = 0
        self.completionPercentage = 0.0
        self.currentStreak = 0
        self.longestStreak = 0
        self.totalLearningTime = 0
        self.goalsCompleted = 0
        self.totalGoals = 0
        self.lastActivityDate = Date()
        self.achievements = []
    }
    
    var goalsCompletionPercentage: Double {
        guard totalGoals > 0 else { return 0 }
        return Double(goalsCompleted) / Double(totalGoals)
    }
    
    var formattedTotalLearningTime: String {
        let hours = Int(totalLearningTime) / 3600
        let minutes = Int(totalLearningTime) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct Achievement: Codable, Identifiable {
    let id: UUID
    let title: String
    let description: String
    let icon: String
    let earnedDate: Date
    let category: AchievementCategory
    
    init(id: UUID = UUID(), title: String, description: String, icon: String, earnedDate: Date, category: AchievementCategory) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.earnedDate = earnedDate
        self.category = category
    }
}

enum AchievementCategory: String, CaseIterable, Codable {
    case learning = "Learning"
    case goals = "Goals"
    case consistency = "Consistency"
    case improvement = "Improvement"
    case community = "Community"
    
    var displayName: String {
        return self.rawValue
    }
    
    var color: Color {
        switch self {
        case .learning:
            return .blue
        case .goals:
            return .green
        case .consistency:
            return .orange
        case .improvement:
            return .purple
        case .community:
            return .pink
        }
    }
}
