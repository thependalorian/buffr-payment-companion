//
//  AISubscriptionService.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import Combine
import SwiftUI

// MARK: - AI Subscription Service
class AISubscriptionService: ObservableObject {
    @Published var currentSubscription: AISubscription?
    @Published var tokenUsage: TokenUsage = TokenUsage()
    @Published var availablePlans: [AISubscriptionPlan] = []
    @Published var availableTopUps: [TokenTopUp] = []
    @Published var isProcessingRequest = false
    @Published var lastRequestTime: Date?
    
    private let tokenLimitBuffer = 0.1 // 10% buffer before hitting limit
    private let abuseDetectionWindow: TimeInterval = 300 // 5 minutes
    private let maxRequestsPerWindow = 10
    
    init() {
        loadAvailablePlans()
        loadAvailableTopUps()
        loadCurrentSubscription()
        loadTokenUsage()
    }
    
    // MARK: - Subscription Management
    
    func loadAvailablePlans() {
        availablePlans = [
            AISubscriptionPlan(
                id: "ai_plan",
                name: "AI Plan",
                duration: .monthly,
                price: 150.0,
                tokenLimit: -1, // Unlimited AI interactions
                features: ["Unlimited AI interactions", "Personalized AI that learns your behavior", "Customized financial wellness recommendations", "AI grows and adapts to your financial patterns", "Advanced financial insights", "Ideal for users who want AI assistance"],
                isPopular: false
            ),
            AISubscriptionPlan(
                id: "monthly_management",
                name: "Monthly Management",
                duration: .monthly,
                price: 100.0,
                tokenLimit: -1, // Unlimited
                features: ["Unlimited AI services", "All transaction fees included", "Priority support", "Advanced financial insights", "Personalized AI that learns your behavior", "Customized financial wellness recommendations", "Ideal for regular users"],
                isPopular: true
            )
        ]
    }
    
    func loadAvailableTopUps() {
        availableTopUps = [
            TokenTopUp(
                id: "topup_50",
                name: "Small Top-Up",
                price: 50.0,
                tokenAmount: 50, // 50 additional tokens
                description: "50 additional AI tokens for personalized financial assistance"
            ),
            TokenTopUp(
                id: "topup_100",
                name: "Medium Top-Up",
                price: 100.0,
                tokenAmount: 120, // 120 additional tokens (20% bonus)
                description: "120 additional AI tokens with 20% bonus for enhanced learning"
            ),
            TokenTopUp(
                id: "topup_150",
                name: "Large Top-Up",
                price: 150.0,
                tokenAmount: 200, // 200 additional tokens (33% bonus)
                description: "200 additional AI tokens with 33% bonus for maximum personalization"
            )
        ]
    }
    
    func loadCurrentSubscription() {
        // Load from secure storage or API
        currentSubscription = AISubscription(
            id: UUID(),
            planId: "monthly_management",
            startDate: Date().addingTimeInterval(-86400 * 15), // 15 days ago
            endDate: Date().addingTimeInterval(86400 * 15), // 15 days from now
            isActive: true,
            autoRenew: true
        )
    }
    
    func loadTokenUsage() {
        tokenUsage = TokenUsage(
            used: 0, // For monthly management, track usage but no limit
            limit: -1, // Unlimited for monthly management
            resetDate: Date().addingTimeInterval(86400 * 15), // 15 days from now
            dailyUsage: 0,
            weeklyUsage: 0
        )
    }
    
    // MARK: - Subscription Actions
    
    func subscribe(to plan: AISubscriptionPlan) async throws {
        guard let currentPlan = currentSubscription else {
            // New subscription
            let newSubscription = AISubscription(
                id: UUID(),
                planId: plan.id,
                startDate: Date(),
                endDate: plan.duration.endDate(from: Date()),
                isActive: true,
                autoRenew: true
            )
            
            currentSubscription = newSubscription
            tokenUsage = TokenUsage(
                used: 0,
                limit: plan.tokenLimit,
                resetDate: plan.duration.endDate(from: Date()),
                dailyUsage: 0,
                weeklyUsage: 0
            )
            
            // Process payment
            try await processSubscriptionPayment(plan: plan)
            return
        }
        
        // Upgrade/downgrade existing subscription
        try await upgradeSubscription(to: plan)
    }
    
