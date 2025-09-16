import Foundation
import SwiftUI

// MARK: - Financial Literacy Calendar Service
@MainActor
class FinancialLiteracyCalendarService: ObservableObject {
    
    // MARK: - Published Properties
    @Published var currentCalendar: FinancialLiteracyCalendar?
    @Published var upcomingEvents: [CalendarEvent] = []
    @Published var completedEvents: [CalendarEvent] = []
    @Published var userProgress: UserProgress = UserProgress()
    @Published var personalizedRecommendations: [Recommendation] = []
    
    // MARK: - Private Properties
    private let userProfile: UserProfile
    private let calendarGenerator: CalendarGenerator
    private let contentProvider: ContentProvider
    private let progressTracker: ProgressTracker
    
    // MARK: - Initialization
    init(userProfile: UserProfile) {
        self.userProfile = userProfile
        self.calendarGenerator = CalendarGenerator()
        self.contentProvider = ContentProvider()
        self.progressTracker = ProgressTracker()
        
        generatePersonalizedCalendar()
    }
    
    // MARK: - Public Methods
    
    /// Generates a personalized financial literacy calendar based on user profile
    func generatePersonalizedCalendar() {
        currentCalendar = calendarGenerator.generateCalendar(for: userProfile)
        updateUpcomingEvents()
        generateRecommendations()
    }
    
    /// Updates calendar based on user's current financial situation
    func updateCalendar() {
        generatePersonalizedCalendar()
    }
    
    /// Marks an event as completed and updates progress
    func completeEvent(_ event: CalendarEvent) {
        completedEvents.append(event)
        progressTracker.recordCompletion(event)
        updateUserProgress()
        generateRecommendations()
    }
    
    /// Gets events for a specific date
    func getEvents(for date: Date) -> [CalendarEvent] {
        return currentCalendar?.events.filter { Calendar.current.isDate($0.scheduledDate, inSameDayAs: date) } ?? []
    }
    
    /// Gets events for a specific week
    func getEvents(for week: Date) -> [CalendarEvent] {
        let calendar = Calendar.current
        let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: week)?.start ?? week
        let endOfWeek = calendar.date(byAdding: .day, value: 6, to: startOfWeek) ?? week
        
        return currentCalendar?.events.filter { event in
            event.scheduledDate >= startOfWeek && event.scheduledDate <= endOfWeek
        } ?? []
    }
    
    /// Gets events for a specific month
    func getEvents(for month: Date) -> [CalendarEvent] {
        let calendar = Calendar.current
        let startOfMonth = calendar.dateInterval(of: .month, for: month)?.start ?? month
        let endOfMonth = calendar.dateInterval(of: .month, for: month)?.end ?? month
        
        return currentCalendar?.events.filter { event in
            event.scheduledDate >= startOfMonth && event.scheduledDate < endOfMonth
        } ?? []
    }
    
    // MARK: - Private Methods
    
    private func updateUpcomingEvents() {
        let now = Date()
        upcomingEvents = currentCalendar?.events.filter { $0.scheduledDate > now } ?? []
    }
    
    private func updateUserProgress() {
        userProgress = progressTracker.calculateProgress(completedEvents: completedEvents, totalEvents: currentCalendar?.events.count ?? 0)
    }
    
    private func generateRecommendations() {
        personalizedRecommendations = contentProvider.generateRecommendations(
            for: userProfile,
            progress: userProgress,
            completedEvents: completedEvents
        )
    }
}

// MARK: - Calendar Generator
class CalendarGenerator {
    
    func generateCalendar(for userProfile: UserProfile) -> FinancialLiteracyCalendar {
        let events = generateEvents(for: userProfile)
        let learningPath = determineLearningPath(for: userProfile)
        
        return FinancialLiteracyCalendar(
            userProfile: userProfile,
            learningPath: learningPath,
            events: events,
            startDate: Date(),
            endDate: Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
        )
    }
    
