//
//  BuffrPointsService.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import CoreData
import Combine

// MARK: - Enhanced Buffr Points Service (2025 Best Practices)
class BuffrPointsService: ObservableObject {
    // Core state
    @Published var currentPoints: Int = 0
    @Published var currentLevel: Int = 1
    @Published var pointsToNextLevel: Int = 100
    @Published var levelProgress: Double = 0.0
    
    // Gamification features
    @Published var badges: [Badge] = []
    @Published var streaks: [Streak] = []
    @Published var recentTransactions: [BuffrPointsTransaction] = []
    @Published var availableRewards: [Reward] = []
    @Published var activeChallenges: [Challenge] = []
    @Published var personalizedChallenges: [Challenge] = []
    @Published var financialEducationModules: [EducationModule] = []
    @Published var leaderboard: [LeaderboardEntry] = []
    
    // User behavior tracking
    @Published var userSegment: UserSegment = .newUser
    @Published var engagementScore: Double = 0.0
    @Published var lastActiveDate: Date = Date()
    
    // Animation states
    @Published var showingLevelUpAnimation = false
    @Published var newLevelReached: Int = 0
    
    private let context: NSManagedObjectContext
    private let apiClient = APIClient()
    private var cancellables = Set<AnyCancellable>()
    private let personalizationEngine = PersonalizationEngine()
    
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        setupPersonalization()
    }
    
    // MARK: - Initialization & Loading
    
    func loadUserState() {
        loadCurrentPoints()
        loadBadges()
        loadStreaks()
        loadFinancialEducationModules()
        fetchPersonalizedChallenges()
        loadLeaderboard()
        calculateUserSegment()
        calculateEngagementScore()
        
        Task {
            await syncWithBackend()
        }
    }
    
    // MARK: - Points Management
    
    func loadCurrentPoints() {
        // Load from local storage or use mock data
        currentPoints = 1250
        recalculateLevel()
        
        loadRecentTransactions()
        loadAvailableRewards()
        loadActiveChallenges()
    }
    
    func awardPoints(_ points: Int, source: String, description: String? = nil) {
        let oldLevel = currentLevel
        currentPoints += points
        
        recalculateLevel()
        
        // Check for level up
        if currentLevel > oldLevel {
            newLevelReached = currentLevel
            showingLevelUpAnimation = true
            
            // Unlock level badge
            unlockLevelBadge(level: currentLevel)
            
            // Award bonus points for leveling up
            let bonusPoints = currentLevel * 50
            currentPoints += bonusPoints
            createTransaction(points: bonusPoints, type: .bonus, source: "level_up_bonus", description: "Level \(currentLevel) bonus")
        }
        
        updateProgressMetrics()
        createTransaction(points: points, type: .earned, source: source, description: description)
        
        // Update streaks
        updateStreak(for: source)
        
        Task {
            await syncWithBackend()
        }
    }
    
    @discardableResult
    func spendPoints(_ points: Int, source: String, description: String? = nil) -> Bool {
        guard currentPoints >= points else {
            return false
        }
        
        currentPoints -= points
        recalculateLevel()
        updateProgressMetrics()
        
        createTransaction(points: -points, type: .spent, source: source, description: description)
        
        Task {
            await syncWithBackend()
        }
        
        return true
    }
    
    // MARK: - Level Calculations
    
    private func recalculateLevel() {
        currentLevel = calculateLevel(from: currentPoints)
    }
    
    private func calculateLevel(from totalPoints: Int) -> Int {
        var level = 1
        var cumulative = 0
        
        while true {
            let needed = pointsForLevel(level + 1)
            if totalPoints < needed { break }
            level += 1
        }
        return max(1, level)
    }
    
    private func pointsForLevel(_ level: Int) -> Int {
        switch level {
        case 1: return 0
        case 2: return 100
        case 3: return 300
        case 4: return 600
        case 5: return 1000
        case 6: return 1500
        case 7: return 2100
        case 8: return 2800
        case 9: return 3600
        case 10: return 4500
        default:
            // Exponential growth for higher levels
            let base = 4500
            let extra = level - 10
            return base + (extra * extra * 100)
        }
    }
    
    private func updateProgressMetrics() {
        pointsToNextLevel = calculatePointsToNextLevel()
        levelProgress = calculateLevelProgress()
    }
    
    private func calculatePointsToNextLevel() -> Int {
        let nextLevel = currentLevel + 1
        let nextLevelPts = pointsForLevel(nextLevel)
        return max(0, nextLevelPts - currentPoints)
    }
    
    private func calculateLevelProgress() -> Double {
        let currentLevelPts = pointsForLevel(currentLevel)
        let nextLevelPts = pointsForLevel(currentLevel + 1)
        guard nextLevelPts > currentLevelPts else { return 1.0 }
        return Double(currentPoints - currentLevelPts) / Double(nextLevelPts - currentLevelPts)
    }
    
    // MARK: - Badges & Achievements
    
    private func loadBadges() {
        badges = [
            Badge(id: UUID(), title: "First Steps", description: "Complete your profile", icon: "person.circle.fill", isUnlocked: true, unlockedAt: Date(timeIntervalSinceNow: -86400), category: .onboarding),
            Badge(id: UUID(), title: "Saver", description: "Save 1,000 points", icon: "banknote.fill", isUnlocked: currentPoints >= 1000, unlockedAt: currentPoints >= 1000 ? Date() : nil, category: .financial),
            Badge(id: UUID(), title: "Streak Master", description: "7-day activity streak", icon: "flame.fill", isUnlocked: false, unlockedAt: nil, category: .engagement),
            Badge(id: UUID(), title: "Educated", description: "Complete 5 financial modules", icon: "graduationcap.fill", isUnlocked: false, unlockedAt: nil, category: .education)
        ]
    }
    
    private func unlockLevelBadge(level: Int) {
        let milestoneLevels = [5, 10, 15, 20, 25]
        if milestoneLevels.contains(level) {
            let badgeTitle = "Level \(level) Achiever"
            if !badges.contains(where: { $0.title == badgeTitle }) {
                let badge = Badge(
                    id: UUID(),
                    title: badgeTitle,
                    description: "Reached level \(level)",
                    icon: "star.fill",
                    isUnlocked: true,
                    unlockedAt: Date(),
                    category: .milestone
                )
                badges.append(badge)
                saveContext()
            }
        }
    }
    
    // MARK: - Streaks
    
    private func loadStreaks() {
        streaks = [
            Streak(id: UUID(), type: .dailyLogin, currentCount: 5, bestCount: 12, lastActivity: Date()),
            Streak(id: UUID(), type: .savings, currentCount: 3, bestCount: 8, lastActivity: Date(timeIntervalSinceNow: -86400)),
            Streak(id: UUID(), type: .education, currentCount: 0, bestCount: 5, lastActivity: Date(timeIntervalSinceNow: -172800))
        ]
    }
    
    private func updateStreak(for source: String) {
        let streakType: StreakType
        switch source {
        case "daily_login", "app_open":
            streakType = .dailyLogin
        case "savings_goal", "deposit":
            streakType = .savings
        case "education_module", "quiz_completion":
            streakType = .education
        default:
            return
        }
        
        if let index = streaks.firstIndex(where: { $0.type == streakType }) {
            let today = Calendar.current.startOfDay(for: Date())
            let lastActivity = Calendar.current.startOfDay(for: streaks[index].lastActivity)
            
            if today > lastActivity {
                if today.timeIntervalSince(lastActivity) <= 86400 * 2 { // Within 2 days
                    streaks[index].currentCount += 1
                } else {
                    streaks[index].currentCount = 1 // Reset streak
                }
                streaks[index].lastActivity = Date()
                
                if streaks[index].currentCount > streaks[index].bestCount {
                    streaks[index].bestCount = streaks[index].currentCount
                }
            }
        }
    }
    
    // MARK: - Challenges & Personalization
    
    private func loadActiveChallenges() {
        activeChallenges = [
            Challenge(
                id: UUID(),
                title: "Daily Saver",
                description: "Save N$50 today",
                pointsReward: 50,
                progress: 0.3,
                isCompleted: false,
                expiresAt: Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date(),
                category: .financial,
                difficulty: .easy
            ),
            Challenge(
                id: UUID(),
                title: "Weekly Budget Master",
                description: "Stay within budget for 7 days",
                pointsReward: 200,
                progress: 0.6,
                isCompleted: false,
                expiresAt: Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date(),
                category: .financial,
                difficulty: .medium
            ),
            Challenge(
                id: UUID(),
                title: "Transaction Tracker",
                description: "Log 10 transactions this week",
                pointsReward: 100,
                progress: 0.8,
                isCompleted: false,
                expiresAt: Calendar.current.date(byAdding: .day, value: 2, to: Date()) ?? Date(),
                category: .engagement,
                difficulty: .easy
            )
        ]
    }
    
    private func fetchPersonalizedChallenges() {
        // Personalized challenges based on user behavior
        personalizedChallenges = personalizationEngine.generatePersonalizedChallenges(
            for: userSegment,
            currentLevel: currentLevel,
            engagementScore: engagementScore
        )
    }
    
    func completeChallenge(_ challenge: Challenge) {
        guard !challenge.isCompleted else { return }
        
        awardPoints(challenge.pointsReward, source: "challenge_completion", description: "Completed: \(challenge.title)")
        
        if let index = activeChallenges.firstIndex(where: { $0.id == challenge.id }) {
            activeChallenges[index].isCompleted = true
        } else if let index = personalizedChallenges.firstIndex(where: { $0.id == challenge.id }) {
            personalizedChallenges[index].isCompleted = true
        }
        
        // Check for challenge completion badges
        checkChallengeCompletionBadges()
    }
    
    // MARK: - Financial Education
    
    private func loadFinancialEducationModules() {
        financialEducationModules = [
            EducationModule(
                id: UUID(),
                title: "Budgeting Basics",
                description: "Learn how to create and stick to a budget",
                pointsReward: 100,
                isCompleted: false,
                estimatedTimeMinutes: 10,
                difficulty: .beginner,
                category: .budgeting
            ),
            EducationModule(
                id: UUID(),
                title: "Understanding Credit",
                description: "Learn about credit scores and how to improve them",
                pointsReward: 150,
                isCompleted: false,
                estimatedTimeMinutes: 15,
                difficulty: .intermediate,
                category: .credit
            ),
            EducationModule(
                id: UUID(),
                title: "Investment Fundamentals",
                description: "Introduction to investing and building wealth",
                pointsReward: 200,
                isCompleted: false,
                estimatedTimeMinutes: 20,
                difficulty: .advanced,
                category: .investing
            )
        ]
    }
    
    func completeEducationModule(_ module: EducationModule) {
        awardPoints(module.pointsReward, source: "education_completion", description: "Completed: \(module.title)")
        
        if let index = financialEducationModules.firstIndex(where: { $0.id == module.id }) {
            financialEducationModules[index].isCompleted = true
        }
        
        // Check for education badges
        checkEducationBadges()
    }
    
    // MARK: - Rewards
    
    private func loadAvailableRewards() {
        availableRewards = [
            Reward(
                id: UUID(),
                title: "Fee Waiver",
                description: "Waive next transaction fee",
                pointsCost: 100,
                category: .financial,
                isAvailable: true
            ),
            Reward(
                id: UUID(),
                title: "Premium Support",
                description: "24/7 priority support",
                pointsCost: 500,
                category: .service,
                isAvailable: true
            ),
            Reward(
                id: UUID(),
                title: "Advanced Analytics",
                description: "Access to premium financial analytics",
                pointsCost: 1000,
                category: .financial,
                isAvailable: currentLevel >= 5
            ),
            Reward(
                id: UUID(),
                title: "Exclusive Event",
                description: "Invitation to Buffr community event",
                pointsCost: 2000,
                category: .social,
                isAvailable: currentLevel >= 10
            )
        ]
    }
    
    func redeemReward(_ reward: Reward) -> Bool {
        guard canAffordReward(reward) && reward.isAvailable else { return false }
        return spendPoints(reward.pointsCost, source: "reward_redemption", description: "Redeemed: \(reward.title)")
    }
    
    // MARK: - Leaderboard
    
    private func loadLeaderboard() {
        leaderboard = [
            LeaderboardEntry(id: UUID(), username: "SavingsPro", points: 5000, level: 12, rank: 1),
            LeaderboardEntry(id: UUID(), username: "BudgetMaster", points: 4200, level: 10, rank: 2),
            LeaderboardEntry(id: UUID(), username: "FinanceGuru", points: 3800, level: 9, rank: 3),
            LeaderboardEntry(id: UUID(), username: "You", points: currentPoints, level: currentLevel, rank: 4)
        ]
    }
    
    // MARK: - User Segmentation & Personalization
    
    private func calculateUserSegment() {
        if currentPoints < 500 {
            userSegment = .newUser
        } else if currentPoints < 2000 {
            userSegment = .activeUser
        } else if currentPoints < 5000 {
            userSegment = .engagedUser
        } else {
            userSegment = .powerUser
        }
    }
    
    private func calculateEngagementScore() {
        let recentActivity = recentTransactions.filter { 
            $0.createdAt.timeIntervalSinceNow > -86400 * 7 // Last 7 days
        }
        let educationCompleted = financialEducationModules.filter { $0.isCompleted }.count
        let challengesCompleted = activeChallenges.filter { $0.isCompleted }.count
        
        engagementScore = Double(recentActivity.count + educationCompleted * 2 + challengesCompleted * 3) / 10.0
        engagementScore = min(engagementScore, 1.0)
    }
    
    private func setupPersonalization() {
        // Setup personalization engine with user preferences
        personalizationEngine.configure(for: userSegment)
    }
    
    // MARK: - Badge Checking
    
    private func checkChallengeCompletionBadges() {
        let completedChallenges = activeChallenges.filter { $0.isCompleted }.count + 
                                 personalizedChallenges.filter { $0.isCompleted }.count
        
        if completedChallenges >= 5 && !badges.contains(where: { $0.title == "Challenge Champion" }) {
            let badge = Badge(
                id: UUID(),
                title: "Challenge Champion",
                description: "Complete 5 challenges",
                icon: "trophy.fill",
                isUnlocked: true,
                unlockedAt: Date(),
                category: .achievement
            )
            badges.append(badge)
        }
    }
    
    private func checkEducationBadges() {
        let completedModules = financialEducationModules.filter { $0.isCompleted }.count
        
        if completedModules >= 3 && !badges.contains(where: { $0.title == "Financial Scholar" }) {
            let badge = Badge(
                id: UUID(),
                title: "Financial Scholar",
                description: "Complete 3 education modules",
                icon: "graduationcap.fill",
                isUnlocked: true,
                unlockedAt: Date(),
                category: .education
            )
            badges.append(badge)
        }
    }
    
    // MARK: - Transactions
    
    private func createTransaction(points: Int, type: TransactionType, source: String, description: String?) {
        let transaction = BuffrPointsTransaction(context: context)
        transaction.id = UUID()
        transaction.points = points
        transaction.type = type.rawValue
        transaction.source = source
        transaction.transactionDescription = description ?? (type == .earned ? "Earned from \(source)" : "Spent on \(source)")
        transaction.createdAt = Date()
        
        recentTransactions.insert(transaction, at: 0)
        if recentTransactions.count > 20 {
            recentTransactions = Array(recentTransactions.prefix(20))
        }
        
        saveContext()
    }
    
    private func loadRecentTransactions() {
        let request: NSFetchRequest<BuffrPointsTransaction> = BuffrPointsTransaction.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        request.fetchLimit = 20
        
        do {
            recentTransactions = try context.fetch(request)
        } catch {
            print("Error loading transactions: \(error)")
        }
    }
    
    // MARK: - Backend Synchronization
    
    private func syncWithBackend() async {
        let request = BuffrPointsRequest(
            points: currentPoints,
            level: currentLevel,
            totalEarned: totalEarnedPoints(),
            totalSpent: totalSpentPoints(),
            unlockedBadges: badges.filter { $0.isUnlocked }.map { $0.id },
            userSegment: userSegment.rawValue,
            engagementScore: engagementScore
        )
        
        do {
            let response = try await apiClient.syncBuffrPoints(request)
            
            // Update local state from backend
            currentPoints = response.points
            currentLevel = response.level
            
            // Sync badges if needed
            if let remoteBadges = response.unlockedBadges {
                syncBadgesFromBackend(remoteBadges)
            }
            
        } catch {
            print("Sync error: \(error)")
        }
    }
    
    private func syncBadgesFromBackend(_ remoteBadgeIds: [UUID]) {
        for badgeId in remoteBadgeIds {
            if !badges.contains(where: { $0.id == badgeId }) {
                // Create badge from backend data
                let badge = Badge(
                    id: badgeId,
                    title: "Remote Badge",
                    description: "Unlocked remotely",
                    icon: "star.fill",
                    isUnlocked: true,
                    unlockedAt: Date(),
                    category: .achievement
                )
                badges.append(badge)
            }
        }
    }
    
    private func totalEarnedPoints() -> Int {
        recentTransactions.filter { $0.points > 0 }.reduce(0) { $0 + $1.points }
    }
    
    private func totalSpentPoints() -> Int {
        recentTransactions.filter { $0.points < 0 }.reduce(0) { $0 + (-$1.points) }
    }
    
    // MARK: - Utility Methods
    
    func getCurrentLevelBenefits() -> [String] {
        switch currentLevel {
        case 1...4:
            return ["Basic rewards access", "Transaction history", "Basic challenges"]
        case 5...9:
            return ["Premium rewards", "Priority support", "Advanced analytics", "Personalized challenges"]
        case 10...14:
            return ["Exclusive events", "Advanced analytics", "Personal advisor", "VIP support"]
        default:
            return ["VIP status", "All premium features", "Direct CEO access", "Exclusive perks"]
        }
    }
    
    func canAffordReward(_ reward: Reward) -> Bool {
        return currentPoints >= reward.pointsCost
    }
    
    func getPointsHistory(days: Int = 30) -> [BuffrPointsTransaction] {
        let request: NSFetchRequest<BuffrPointsTransaction> = BuffrPointsTransaction.fetchRequest()
        let fromDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        request.predicate = NSPredicate(format: "createdAt >= %@", fromDate as NSDate)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error getting history: \(error)")
            return []
        }
    }
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            print("Error saving context: \(error)")
        }
    }
}