    func cancelSubscription() async throws {
        guard var subscription = currentSubscription else { return }
        
        subscription.isActive = false
        subscription.autoRenew = false
        currentSubscription = subscription
        
        // Process cancellation
        try await processCancellation()
    }
    
    func renewSubscription() async throws {
        guard let subscription = currentSubscription,
              let plan = availablePlans.first(where: { $0.id == subscription.planId }) else {
            throw AISubscriptionError.subscriptionNotFound
        }
        
        let newEndDate = plan.duration.endDate(from: subscription.endDate)
        currentSubscription?.endDate = newEndDate
        currentSubscription?.isActive = true
        
        // Reset token usage
        tokenUsage.used = 0
        tokenUsage.resetDate = newEndDate
        
        // Process renewal payment
        try await processSubscriptionPayment(plan: plan)
    }
    
    func canPurchaseTopUp() -> Bool {
        guard let subscription = currentSubscription,
              subscription.isActive else {
            return false
        }
        
        // Top-ups are only available when users have limited tokens (not for unlimited plans)
        return tokenUsage.limit != -1
    }
    
    func purchaseTopUp(_ topUp: TokenTopUp) async throws {
        guard canPurchaseTopUp() else {
            throw AISubscriptionError.invalidPlan
        }
        
        // Process payment for top-up
        try await processTopUpPayment(topUp: topUp)
        
        // Add tokens to user's account
        if tokenUsage.limit == -1 {
            // For unlimited plans, just track the purchase
            print("Top-up purchased for unlimited plan: \(topUp.name) - \(topUp.tokenAmount) tokens for N$\(topUp.price)")
        } else {
            // For limited plans, add tokens to limit
            tokenUsage.limit += topUp.tokenAmount
            print("Top-up purchased: \(topUp.name) - \(topUp.tokenAmount) tokens for N$\(topUp.price)")
        }
    }
    
    // MARK: - Token Management
    
    func canMakeRequest() -> Bool {
        guard let subscription = currentSubscription,
              subscription.isActive,
              subscription.endDate > Date() else {
            return false
        }
        
        // For monthly management plan, unlimited usage
        if subscription.planId == "monthly_management" {
            return true
        }
        
        // For AI plan, unlimited AI interactions
        if subscription.planId == "ai_plan" {
            return true
        }
        
        // Check for abuse (too many requests in short time)
        if let lastRequest = lastRequestTime,
           Date().timeIntervalSince(lastRequest) < abuseDetectionWindow {
            // This is a simplified check - in production, you'd track request count per window
            return true
        }
        
        return true
    }
    
    func consumeTokens(_ count: Int) throws {
        guard canMakeRequest() else {
            throw AISubscriptionError.tokenLimitExceeded
        }
        
        guard let subscription = currentSubscription else {
            throw AISubscriptionError.subscriptionNotFound
        }
        
        // For AI plan, unlimited AI interactions
        if subscription.planId == "ai_plan" {
            // Track usage but no limit
            tokenUsage.used += count
            tokenUsage.dailyUsage += count
            tokenUsage.weeklyUsage += count
        } else if subscription.planId == "monthly_management" {
            // For monthly management, track usage but no limit
            tokenUsage.used += count
            tokenUsage.dailyUsage += count
            tokenUsage.weeklyUsage += count
        } else {
            // For token-based plans, check limits
            let newUsage = tokenUsage.used + count
            if tokenUsage.limit != -1 && newUsage > tokenUsage.limit {
                throw AISubscriptionError.tokenLimitExceeded
            }
            tokenUsage.used = newUsage
            tokenUsage.dailyUsage += count
            tokenUsage.weeklyUsage += count
        }
        
        lastRequestTime = Date()
    }
    
    func getTokenStatus() -> TokenStatus {
        guard let subscription = currentSubscription else {
            return .critical
        }
        
        // For monthly management plan, always good (unlimited)
        if subscription.planId == "monthly_management" {
            return .good
        }
        
        // For AI plan, always good (unlimited AI interactions)
        if subscription.planId == "ai_plan" {
            return .good
        }
        
        // Token-based plans with limits
        if tokenUsage.limit != -1 {
            let remaining = tokenUsage.limit - tokenUsage.used
            let percentage = Double(tokenUsage.used) / Double(tokenUsage.limit)
            
            if remaining <= 0 {
                return .critical
            } else if percentage >= 0.9 {
                return .critical
            } else if percentage >= 0.7 {
                return .warning
            } else if percentage >= 0.5 {
                return .moderate
            } else {
                return .good
            }
        }
        
        return .good
    }
    