    private func generateEvents(for userProfile: UserProfile) -> [CalendarEvent] {
        var events: [CalendarEvent] = []
        
        // Generate daily micro-learning events
        events.append(contentsOf: generateDailyEvents(for: userProfile))
        
        // Generate weekly deep-dive sessions
        events.append(contentsOf: generateWeeklyEvents(for: userProfile))
        
        // Generate monthly strategic planning sessions
        events.append(contentsOf: generateMonthlyEvents(for: userProfile))
        
        // Generate quarterly comprehensive reviews
        events.append(contentsOf: generateQuarterlyEvents(for: userProfile))
        
        // Generate contextual events based on user circumstances
        events.append(contentsOf: generateContextualEvents(for: userProfile))
        
        return events.sorted { $0.scheduledDate < $1.scheduledDate }
    }
    
    private func generateDailyEvents(for userProfile: UserProfile) -> [CalendarEvent] {
        var events: [CalendarEvent] = []
        let calendar = Calendar.current
        let startDate = Date()
        
        for i in 0..<365 {
            guard let date = calendar.date(byAdding: .day, value: i, to: startDate) else { continue }
            
            let content = getDailyContent(for: userProfile, date: date)
            let event = CalendarEvent(
                id: UUID().uuidString,
                title: content.title,
                description: content.description,
                type: .daily,
                duration: content.duration,
                scheduledDate: date,
                content: content,
                priority: .medium,
                isCompleted: false
            )
            events.append(event)
        }
        
        return events
    }
    
    private func generateWeeklyEvents(for userProfile: UserProfile) -> [CalendarEvent] {
        var events: [CalendarEvent] = []
        let calendar = Calendar.current
        let startDate = Date()
        
        for i in 0..<52 {
            guard let date = calendar.date(byAdding: .weekOfYear, value: i, to: startDate) else { continue }
            
            let content = getWeeklyContent(for: userProfile, week: i)
            let event = CalendarEvent(
                id: UUID().uuidString,
                title: content.title,
                description: content.description,
                type: .weekly,
                duration: content.duration,
                scheduledDate: date,
                content: content,
                priority: .high,
                isCompleted: false
            )
            events.append(event)
        }
        
        return events
    }
    
    private func generateMonthlyEvents(for userProfile: UserProfile) -> [CalendarEvent] {
        var events: [CalendarEvent] = []
        let calendar = Calendar.current
        let startDate = Date()
        
        for i in 0..<12 {
            guard let date = calendar.date(byAdding: .month, value: i, to: startDate) else { continue }
            
            let content = getMonthlyContent(for: userProfile, month: i)
            let event = CalendarEvent(
                id: UUID().uuidString,
                title: content.title,
                description: content.description,
                type: .monthly,
                duration: content.duration,
                scheduledDate: date,
                content: content,
                priority: .high,
                isCompleted: false
            )
            events.append(event)
        }
        
        return events
    }
    
    private func generateQuarterlyEvents(for userProfile: UserProfile) -> [CalendarEvent] {
        var events: [CalendarEvent] = []
        let calendar = Calendar.current
        let startDate = Date()
        
        for i in 0..<4 {
            guard let date = calendar.date(byAdding: .month, value: i * 3, to: startDate) else { continue }
            
            let content = getQuarterlyContent(for: userProfile, quarter: i)
            let event = CalendarEvent(
                id: UUID().uuidString,
                title: content.title,
                description: content.description,
                type: .quarterly,
                duration: content.duration,
                scheduledDate: date,
                content: content,
                priority: .high,
                isCompleted: false
            )
            events.append(event)
        }
        
        return events
    }
    
    private func generateContextualEvents(for userProfile: UserProfile) -> [CalendarEvent] {
        var events: [CalendarEvent] = []
        
        // Add events based on user's financial calendar
        if let payday = userProfile.payday {
            events.append(createPaydayEvent(payday: payday))
        }
        
        // Add events based on user's goals
        for goal in userProfile.financialGoals {
            events.append(contentsOf: createGoalBasedEvents(goal: goal))
        }
        
        // Add events based on user's circumstances
        events.append(contentsOf: createCircumstanceBasedEvents(userProfile: userProfile))
        
        return events
    }
    