// MARK: - Supporting Types

enum TransactionType: String, CaseIterable {
    case earned = "earned"
    case spent = "spent"
    case bonus = "bonus"
}

enum UserSegment: String, CaseIterable {
    case newUser = "new_user"
    case activeUser = "active_user"
    case engagedUser = "engaged_user"
    case powerUser = "power_user"
}

enum BadgeCategory: String, CaseIterable {
    case onboarding = "onboarding"
    case financial = "financial"
    case engagement = "engagement"
    case education = "education"
    case milestone = "milestone"
    case achievement = "achievement"
}

enum StreakType: String, CaseIterable {
    case dailyLogin = "daily_login"
    case savings = "savings"
    case education = "education"
}

enum ChallengeCategory: String, CaseIterable {
    case financial = "financial"
    case engagement = "engagement"
    case education = "education"
    case social = "social"
}

enum ChallengeDifficulty: String, CaseIterable {
    case easy = "easy"
    case medium = "medium"
    case hard = "hard"
}

enum EducationCategory: String, CaseIterable {
    case budgeting = "budgeting"
    case credit = "credit"
    case investing = "investing"
    case savings = "savings"
}

enum EducationDifficulty: String, CaseIterable {
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
}

struct Badge: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let icon: String
    var isUnlocked: Bool
    var unlockedAt: Date?
    let category: BadgeCategory
}

