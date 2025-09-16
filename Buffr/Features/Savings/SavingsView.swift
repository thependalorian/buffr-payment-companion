//
//  SavingsView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

struct SavingsView: View {
    @StateObject private var viewModel = SavingsViewModel()
    @State private var showingAddGoal = false
    @State private var selectedGoal: SavingsGoal?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: .buffrSpacingL) {
                    // Header Section
                    headerSection
                    
                    // Quick Actions
                    quickActionsSection
                    
                    // Savings Goals
                    savingsGoalsSection
                    
                    // Recent Transactions
                    recentTransactionsSection
                    
                    // AI Insights
                    aiInsightsSection
                }
                .padding(.buffrSpacingM)
            }
            .background(Color.buffrBackground)
            .navigationTitle("Savings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddGoal = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.buffrPrimary)
                    }
                }
            }
            .sheet(isPresented: $showingAddGoal) {
                AddSavingsGoalView(viewModel: viewModel)
            }
            .sheet(item: $selectedGoal) { goal in
                SavingsGoalDetailView(goal: goal, viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadSavingsData()
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Total Savings")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("N$\(viewModel.totalSavings, specifier: "%.2f")")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("This Month")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("+N$\(viewModel.monthlySavings, specifier: "%.2f")")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
            }
            
            // Progress Bar
            ProgressView(value: viewModel.savingsProgress, total: 1.0)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                .scaleEffect(x: 1, y: 2, anchor: .center)
            
            Text("\(Int(viewModel.savingsProgress * 100))% of monthly goal")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Quick Actions Section
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 16) {
                QuickActionButton(
                    title: "Add Money",
                    icon: "plus.circle.fill",
                    color: .blue
                ) {
                    viewModel.addMoneyToSavings()
                }
                
                QuickActionButton(
                    title: "Set Goal",
                    icon: "target",
                    color: .green
                ) {
                    showingAddGoal = true
                }
                
                QuickActionButton(
                    title: "Auto Save",
                    icon: "arrow.clockwise.circle.fill",
                    color: .orange
                ) {
                    viewModel.setupAutoSave()
                }
            }
        }
    }
    
    // MARK: - Savings Goals Section
    
    private var savingsGoalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Savings Goals")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to all goals
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if viewModel.savingsGoals.isEmpty {
                EmptyStateView(
                    icon: "target",
                    title: "No Savings Goals",
                    message: "Create your first savings goal to start building your financial future."
                ) {
                    showingAddGoal = true
                }
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.savingsGoals.prefix(3)) { goal in
                        SavingsGoalCard(goal: goal) {
                            selectedGoal = goal
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Recent Transactions Section
    
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Transactions")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to transaction history
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if viewModel.recentTransactions.isEmpty {
                EmptyStateView(
                    icon: "clock",
                    title: "No Recent Transactions",
                    message: "Your savings transactions will appear here."
                )
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.recentTransactions.prefix(5)) { transaction in
                        TransactionRow(transaction: transaction)
                    }
                }
            }
        }
    }
    
    // MARK: - AI Insights Section
    
    private var aiInsightsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("AI Insights")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let insight = viewModel.aiInsight {
                AIInsightCard(insight: insight)
            } else {
                EmptyStateView(
                    icon: "brain.head.profile",
                    title: "No Insights Yet",
                    message: "AI insights will appear here based on your savings patterns."
                )
            }
        }
    }
}

// MARK: - Supporting Views

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
}

struct SavingsGoalCard: View {
    let goal: SavingsGoal
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(goal.name)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text(goal.category)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("N$\(goal.currentAmount, specifier: "%.2f")")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("of N$\(goal.targetAmount, specifier: "%.2f")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Progress Bar
                ProgressView(value: goal.progress, total: 1.0)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
                
                HStack {
                    Text("\(Int(goal.progress * 100))% complete")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("Due: \(goal.targetDate, formatter: dateFormatter)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TransactionRow: View {
    let transaction: SavingsTransaction
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.type == .deposit ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                .foregroundColor(transaction.type == .deposit ? .green : .red)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.description)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(transaction.date, formatter: dateFormatter)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("\(transaction.type == .deposit ? "+" : "-")N$\(transaction.amount, specifier: "%.2f")")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(transaction.type == .deposit ? .green : .red)
        }
        .padding(.vertical, 4)
    }
}

struct AIInsightCard: View {
    let insight: AIInsight
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .foregroundColor(.blue)
                    .font(.title3)
                
                Text("AI Insight")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            Text(insight.message)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            if let action = insight.action {
                Button(action.title) {
                    // Handle action
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let action: (() -> Void)?
    
    init(icon: String, title: String, message: String, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.message = message
        self.action = action
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            if let action = action {
                Button("Get Started") {
                    action()
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Date Formatter

private let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    return formatter
}()

// MARK: - Preview

struct SavingsView_Previews: PreviewProvider {
    static var previews: some View {
        SavingsView()
    }
}
