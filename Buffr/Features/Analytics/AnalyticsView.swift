//
//  AnalyticsView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Purpose: Spending analytics with charts and financial insights
//  Location: Features/Analytics/AnalyticsView.swift
//

import SwiftUI
import Charts

struct AnalyticsView: View {
    @State private var selectedTimeframe = "This Month"
    @State private var selectedCategory = "All Categories"
    @State private var showCategoryBreakdown = false
    @State private var showInsights = false
    
    let timeframes = ["This Week", "This Month", "Last Month", "This Year"]
    let categories = ["All Categories", "Food & Dining", "Transportation", "Bills", "Shopping", "Entertainment", "Health", "Other"]
    
    // Sample spending data
    @State private var spendingData: [SpendingData] = [
        SpendingData(day: "Mon", amount: 120),
        SpendingData(day: "Tue", amount: 85),
        SpendingData(day: "Wed", amount: 200),
        SpendingData(day: "Thu", amount: 150),
        SpendingData(day: "Fri", amount: 300),
        SpendingData(day: "Sat", amount: 180),
        SpendingData(day: "Sun", amount: 95)
    ]
    
    @State private var categoryData: [CategorySpending] = [
        CategorySpending(category: "Food & Dining", amount: 850, percentage: 35, color: Color.orange),
        CategorySpending(category: "Transportation", amount: 420, percentage: 17, color: Color.blue),
        CategorySpending(category: "Bills", amount: 680, percentage: 28, color: Color.red),
        CategorySpending(category: "Shopping", amount: 320, percentage: 13, color: Color.purple),
        CategorySpending(category: "Entertainment", amount: 180, percentage: 7, color: Color.green)
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Timeframe Selector
                    timeframeSelector
                    
                    // Spending Overview
                    spendingOverviewSection
                    
                    // Spending Chart
                    spendingChartSection
                    
                    // Category Breakdown
                    categoryBreakdownSection
                    
                    // AI Insights
                    aiInsightsSection
                    
                    // Spending Trends
                    spendingTrendsSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100) // Space for tab bar
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Insights") {
                        showInsights = true
                    }
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                }
            }
        }
        .sheet(isPresented: $showCategoryBreakdown) {
            CategoryBreakdownView(categories: categoryData)
        }
        .sheet(isPresented: $showInsights) {
            AIInsightsView()
        }
    }
    
    private var timeframeSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(timeframes, id: \.self) { timeframe in
                    TimeframeChip(
                        title: timeframe,
                        isSelected: selectedTimeframe == timeframe
                    ) {
                        selectedTimeframe = timeframe
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    private var spendingOverviewSection: some View {
        VStack(spacing: 16) {
            Text("Spending Overview")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 16) {
                // Total Spending
                SpendingCard(
                    title: "Total Spending",
                    amount: "N$2,450",
                    change: "+12%",
                    isPositive: false,
                    color: Color.red
                )
                
                // Average Daily
                SpendingCard(
                    title: "Daily Average",
                    amount: "N$78",
                    change: "-5%",
                    isPositive: true,
                    color: Color.green
                )
            }
        }
    }
    
    private var spendingChartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Spending Trend")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            VStack(spacing: 16) {
                // Chart placeholder (in real implementation, use Charts framework)
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(spendingData, id: \.day) { data in
                        VStack(spacing: 8) {
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red: 0.0, green: 0.7, blue: 0.85),
                                            Color(red: 0.0, green: 0.6, blue: 0.75)
                                        ]),
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 30, height: CGFloat(data.amount) / 5)
                                .cornerRadius(4)
                            
                            Text(data.day)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .frame(height: 120)
                .padding(.horizontal, 20)
                
                // Chart summary
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Highest Day")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text("Friday - N$300")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Lowest Day")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text("Tuesday - N$85")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                }
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
    }
    
    private var categoryBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Category Breakdown")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button("View All") {
                    showCategoryBreakdown = true
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            }
            
            VStack(spacing: 12) {
                ForEach(categoryData.prefix(3)) { category in
                    CategoryRow(category: category)
                }
            }
        }
    }
    
    private var aiInsightsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("AI Insights")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                InsightCard(
                    icon: "lightbulb.fill",
                    title: "Spending Alert",
                    message: "You've spent 15% more on dining this week compared to last week.",
                    type: .warning
                )
                
                InsightCard(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "Savings Opportunity",
                    message: "You could save N$200/month by reducing entertainment expenses.",
                    type: .suggestion
                )
                
                InsightCard(
                    icon: "checkmark.circle.fill",
                    title: "Good Progress",
                    message: "Your bill payments are on track this month!",
                    type: .positive
                )
            }
        }
    }
    
    private var spendingTrendsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Spending Trends")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            VStack(spacing: 16) {
                TrendCard(
                    title: "Monthly Comparison",
                    currentMonth: "N$2,450",
                    lastMonth: "N$2,180",
                    change: "+12%",
                    isPositive: false
                )
                
                TrendCard(
                    title: "Budget vs Actual",
                    currentMonth: "N$2,450",
                    lastMonth: "N$2,000",
                    change: "+22%",
                    isPositive: false
                )
            }
        }
    }
}