    // MARK: - Payment Processing
    
    private func processSubscriptionPayment(plan: AISubscriptionPlan) async throws {
        // Simulate payment processing
        try await Task.sleep(nanoseconds: 2_000_000_000)
        
        // In production, integrate with payment processor
        // For now, just simulate success
    }
    
    private func processCancellation() async throws {
        // Simulate cancellation processing
        try await Task.sleep(nanoseconds: 1_000_000_000)
    }
    
    private func processTopUpPayment(topUp: TokenTopUp) async throws {
        // Simulate top-up payment processing
        try await Task.sleep(nanoseconds: 1_500_000_000)
        
        // In production, integrate with payment processor
        // Charge user's Buffr wallet or linked bank account
        // For now, just simulate success
    }
    
    private func upgradeSubscription(to newPlan: AISubscriptionPlan) async throws {
        guard let currentPlan = availablePlans.first(where: { $0.id == currentSubscription?.planId }),
              let subscription = currentSubscription else {
            throw AISubscriptionError.subscriptionNotFound
        }
        
        // Calculate prorated refund/charge
        let proratedAmount = calculateProratedAmount(from: currentPlan, to: newPlan)
        
        // Process payment difference
        try await processSubscriptionPayment(plan: newPlan)
        
        // Update subscription
        currentSubscription?.planId = newPlan.id
        currentSubscription?.endDate = newPlan.duration.endDate(from: subscription.startDate)
        
        // Update token limit and reset usage for new plan
        if newPlan.tokenLimit == -1 {
            // Unlimited plan - keep current usage for tracking
            tokenUsage.limit = -1
        } else {
            // Limited plan - reset usage and set new limit
            tokenUsage.used = 0
            tokenUsage.limit = newPlan.tokenLimit
        }
        tokenUsage.resetDate = newPlan.duration.endDate(from: subscription.startDate)
    }
    
    private func calculateProratedAmount(from oldPlan: AISubscriptionPlan, to newPlan: AISubscriptionPlan) -> Double {
        // Simplified proration calculation
        // In production, implement proper proration logic
        return newPlan.price - oldPlan.price
    }
    
    // MARK: - Plan Management
    
    func getCurrentPlan() -> AISubscriptionPlan? {
        guard let subscription = currentSubscription else { return nil }
        return availablePlans.first { $0.id == subscription.planId }
    }
    
    func isUnlimitedPlan() -> Bool {
        guard let subscription = currentSubscription else { return false }
        return subscription.planId == "monthly_management" || subscription.planId == "ai_plan"
    }
    
    func getRemainingTokens() -> Int {
        if tokenUsage.limit == -1 {
            return -1 // Unlimited
        }
        return max(0, tokenUsage.limit - tokenUsage.used)
    }
    
    // MARK: - Analytics
    
    func getUsageAnalytics() -> UsageAnalytics {
        let daysRemaining = Calendar.current.dateComponents([.day], from: Date(), to: tokenUsage.resetDate).day ?? 0
        let daysSinceStart = max(1, Calendar.current.dateComponents([.day], from: tokenUsage.resetDate.addingTimeInterval(-86400 * 30), to: Date()).day ?? 1)
        let averageDailyUsage = tokenUsage.used / daysSinceStart
        
        return UsageAnalytics(
            totalUsage: tokenUsage.used,
            dailyAverage: averageDailyUsage,
            weeklyUsage: tokenUsage.weeklyUsage,
            projectedMonthlyUsage: averageDailyUsage * 30,
            daysUntilReset: daysRemaining
        )
    }
}

// MARK: - Models

struct AISubscriptionPlan: Identifiable, Codable {
    let id: String
    let name: String
    let duration: SubscriptionDuration
    let price: Double
    let tokenLimit: Int
    let features: [String]
    let isPopular: Bool
    
    var formattedPrice: String {
        return String(format: "N$ %.0f", price)
    }
    
    var savingsPercentage: Int? {
        // Only calculate savings for recurring plans, not pay-per-use
        guard duration != .perUse else { return nil }
        
        let monthlyEquivalent = price / duration.monthlyMultiplier
        let monthlyManagementPrice = 100.0 // Current monthly management price
        let savings = ((monthlyManagementPrice - monthlyEquivalent) / monthlyManagementPrice) * 100
        return savings > 0 ? Int(savings) : nil
    }
}