struct Streak: Identifiable, Codable {
    let id: UUID
    let type: StreakType
    var currentCount: Int
    var bestCount: Int
    var lastActivity: Date
}

struct Reward: Identifiable, Codable {
    enum Category: String, CaseIterable {
        case financial = "financial"
        case service = "service"
        case social = "social"
        case education = "education"
    }
    
    let id: UUID
    let title: String
    let description: String
    let pointsCost: Int
    let category: Category
    let isAvailable: Bool
}

struct Challenge: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let pointsReward: Int
    var progress: Double
    var isCompleted: Bool
    let expiresAt: Date
    let category: ChallengeCategory
    let difficulty: ChallengeDifficulty
}

struct EducationModule: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let pointsReward: Int
    var isCompleted: Bool
    let estimatedTimeMinutes: Int
    let difficulty: EducationDifficulty
    let category: EducationCategory
}

struct LeaderboardEntry: Identifiable, Codable {
    let id: UUID
    let username: String
    let points: Int
    let level: Int
    let rank: Int
}

struct BuffrPointsRequest: Codable {
    let points: Int
    let level: Int
    let totalEarned: Int
    let totalSpent: Int
    let unlockedBadges: [UUID]
    let userSegment: String
    let engagementScore: Double
}

struct BuffrPointsResponse: Codable {
    let points: Int
    let level: Int
    let totalEarned: Int
    let totalSpent: Int
    let unlockedBadges: [UUID]?
    let lastActivityAt: Date
}