struct TimeframeChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : Color(red: 0.0, green: 0.7, blue: 0.85))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    isSelected ? Color(red: 0.0, green: 0.7, blue: 0.85) : Color(.systemGray6)
                )
                .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SpendingCard: View {
    let title: String
    let amount: String
    let change: String
    let isPositive: Bool
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.secondary)
            
            Text(amount)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.primary)
            
            HStack(spacing: 4) {
                Image(systemName: isPositive ? "arrow.up" : "arrow.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(isPositive ? .green : .red)
                
                Text(change)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(isPositive ? .green : .red)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
    }
}

struct CategoryRow: View {
    let category: CategorySpending
    
    var body: some View {
        HStack(spacing: 16) {
            // Category color indicator
            Circle()
                .fill(category.color)
                .frame(width: 12, height: 12)
            
            // Category name
            Text(category.category)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.primary)
            
            Spacer()
            
            // Amount and percentage
            VStack(alignment: .trailing, spacing: 2) {
                Text("N$\(Int(category.amount))")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text("\(category.percentage)%")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
}

struct InsightCard: View {
    let icon: String
    let title: String
    let message: String
    let type: InsightType
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(iconBackgroundColor)
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(iconColor)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(message)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
    }
    
    private var iconColor: Color {
        switch type {
        case .warning:
            return .orange
        case .suggestion:
            return Color(red: 0.0, green: 0.7, blue: 0.85)
        case .positive:
            return .green
        }
    }
    
    private var iconBackgroundColor: Color {
        switch type {
        case .warning:
            return Color.orange.opacity(0.1)
        case .suggestion:
            return Color(red: 0.0, green: 0.7, blue: 0.85).opacity(0.1)
        case .positive:
            return Color.green.opacity(0.1)
        }
    }
}

struct TrendCard: View {
    let title: String
    let currentMonth: String
    let lastMonth: String
    let change: String
    let isPositive: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("This Month")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text(currentMonth)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Last Month")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text(lastMonth)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.secondary)
                }
            }
            
            HStack {
                Text("Change")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                
                Spacer()
                
                HStack(spacing: 4) {
                    Image(systemName: isPositive ? "arrow.up" : "arrow.down")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(isPositive ? .green : .red)
                    
                    Text(change)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(isPositive ? .green : .red)
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
    }
}

// Data Models
struct CategorySpending: Identifiable {
    let id = UUID()
    let category: String
    let amount: Double
    let percentage: Int
    let color: Color
}

enum InsightType {
    case warning, suggestion, positive
}

struct CategoryBreakdownView: View {
    @Environment(\.dismiss) private var dismiss
    let categories: [CategorySpending]
    
    var body: some View {
        NavigationView {
            List {
                ForEach(categories) { category in
                    CategoryRow(category: category)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                        .listRowBackground(Color.clear)
                }
            }
            .listStyle(PlainListStyle())
            .navigationTitle("Category Breakdown")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                }
            }
        }
    }
}

struct AIInsightsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // AI Insights content
                    Text("AI Insights Coming Soon")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.top, 40)
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("AI Insights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                }
            }
        }
    }
}

#Preview {
    AnalyticsView()
}