    private func determineLearningPath(for userProfile: UserProfile) -> LearningPath {
        switch userProfile.circumstances {
        case .unemployed:
            return .unemployed
        case .student:
            return .student
        case .informalEconomy:
            return .informalEconomy
        case .rural:
            return .rural
        case .smallBusiness:
            return .smallBusiness
        case .employed:
            return .employed
        case .retired:
            return .retired
        }
    }
    
    // MARK: - Content Generation Methods
    
    private func getDailyContent(for userProfile: UserProfile, date: Date) -> CalendarContent {
        let contentProvider = ContentProvider()
        return contentProvider.getDailyContent(for: userProfile, date: date)
    }
    
    private func getWeeklyContent(for userProfile: UserProfile, week: Int) -> CalendarContent {
        let contentProvider = ContentProvider()
        return contentProvider.getWeeklyContent(for: userProfile, week: week)
    }
    
    private func getMonthlyContent(for userProfile: UserProfile, month: Int) -> CalendarContent {
        let contentProvider = ContentProvider()
        return contentProvider.getMonthlyContent(for: userProfile, month: month)
    }
    
    private func getQuarterlyContent(for userProfile: UserProfile, quarter: Int) -> CalendarContent {
        let contentProvider = ContentProvider()
        return contentProvider.getQuarterlyContent(for: userProfile, quarter: quarter)
    }
    
    private func createPaydayEvent(payday: Date) -> CalendarEvent {
        let content = CalendarContent(
            title: "Payday Financial Planning",
            description: "Plan your budget allocation and savings for this pay period",
            duration: 15,
            contentType: .interactive,
            difficulty: .beginner,
            topics: ["Budgeting", "Savings", "Expense Planning"],
            resources: ["Budget Calculator", "Savings Goal Tracker"],
            learningObjectives: ["Allocate income effectively", "Set savings targets", "Plan expenses"]
        )
        
        return CalendarEvent(
            id: UUID().uuidString,
            title: content.title,
            description: content.description,
            type: .contextual,
            duration: content.duration,
            scheduledDate: payday,
            content: content,
            priority: .high,
            isCompleted: false
        )
    }
    
    private func createGoalBasedEvents(goal: FinancialGoal) -> [CalendarEvent] {
        var events: [CalendarEvent] = []
        
        // Create milestone events for the goal
        let milestones = calculateMilestones(for: goal)
        
        for milestone in milestones {
            let content = CalendarContent(
                title: "\(goal.name) - Milestone Check",
                description: "Review progress toward your \(goal.name) goal",
                duration: 20,
                contentType: .assessment,
                difficulty: .intermediate,
                topics: [goal.category.rawValue, "Progress Tracking"],
                resources: ["Goal Tracker", "Progress Calculator"],
                learningObjectives: ["Assess goal progress", "Adjust strategy if needed", "Stay motivated"]
            )
            
            let event = CalendarEvent(
                id: UUID().uuidString,
                title: content.title,
                description: content.description,
                type: .contextual,
                duration: content.duration,
                scheduledDate: milestone.date,
                content: content,
                priority: .high,
                isCompleted: false
            )
            events.append(event)
        }
        
        return events
    }
    
    private func createCircumstanceBasedEvents(userProfile: UserProfile) -> [CalendarEvent] {
        var events: [CalendarEvent] = []
        
        switch userProfile.circumstances {
        case .unemployed:
            events.append(contentsOf: createUnemploymentEvents())
        case .student:
            events.append(contentsOf: createStudentEvents())
        case .informalEconomy:
            events.append(contentsOf: createInformalEconomyEvents())
        case .rural:
            events.append(contentsOf: createRuralEvents())
        case .smallBusiness:
            events.append(contentsOf: createSmallBusinessEvents())
        case .employed:
            events.append(contentsOf: createEmployedEvents())
        case .retired:
            events.append(contentsOf: createRetirementEvents())
        }
        
        return events
    }
    