enum SubscriptionDuration: String, Codable, CaseIterable {
    case perUse = "per_use"
    case monthly = "monthly"
    case quarterly = "quarterly"
    case semiAnnual = "semi_annual"
    case annual = "annual"
    
    var monthlyMultiplier: Double {
        switch self {
        case .perUse: return 0.0 // Pay-per-use has no monthly equivalent
        case .monthly: return 1.0
        case .quarterly: return 3.0
        case .semiAnnual: return 6.0
        case .annual: return 12.0
        }
    }
    
    var displayName: String {
        switch self {
        case .perUse: return "Per Use"
        case .monthly: return "1 Month"
        case .quarterly: return "3 Months"
        case .semiAnnual: return "6 Months"
        case .annual: return "12 Months"
        }
    }
    
    func endDate(from startDate: Date) -> Date {
        let calendar = Calendar.current
        switch self {
        case .perUse:
            return calendar.date(byAdding: .day, value: 1, to: startDate) ?? startDate // Pay-per-use expires after 1 day
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: startDate) ?? startDate
        case .quarterly:
            return calendar.date(byAdding: .month, value: 3, to: startDate) ?? startDate
        case .semiAnnual:
            return calendar.date(byAdding: .month, value: 6, to: startDate) ?? startDate
        case .annual:
            return calendar.date(byAdding: .year, value: 1, to: startDate) ?? startDate
        }
    }
}

struct AISubscription: Identifiable, Codable {
    let id: UUID
    let planId: String
    let startDate: Date
    var endDate: Date
    var isActive: Bool
    var autoRenew: Bool
    
    var isExpired: Bool {
        return endDate < Date()
    }
    
    var daysRemaining: Int {
        let calendar = Calendar.current
        return calendar.dateComponents([.day], from: Date(), to: endDate).day ?? 0
    }
}

struct TokenUsage: Codable {
    var used: Int
    let limit: Int
    let resetDate: Date
    var dailyUsage: Int
    var weeklyUsage: Int
    
    var remaining: Int {
        if limit == -1 { return -1 } // Unlimited
        return limit - used
    }
    
    var usagePercentage: Double {
        if limit == -1 { return 0.0 } // Unlimited
        return Double(used) / Double(limit)
    }
    
    var formattedUsage: String {
        if limit == -1 {
            return "\(used) / Unlimited"
        }
        return "\(used) / \(limit)"
    }
}

enum TokenStatus {
    case good
    case moderate
    case warning
    case critical
    
    var color: Color {
        switch self {
        case .good: return .buffrSuccess
        case .moderate: return .buffrPrimary
        case .warning: return .buffrWarning
        case .critical: return .buffrError
        }
    }
    
    var icon: String {
        switch self {
        case .good: return "checkmark.circle.fill"
        case .moderate: return "exclamationmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .critical: return "xmark.circle.fill"
        }
    }
}

struct UsageAnalytics {
    let totalUsage: Int
    let dailyAverage: Int
    let weeklyUsage: Int
    let projectedMonthlyUsage: Int
    let daysUntilReset: Int
}

struct TokenTopUp: Identifiable, Codable {
    let id: String
    let name: String
    let price: Double
    let tokenAmount: Int
    let description: String
    
    var formattedPrice: String {
        return String(format: "N$ %.0f", price)
    }
    
    var valuePerToken: Double {
        return price / Double(tokenAmount)
    }
}

// MARK: - Errors

enum AISubscriptionError: LocalizedError {
    case subscriptionNotFound
    case tokenLimitExceeded
    case paymentFailed
    case networkError
    case invalidPlan
    
    var errorDescription: String? {
        switch self {
        case .subscriptionNotFound:
            return "Subscription not found"
        case .tokenLimitExceeded:
            return "Token limit exceeded. Please upgrade your plan or wait for reset."
        case .paymentFailed:
            return "Payment processing failed"
        case .networkError:
            return "Network error occurred"
        case .invalidPlan:
            return "Invalid subscription plan"
        }
    }
}

// MARK: - Notifications

extension Notification.Name {
    static let tokenLimitWarning = Notification.Name("tokenLimitWarning")
    static let subscriptionExpired = Notification.Name("subscriptionExpired")
    static let subscriptionRenewed = Notification.Name("subscriptionRenewed")
}
