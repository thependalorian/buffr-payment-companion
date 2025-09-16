//
//  BuffrPoints.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import CoreData

// MARK: - BuffrPoints Model Extensions
extension BuffrPoints {
    
    // MARK: - Computed Properties
    
    /// Current level based on total points earned
    var currentLevel: Int {
        return calculateLevel(from: totalEarned)
    }
    
    /// Points needed for next level
    var pointsToNextLevel: Int {
        let currentLevelPoints = pointsForLevel(currentLevel)
        let nextLevelPoints = pointsForLevel(currentLevel + 1)
        return nextLevelPoints - totalEarned
    }
    
    /// Progress percentage to next level
    var levelProgress: Double {
        let currentLevelPoints = pointsForLevel(currentLevel)
        let nextLevelPoints = pointsForLevel(currentLevel + 1)
        let progress = Double(totalEarned - currentLevelPoints) / Double(nextLevelPoints - currentLevelPoints)
        return min(max(progress, 0.0), 1.0)
    }
    
    /// Available points for spending
    var availablePoints: Int {
        return points
    }
    
    // MARK: - Level Calculation
    
    /// Calculate level from total points
    private func calculateLevel(from totalPoints: Int) -> Int {
        var level = 1
        var pointsNeeded = 0
        
        while pointsNeeded <= totalPoints {
            level += 1
            pointsNeeded += pointsForLevel(level)
        }
        
        return max(1, level - 1)
    }
    
    /// Points required for a specific level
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
            let basePoints = 4500
            let additionalLevels = level - 10
            return basePoints + (additionalLevels * additionalLevels * 100)
        }
    }
    
    // MARK: - Points Management
    
    /// Add points to the user's account
    func addPoints(_ pointsToAdd: Int, source: String, description: String? = nil) {
        let context = self.managedObjectContext!
        
        // Update total earned
        totalEarned += pointsToAdd
        
        // Add to current balance
        points += pointsToAdd
        
        // Update last activity
        lastActivityAt = Date()
        updatedAt = Date()
        
        // Create transaction record
        let transaction = BuffrPointsTransaction(context: context)
        transaction.id = UUID()
        transaction.points = pointsToAdd
        transaction.type = "earned"
        transaction.source = source
        transaction.description = description ?? "Points earned from \(source)"
        transaction.createdAt = Date()
        transaction.buffrPoints = self
        
        // Check for level up
        let newLevel = calculateLevel(from: totalEarned)
        if newLevel > level {
            level = newLevel
            // TODO: Trigger level up notification
        }
        
        // Save context
        try? context.save()
    }
    
    /// Spend points from the user's account
    func spendPoints(_ pointsToSpend: Int, source: String, description: String? = nil) -> Bool {
        guard points >= pointsToSpend else {
            return false
        }
        
        let context = self.managedObjectContext!
        
        // Deduct from current balance
        points -= pointsToSpend
        
        // Update total spent
        totalSpent += pointsToSpend
        
        // Update last activity
        lastActivityAt = Date()
        updatedAt = Date()
        
        // Create transaction record
        let transaction = BuffrPointsTransaction(context: context)
        transaction.id = UUID()
        transaction.points = -pointsToSpend
        transaction.type = "spent"
        transaction.source = source
        transaction.description = description ?? "Points spent on \(source)"
        transaction.createdAt = Date()
        transaction.buffrPoints = self
        
        // Save context
        try? context.save()
        
        return true
    }
    
    // MARK: - Factory Methods
    
    /// Create a new BuffrPoints account for a user
    static func createForUser(_ user: User, in context: NSManagedObjectContext) -> BuffrPoints {
        let buffrPoints = BuffrPoints(context: context)
        buffrPoints.id = UUID()
        buffrPoints.points = 0
        buffrPoints.level = 1
        buffrPoints.totalEarned = 0
        buffrPoints.totalSpent = 0
        buffrPoints.createdAt = Date()
        buffrPoints.updatedAt = Date()
        buffrPoints.user = user
        
        return buffrPoints
    }
    
    // MARK: - Fetch Requests
    
    /// Fetch BuffrPoints for a specific user
    static func fetchForUser(_ user: User, in context: NSManagedObjectContext) -> BuffrPoints? {
        let request: NSFetchRequest<BuffrPoints> = BuffrPoints.fetchRequest()
        request.predicate = NSPredicate(format: "user == %@", user)
        request.fetchLimit = 1
        
        return try? context.fetch(request).first
    }
    
    /// Fetch all BuffrPoints transactions for a user
    static func fetchTransactionsForUser(_ user: User, in context: NSManagedObjectContext) -> [BuffrPointsTransaction] {
        guard let buffrPoints = fetchForUser(user, in: context) else {
            return []
        }
        
        let request: NSFetchRequest<BuffrPointsTransaction> = BuffrPointsTransaction.fetchRequest()
        request.predicate = NSPredicate(format: "buffrPoints == %@", buffrPoints)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        return (try? context.fetch(request)) ?? []
    }
}

// MARK: - BuffrPointsTransaction Extensions
extension BuffrPointsTransaction {
    
    /// Formatted points display
    var formattedPoints: String {
        let sign = points >= 0 ? "+" : ""
        return "\(sign)\(points)"
    }
    
    /// Formatted date display
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: createdAt ?? Date())
    }
    
    /// Transaction type icon
    var typeIcon: String {
        switch type {
        case "earned":
            return "plus.circle.fill"
        case "spent":
            return "minus.circle.fill"
        case "bonus":
            return "gift.fill"
        case "penalty":
            return "exclamationmark.triangle.fill"
        default:
            return "circle.fill"
        }
    }
    
    /// Transaction type color
    var typeColor: String {
        switch type {
        case "earned", "bonus":
            return "green"
        case "spent":
            return "orange"
        case "penalty":
            return "red"
        default:
            return "blue"
        }
    }
}

// MARK: - BuffrPoints Service
class BuffrPointsService: ObservableObject {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    /// Get or create BuffrPoints for a user
    func getBuffrPoints(for user: User) -> BuffrPoints {
        if let existing = BuffrPoints.fetchForUser(user, in: context) {
            return existing
        } else {
            return BuffrPoints.createForUser(user, in: context)
        }
    }
    
    /// Award points for completing an action
    func awardPoints(for user: User, points: Int, source: String, description: String? = nil) {
        let buffrPoints = getBuffrPoints(for: user)
        buffrPoints.addPoints(points, source: source, description: description)
    }
    
    /// Spend points for a reward
    func spendPoints(for user: User, points: Int, source: String, description: String? = nil) -> Bool {
        let buffrPoints = getBuffrPoints(for: user)
        return buffrPoints.spendPoints(points, source: source, description: description)
    }
    
    /// Get user's current level and progress
    func getUserLevel(for user: User) -> (level: Int, progress: Double, pointsToNext: Int) {
        let buffrPoints = getBuffrPoints(for: user)
        return (
            level: buffrPoints.currentLevel,
            progress: buffrPoints.levelProgress,
            pointsToNext: buffrPoints.pointsToNextLevel
        )
    }
    
    /// Get recent transactions
    func getRecentTransactions(for user: User, limit: Int = 10) -> [BuffrPointsTransaction] {
        let transactions = BuffrPoints.fetchTransactionsForUser(user, in: context)
        return Array(transactions.prefix(limit))
    }
}