    private func calculateMilestones(for goal: FinancialGoal) -> [Milestone] {
        // Calculate milestones based on goal timeline and amount
        let totalMonths = goal.timelineInMonths
        let milestoneCount = min(totalMonths / 3, 4) // Max 4 milestones
        
        var milestones: [Milestone] = []
        
        for i in 1...milestoneCount {
            let monthOffset = (totalMonths * i) / milestoneCount
            let date = Calendar.current.date(byAdding: .month, value: monthOffset, to: Date()) ?? Date()
            let targetAmount = (goal.targetAmount * Double(i)) / Double(milestoneCount)
            
            let milestone = Milestone(
                id: UUID().uuidString,
                name: "\(goal.name) - \(i * 25)% Complete",
                targetAmount: targetAmount,
                date: date,
                isCompleted: false
            )
            milestones.append(milestone)
        }
        
        return milestones
    }
    
    // MARK: - Circumstance-Specific Event Creation
    
    private func createUnemploymentEvents() -> [CalendarEvent] {
        // Implementation for unemployment-specific events
        return []
    }
    
    private func createStudentEvents() -> [CalendarEvent] {
        // Implementation for student-specific events
        return []
    }
    
    private func createInformalEconomyEvents() -> [CalendarEvent] {
        // Implementation for informal economy-specific events
        return []
    }
    
    private func createRuralEvents() -> [CalendarEvent] {
        // Implementation for rural-specific events
        return []
    }
    
    private func createSmallBusinessEvents() -> [CalendarEvent] {
        // Implementation for small business-specific events
        return []
    }
    
    private func createEmployedEvents() -> [CalendarEvent] {
        // Implementation for employed-specific events
        return []
    }
    
    private func createRetirementEvents() -> [CalendarEvent] {
        // Implementation for retirement-specific events
        return []
    }
}

// MARK: - Content Provider
class ContentProvider {
    
    func getDailyContent(for userProfile: UserProfile, date: Date) -> CalendarContent {
        let topics = getDailyTopics(for: userProfile, date: date)
        let title = getDailyTitle(for: userProfile, date: date)
        let description = getDailyDescription(for: userProfile, date: date)
        
        return CalendarContent(
            title: title,
            description: description,
            duration: 5,
            contentType: .microLearning,
            difficulty: .beginner,
            topics: topics,
            resources: getDailyResources(for: userProfile),
            learningObjectives: getDailyObjectives(for: userProfile)
        )
    }
    
    func getWeeklyContent(for userProfile: UserProfile, week: Int) -> CalendarContent {
        let topics = getWeeklyTopics(for: userProfile, week: week)
        let title = getWeeklyTitle(for: userProfile, week: week)
        let description = getWeeklyDescription(for: userProfile, week: week)
        
        return CalendarContent(
            title: title,
            description: description,
            duration: 30,
            contentType: .deepDive,
            difficulty: .intermediate,
            topics: topics,
            resources: getWeeklyResources(for: userProfile),
            learningObjectives: getWeeklyObjectives(for: userProfile)
        )
    }
    
    func getMonthlyContent(for userProfile: UserProfile, month: Int) -> CalendarContent {
        let topics = getMonthlyTopics(for: userProfile, month: month)
        let title = getMonthlyTitle(for: userProfile, month: month)
        let description = getMonthlyDescription(for: userProfile, month: month)
        
        return CalendarContent(
            title: title,
            description: description,
            duration: 60,
            contentType: .strategicPlanning,
            difficulty: .advanced,
            topics: topics,
            resources: getMonthlyResources(for: userProfile),
            learningObjectives: getMonthlyObjectives(for: userProfile)
        )
    }
    
    func getQuarterlyContent(for userProfile: UserProfile, quarter: Int) -> CalendarContent {
        let topics = getQuarterlyTopics(for: userProfile, quarter: quarter)
        let title = getQuarterlyTitle(for: userProfile, quarter: quarter)
        let description = getQuarterlyDescription(for: userProfile, quarter: quarter)
        
        return CalendarContent(
            title: title,
            description: description,
            duration: 90,
            contentType: .comprehensiveReview,
            difficulty: .advanced,
            topics: topics,
            resources: getQuarterlyResources(for: userProfile),
            learningObjectives: getQuarterlyObjectives(for: userProfile)
        )
    }
    
