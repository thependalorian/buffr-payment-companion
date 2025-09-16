//
//  AnalyticsService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Purpose: Spending analytics and financial insights service
//  Location: Core/Services/AnalyticsService.swift
//

import Foundation
import Combine

class AnalyticsService: ObservableObject {
    static let shared = AnalyticsService()
    
    @Published var spendingAnalytics: SpendingAnalytics?
    @Published var categoryBreakdown: [CategorySpending] = []
    @Published var monthlyTrends: [MonthlyTrend] = []
    @Published var aiInsights: [AIInsight] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let apiClient = APIClient.shared
    
    private init() {
        loadAnalytics()
    }
    
    // MARK: - Public Methods
    
    /// Load spending analytics for a specific time period
    func loadAnalytics(for timeframe: AnalyticsTimeframe = .thisMonth) {
        isLoading = true
        error = nil
        
        // Simulate API call - in real implementation, this would call the backend
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.generateMockAnalytics(for: timeframe)
            self.isLoading = false
        }
    }
    
    /// Get spending breakdown by category
    func getCategoryBreakdown(for timeframe: AnalyticsTimeframe) -> [CategorySpending] {
        return categoryBreakdown.filter { category in
            // Filter by timeframe if needed
            return true
        }
    }
    
    /// Get monthly spending trends
    func getMonthlyTrends(months: Int = 6) -> [MonthlyTrend] {
        return Array(monthlyTrends.prefix(months))
    }
    
    /// Get AI-powered insights
    func getAIInsights() -> [AIInsight] {
        return aiInsights
    }
    
    /// Calculate spending velocity (spending per day)
    func calculateSpendingVelocity(for timeframe: AnalyticsTimeframe) -> Double {
        guard let analytics = spendingAnalytics else { return 0.0 }
        
        let days = timeframe.days
        return analytics.totalSpending / Double(days)
    }
    
    /// Predict next month's spending
    func predictNextMonthSpending() -> Double {
        let recentTrends = monthlyTrends.suffix(3)
        let averageSpending = recentTrends.reduce(0.0) { $0 + $1.totalSpending } / Double(recentTrends.count)
        
        // Apply trend analysis
        if recentTrends.count >= 2 {
            let trend = recentTrends.last!.totalSpending - recentTrends.first!.totalSpending
            return averageSpending + (trend * 0.5) // Conservative trend projection
        }
        
        return averageSpending
    }
    
    /// Get spending alerts and recommendations
    func getSpendingAlerts() -> [SpendingAlert] {
        var alerts: [SpendingAlert] = []
        
        guard let analytics = spendingAnalytics else { return alerts }
        
        // Check for overspending
        let dailyAverage = calculateSpendingVelocity(for: .thisMonth)
        if dailyAverage > 100.0 {
            alerts.append(SpendingAlert(
                type: .warning,
                title: "High Daily Spending",
                message: "You're spending N$\(Int(dailyAverage)) per day on average. Consider reviewing your expenses.",
                priority: .high
            ))
        }
        
        // Check for unusual spending patterns
        if let highestCategory = categoryBreakdown.max(by: { $0.percentage < $1.percentage }),
           highestCategory.percentage > 50 {
            alerts.append(SpendingAlert(
                type: .suggestion,
                title: "Category Dominance",
                message: "\(highestCategory.category) accounts for \(highestCategory.percentage)% of your spending. Consider diversifying your expenses.",
                priority: .medium
            ))
        }
        
        // Check for savings opportunities
        let predictedSpending = predictNextMonthSpending()
        if predictedSpending > 3000.0 {
            alerts.append(SpendingAlert(
                type: .opportunity,
                title: "Savings Opportunity",
                message: "You could save N$\(Int(predictedSpending * 0.1)) next month by reducing discretionary spending by 10%.",
                priority: .low
            ))
        }
        
        return alerts
    }
    
    // MARK: - Private Methods
    
    private func generateMockAnalytics(for timeframe: AnalyticsTimeframe) {
        // Generate mock spending analytics
        spendingAnalytics = SpendingAnalytics(
            totalSpending: 2450.0,
            averageDaily: 78.0,
            highestDay: 300.0,
            lowestDay: 85.0,
            transactionCount: 45,
            timeframe: timeframe
        )
        
        // Generate mock category breakdown
        categoryBreakdown = [
            CategorySpending(category: "Food & Dining", amount: 850, percentage: 35, color: .orange),
            CategorySpending(category: "Transportation", amount: 420, percentage: 17, color: .blue),
            CategorySpending(category: "Bills", amount: 680, percentage: 28, color: .red),
            CategorySpending(category: "Shopping", amount: 320, percentage: 13, color: .purple),
            CategorySpending(category: "Entertainment", amount: 180, percentage: 7, color: .green)
        ]
        
        // Generate mock monthly trends
        monthlyTrends = [
            MonthlyTrend(month: "Aug", year: 2024, totalSpending: 2180.0, transactionCount: 38),
            MonthlyTrend(month: "Sep", year: 2024, totalSpending: 2450.0, transactionCount: 45),
            MonthlyTrend(month: "Oct", year: 2024, totalSpending: 1920.0, transactionCount: 32),
            MonthlyTrend(month: "Nov", year: 2024, totalSpending: 2680.0, transactionCount: 48),
            MonthlyTrend(month: "Dec", year: 2024, totalSpending: 3100.0, transactionCount: 52),
            MonthlyTrend(month: "Jan", year: 2025, totalSpending: 2450.0, transactionCount: 45)
        ]
        
        // Generate mock AI insights
        aiInsights = [
            AIInsight(
                type: .warning,
                title: "Spending Alert",
                message: "You've spent 15% more on dining this week compared to last week.",
                confidence: 0.85,
                actionable: true,
                actionTitle: "Set Dining Budget",
                actionType: .setBudget
            ),
            AIInsight(
                type: .suggestion,
                title: "Savings Opportunity",
                message: "You could save N$200/month by reducing entertainment expenses.",
                confidence: 0.72,
                actionable: true,
                actionTitle: "Create Savings Goal",
                actionType: .createGoal
            ),
            AIInsight(
                type: .positive,
                title: "Good Progress",
                message: "Your bill payments are on track this month!",
                confidence: 0.95,
                actionable: false,
                actionTitle: nil,
                actionType: nil
            )
        ]
    }
}