// MARK: - Personalization Engine

class PersonalizationEngine {
    func generatePersonalizedChallenges(for segment: UserSegment, currentLevel: Int, engagementScore: Double) -> [Challenge] {
        switch segment {
        case .newUser:
            return [
                Challenge(
                    id: UUID(),
                    title: "First Steps",
                    description: "Complete your profile setup",
                    pointsReward: 50,
                    progress: 0.0,
                    isCompleted: false,
                    expiresAt: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date(),
                    category: .engagement,
                    difficulty: .easy
                )
            ]
        case .activeUser:
            return [
                Challenge(
                    id: UUID(),
                    title: "Weekly Saver",
                    description: "Save N$100 this week",
                    pointsReward: 100,
                    progress: 0.0,
                    isCompleted: false,
                    expiresAt: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date(),
                    category: .financial,
                    difficulty: .medium
                )
            ]
        case .engagedUser:
            return [
                Challenge(
                    id: UUID(),
                    title: "Investment Explorer",
                    description: "Complete 2 investment education modules",
                    pointsReward: 200,
                    progress: 0.0,
                    isCompleted: false,
                    expiresAt: Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date(),
                    category: .education,
                    difficulty: .medium
                )
            ]
        case .powerUser:
            return [
                Challenge(
                    id: UUID(),
                    title: "Financial Mentor",
                    description: "Help 3 friends improve their financial health",
                    pointsReward: 500,
                    progress: 0.0,
                    isCompleted: false,
                    expiresAt: Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date(),
                    category: .social,
                    difficulty: .hard
                )
            ]
        }
    }
    
    func configure(for segment: UserSegment) {
        // Configure personalization based on user segment
    }
}

// MARK: - API Extensions

extension APIClient {
    func syncBuffrPoints(_ request: BuffrPointsRequest) async throws -> BuffrPointsResponse {
        let endpoint = APIEndpoint.syncBuffrPoints
        return try await performRequest(endpoint: endpoint, method: .POST, body: request, responseType: BuffrPointsResponse.self)
    }
}

extension APIEndpoint {
    static let syncBuffrPoints = APIEndpoint(path: "/buffr-points/sync")
}