    func generateRecommendations(for userProfile: UserProfile, progress: UserProgress, completedEvents: [CalendarEvent]) -> [Recommendation] {
        var recommendations: [Recommendation] = []
        
        // Generate recommendations based on progress
        if progress.completionRate < 0.3 {
            recommendations.append(Recommendation(
                id: UUID().uuidString,
                title: "Increase Learning Frequency",
                description: "Consider setting aside more time for financial education",
                type: .behavioral,
                priority: .high,
                actionItems: ["Set daily reminders", "Join study groups", "Use mobile learning"]
            ))
        }
        
        // Generate recommendations based on user profile
        switch userProfile.circumstances {
        case .unemployed:
            recommendations.append(Recommendation(
                id: UUID().uuidString,
                title: "Focus on Job Search Skills",
                description: "Enhance your employability with financial skills",
                type: .educational,
                priority: .high,
                actionItems: ["Complete resume building module", "Practice interview skills", "Network with professionals"]
            ))
        case .student:
            recommendations.append(Recommendation(
                id: UUID().uuidString,
                title: "Plan for Post-Graduation",
                description: "Prepare for the transition to working life",
                type: .planning,
                priority: .medium,
                actionItems: ["Create post-graduation budget", "Research career options", "Build professional network"]
            ))
        default:
            break
        }
        
        return recommendations
    }
    
    // MARK: - Content Generation Helper Methods
    
    private func getDailyTopics(for userProfile: UserProfile, date: Date) -> [String] {
        let topics = [
            "Financial Tips", "Market Updates", "Spending Awareness",
            "Goal Progress", "Security Tips", "Budgeting", "Saving",
            "Investment Basics", "Credit Management", "Tax Planning"
        ]
        
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        let topicIndex = dayOfYear % topics.count
        
        return [topics[topicIndex]]
    }
    
    private func getDailyTitle(for userProfile: UserProfile, date: Date) -> String {
        let topics = getDailyTopics(for: userProfile, date: date)
        return "Daily Financial Tip: \(topics.first ?? "General")"
    }
    
    private func getDailyDescription(for userProfile: UserProfile, date: Date) -> String {
        return "Quick financial tip to help you make better money decisions today"
    }
    
    private func getDailyResources(for userProfile: UserProfile) -> [String] {
        return ["Quick Tip Card", "Daily Quiz", "Progress Tracker"]
    }
    
    private func getDailyObjectives(for userProfile: UserProfile) -> [String] {
        return ["Learn one new financial concept", "Apply tip to daily life", "Track progress"]
    }
    
    // Weekly content methods
    private func getWeeklyTopics(for userProfile: UserProfile, week: Int) -> [String] {
        let weeklyTopics = [
            ["Budgeting Fundamentals", "Expense Tracking"],
            ["Savings Strategies", "Emergency Funds"],
            ["Credit Management", "Debt Reduction"],
            ["Investment Basics", "Risk Assessment"],
            ["Tax Planning", "Financial Goals"],
            ["Insurance Needs", "Estate Planning"],
            ["Retirement Planning", "Wealth Building"],
            ["Business Finance", "Entrepreneurship"],
            ["Digital Banking", "Mobile Money"],
            ["Financial Security", "Fraud Prevention"],
            ["Market Analysis", "Economic Trends"],
            ["Personal Branding", "Career Development"]
        ]
        
        let topicIndex = week % weeklyTopics.count
        return weeklyTopics[topicIndex]
    }
    
    private func getWeeklyTitle(for userProfile: UserProfile, week: Int) -> String {
        let topics = getWeeklyTopics(for: userProfile, week: week)
        return "Weekly Deep Dive: \(topics.joined(separator: " & "))"
    }
    
    private func getWeeklyDescription(for userProfile: UserProfile, week: Int) -> String {
        return "Comprehensive exploration of key financial concepts with practical applications"
    }
    
    private func getWeeklyResources(for userProfile: UserProfile) -> [String] {
        return ["Interactive Tutorial", "Case Studies", "Practice Exercises", "Assessment Quiz"]
    }
    
    private func getWeeklyObjectives(for userProfile: UserProfile) -> [String] {
        return ["Master key concepts", "Apply knowledge practically", "Complete exercises", "Assess understanding"]
    }
    