// MARK: - Data Models

struct SpendingAnalytics {
    let totalSpending: Double
    let averageDaily: Double
    let highestDay: Double
    let lowestDay: Double
    let transactionCount: Int
    let timeframe: AnalyticsTimeframe
}

struct CategorySpending: Identifiable {
    let id = UUID()
    let category: String
    let amount: Double
    let percentage: Int
    let color: Color
}

struct MonthlyTrend: Identifiable {
    let id = UUID()
    let month: String
    let year: Int
    let totalSpending: Double
    let transactionCount: Int
    
    var monthYear: String {
        return "\(month) \(year)"
    }
}

struct AIInsight: Identifiable {
    let id = UUID()
    let type: InsightType
    let title: String
    let message: String
    let confidence: Double
    let actionable: Bool
    let actionTitle: String?
    let actionType: InsightActionType?
}

struct SpendingAlert: Identifiable {
    let id = UUID()
    let type: AlertType
    let title: String
    let message: String
    let priority: AlertPriority
}

enum AnalyticsTimeframe: String, CaseIterable {
    case thisWeek = "This Week"
    case thisMonth = "This Month"
    case lastMonth = "Last Month"
    case thisYear = "This Year"
    case custom = "Custom"
    
    var days: Int {
        switch self {
        case .thisWeek:
            return 7
        case .thisMonth:
            return 30
        case .lastMonth:
            return 30
        case .thisYear:
            return 365
        case .custom:
            return 30
        }
    }
}

enum InsightType {
    case warning
    case suggestion
    case positive
    case opportunity
}

enum InsightActionType {
    case setBudget
    case createGoal
    case viewDetails
    case contactSupport
}

enum AlertType {
    case warning
    case suggestion
    case opportunity
    case info
}

enum AlertPriority {
    case high
    case medium
    case low
}

// MARK: - Extensions

extension AnalyticsService {
    /// Export analytics data as JSON
    func exportAnalytics() -> Data? {
        let exportData = AnalyticsExport(
            analytics: spendingAnalytics,
            categories: categoryBreakdown,
            trends: monthlyTrends,
            insights: aiInsights,
            exportDate: Date()
        )
        
        do {
            return try JSONEncoder().encode(exportData)
        } catch {
            return nil
        }
    }
    
    /// Import analytics data from JSON
    func importAnalytics(from data: Data) -> Bool {
        do {
            let importData = try JSONDecoder().decode(AnalyticsExport.self, from: data)
            
            spendingAnalytics = importData.analytics
            categoryBreakdown = importData.categories
            monthlyTrends = importData.trends
            aiInsights = importData.insights
            
            return true
        } catch {
            return false
        }
    }
}

struct AnalyticsExport: Codable {
    let analytics: SpendingAnalytics?
    let categories: [CategorySpending]
    let trends: [MonthlyTrend]
    let insights: [AIInsight]
    let exportDate: Date
}

// MARK: - Color Extension for Codable

extension Color: Codable {
    enum CodingKeys: String, CodingKey {
        case red, green, blue, alpha
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let red = try container.decode(Double.self, forKey: .red)
        let green = try container.decode(Double.self, forKey: .green)
        let blue = try container.decode(Double.self, forKey: .blue)
        let alpha = try container.decode(Double.self, forKey: .alpha)
        
        self.init(red: red, green: green, blue: blue, opacity: alpha)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        // Convert Color to RGB components
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        try container.encode(Double(red), forKey: .red)
        try container.encode(Double(green), forKey: .green)
        try container.encode(Double(blue), forKey: .blue)
        try container.encode(Double(alpha), forKey: .alpha)
    }
}