    // Monthly content methods
    private func getMonthlyTopics(for userProfile: UserProfile, month: Int) -> [String] {
        let monthlyTopics = [
            ["Annual Budget Review", "Goal Setting"],
            ["Tax Preparation", "Financial Health Check"],
            ["Investment Review", "Portfolio Rebalancing"],
            ["Insurance Review", "Risk Assessment"],
            ["Retirement Planning", "Estate Planning"],
            ["Business Planning", "Growth Strategies"],
            ["Debt Management", "Credit Improvement"],
            ["Savings Optimization", "Emergency Planning"],
            ["Market Analysis", "Economic Planning"],
            ["Career Development", "Income Optimization"],
            ["Holiday Planning", "Year-End Review"],
            ["New Year Planning", "Goal Setting"]
        ]
        
        let topicIndex = month % monthlyTopics.count
        return monthlyTopics[topicIndex]
    }
    
    private func getMonthlyTitle(for userProfile: UserProfile, month: Int) -> String {
        let topics = getMonthlyTopics(for: userProfile, month: month)
        return "Monthly Strategic Planning: \(topics.joined(separator: " & "))"
    }
    
    private func getMonthlyDescription(for userProfile: UserProfile, month: Int) -> String {
        return "Strategic financial planning session to review progress and plan ahead"
    }
    
    private func getMonthlyResources(for userProfile: UserProfile) -> [String] {
        return ["Strategic Planning Tool", "Progress Dashboard", "Goal Tracker", "Action Planner"]
    }
    
    private func getMonthlyObjectives(for userProfile: UserProfile) -> [String] {
        return ["Review financial progress", "Set new goals", "Adjust strategies", "Plan next steps"]
    }
    
    // Quarterly content methods
    private func getQuarterlyTopics(for userProfile: UserProfile, quarter: Int) -> [String] {
        let quarterlyTopics = [
            ["Comprehensive Financial Assessment", "Annual Goal Review"],
            ["Investment Portfolio Review", "Risk Management"],
            ["Tax Strategy Optimization", "Estate Planning"],
            ["Retirement Planning Review", "Wealth Building Strategy"]
        ]
        
        let topicIndex = quarter % quarterlyTopics.count
        return quarterlyTopics[topicIndex]
    }
    
    private func getQuarterlyTitle(for userProfile: UserProfile, quarter: Int) -> String {
        let topics = getQuarterlyTopics(for: userProfile, quarter: quarter)
        return "Quarterly Comprehensive Review: \(topics.joined(separator: " & "))"
    }
    
    private func getQuarterlyDescription(for userProfile: UserProfile, quarter: Int) -> String {
        return "Comprehensive review of your financial situation and strategic planning for the future"
    }
    
    private func getQuarterlyResources(for userProfile: UserProfile) -> [String] {
        return ["Comprehensive Assessment", "Strategic Planning Tool", "Progress Report", "Action Plan"]
    }
    
    private func getQuarterlyObjectives(for userProfile: UserProfile) -> [String] {
        return ["Complete financial assessment", "Review and adjust strategies", "Set new objectives", "Create action plan"]
    }
}

// MARK: - Progress Tracker
class ProgressTracker {
    
    func recordCompletion(_ event: CalendarEvent) {
        // Record event completion in user's progress
        // This would typically save to a database or user defaults
    }
    
    func calculateProgress(completedEvents: [CalendarEvent], totalEvents: Int) -> UserProgress {
        let completionRate = totalEvents > 0 ? Double(completedEvents.count) / Double(totalEvents) : 0.0
        
        let streak = calculateStreak(completedEvents: completedEvents)
        let points = calculatePoints(completedEvents: completedEvents)
        let level = calculateLevel(points: points)
        
        return UserProgress(
            completionRate: completionRate,
            streak: streak,
            points: points,
            level: level,
            badges: generateBadges(completedEvents: completedEvents),
            lastUpdated: Date()
        )
    }
    
    private func calculateStreak(completedEvents: [CalendarEvent]) -> Int {
        // Calculate current streak of completed events
        let sortedEvents = completedEvents.sorted { $0.scheduledDate > $1.scheduledDate }
        var streak = 0
        let calendar = Calendar.current
        
        for event in sortedEvents {
            if calendar.isDateInToday(event.scheduledDate) || 
               calendar.isDateInYesterday(event.scheduledDate) {
                streak += 1
            } else {
                break
            }
        }
        
        return streak
    }
    
    private func calculatePoints(completedEvents: [CalendarEvent]) -> Int {
        return completedEvents.reduce(0) { total, event in
            total + event.points
        }
    }
    
    private func calculateLevel(points: Int) -> Int {
        return (points / 100) + 1
    }
    
    private func generateBadges(completedEvents: [CalendarEvent]) -> [Badge] {
        var badges: [Badge] = []
        
        if completedEvents.count >= 7 {
            badges.append(Badge(id: "week_streak", name: "Week Warrior", description: "Completed 7 days of learning"))
        }
        
        if completedEvents.count >= 30 {
            badges.append(Badge(id: "month_streak", name: "Monthly Master", description: "Completed 30 days of learning"))
        }
        
        return badges
    }
}

// MARK: - Data Models

struct FinancialLiteracyCalendar {
    let userProfile: UserProfile
    let learningPath: LearningPath
    let events: [CalendarEvent]
    let startDate: Date
    let endDate: Date
}

struct CalendarEvent: Identifiable {
    let id: String
    let title: String
    let description: String
    let type: EventType
    let duration: Int // in minutes
    let scheduledDate: Date
    let content: CalendarContent
    let priority: Priority
    let isCompleted: Bool
    
    var points: Int {
        switch type {
        case .daily: return 10
        case .weekly: return 50
        case .monthly: return 100
        case .quarterly: return 200
        case .contextual: return 25
        }
    }
}

struct CalendarContent {
    let title: String
    let description: String
    let duration: Int
    let contentType: ContentType
    let difficulty: Difficulty
    let topics: [String]
    let resources: [String]
    let learningObjectives: [String]
}

struct UserProgress {
    let completionRate: Double
    let streak: Int
    let points: Int
    let level: Int
    let badges: [Badge]
    let lastUpdated: Date
}

struct Recommendation: Identifiable {
    let id: String
    let title: String
    let description: String
    let type: RecommendationType
    let priority: Priority
    let actionItems: [String]
}

struct Badge: Identifiable {
    let id: String
    let name: String
    let description: String
}

struct Milestone {
    let id: String
    let name: String
    let targetAmount: Double
    let date: Date
    let isCompleted: Bool
}

// MARK: - Enums

enum EventType {
    case daily
    case weekly
    case monthly
    case quarterly
    case contextual
}

enum ContentType {
    case microLearning
    case deepDive
    case strategicPlanning
    case comprehensiveReview
    case interactive
    case assessment
}

enum Difficulty {
    case beginner
    case intermediate
    case advanced
}

enum Priority {
    case low
    case medium
    case high
}

enum RecommendationType {
    case educational
    case behavioral
    case planning
    case product
}

enum LearningPath {
    case unemployed
    case student
    case informalEconomy
    case rural
    case smallBusiness
    case employed
    case retired
}

enum UserCircumstances {
    case unemployed
    case student
    case informalEconomy
    case rural
    case smallBusiness
    case employed
    case retired
}

enum FinancialGoalCategory: String {
    case emergency = "Emergency Fund"
    case home = "Home Purchase"
    case education = "Education"
    case retirement = "Retirement"
    case business = "Business"
    case travel = "Travel"
    case other = "Other"
}

// MARK: - User Profile Model
struct UserProfile {
    let id: String
    let name: String
    let age: Int
    let income: Double
    let employmentStatus: UserCircumstances
    let location: String
    let educationLevel: String
    let financialExperience: String
    let currentProducts: [String]
    let financialGoals: [FinancialGoal]
    let riskTolerance: String
    let digitalLiteracy: String
    let payday: Date?
    let transactionFrequency: String
    let spendingPatterns: String
    let savingBehavior: String
    let learningPreferences: [String]
}

struct FinancialGoal {
    let id: String
    let name: String
    let category: FinancialGoalCategory
    let targetAmount: Double
    let currentAmount: Double
    let timelineInMonths: Int
    let priority: Priority
    let isActive: Bool
}
