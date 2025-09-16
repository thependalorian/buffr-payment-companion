//
//  GroupDetailView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Detailed view for group wallet management
//

import SwiftUI

struct GroupDetailView: View {
    let group: GroupWallet
    @StateObject private var groupWalletService = GroupWalletService.shared
    @State private var selectedTab = 0
    @State private var showingAddExpense = false
    @State private var showingInviteMembers = false
    @State private var showingGroupSettings = false
    @State private var showingSettleUp = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Tab Selection
                tabSelectionView
                
                // Content
                TabView(selection: $selectedTab) {
                    expensesView
                        .tag(0)
                    
                    membersView
                        .tag(1)
                    
                    balancesView
                        .tag(2)
                    
                    activityView
                        .tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .frame(height: 400)
            }
        }
        .navigationTitle(group.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingAddExpense = true }) {
                        Label("Add Expense", systemImage: "plus.circle")
                    }
                    
                    Button(action: { showingInviteMembers = true }) {
                        Label("Invite Members", systemImage: "person.badge.plus")
                    }
                    
                    Button(action: { showingSettleUp = true }) {
                        Label("Settle Up", systemImage: "checkmark.circle")
                    }
                    
                    Divider()
                    
                    Button(action: { showingGroupSettings = true }) {
                        Label("Group Settings", systemImage: "gearshape")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingAddExpense) {
            AddExpenseView(group: group)
        }
        .sheet(isPresented: $showingInviteMembers) {
            InviteMembersView(group: group)
        }
        .sheet(isPresented: $showingGroupSettings) {
            GroupSettingsView(group: group)
        }
        .sheet(isPresented: $showingSettleUp) {
            SettleUpView(group: group)
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: 16) {
            // Group Info
            VStack(spacing: 8) {
                Text(group.name)
                    .font(.title)
                    .fontWeight(.bold)
                
                if let description = group.description {
                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            
            // Balance Summary
            HStack(spacing: 20) {
                BalanceCard(
                    title: "Total Expenses",
                    amount: group.balance.totalExpenses,
                    color: .blue
                )
                
                BalanceCard(
                    title: "Outstanding",
                    amount: group.balance.outstandingBalance,
                    color: group.balance.outstandingBalance > 0 ? .red : .green
                )
                
                BalanceCard(
                    title: "Settled",
                    amount: group.balance.totalSettled,
                    color: .green
                )
            }
            
            // Quick Actions
            quickActionsView
        }
        .padding()
        .background(Color(.systemBackground))
    }
    
    // MARK: - Quick Actions View
    
    private var quickActionsView: some View {
        HStack(spacing: 12) {
            QuickActionButton(
                title: "Add Expense",
                icon: "plus.circle.fill",
                color: .blue,
                action: { showingAddExpense = true }
            )
            
            QuickActionButton(
                title: "Invite",
                icon: "person.badge.plus",
                color: .green,
                action: { showingInviteMembers = true }
            )
            
            QuickActionButton(
                title: "Settle Up",
                icon: "checkmark.circle.fill",
                color: .orange,
                action: { showingSettleUp = true }
            )
        }
    }
    
    // MARK: - Tab Selection View
    
    private var tabSelectionView: some View {
        HStack(spacing: 0) {
            TabButton(
                title: "Expenses",
                icon: "list.bullet",
                isSelected: selectedTab == 0,
                action: { selectedTab = 0 }
            )
            
            TabButton(
                title: "Members",
                icon: "person.3.fill",
                isSelected: selectedTab == 1,
                action: { selectedTab = 1 }
            )
            
            TabButton(
                title: "Balances",
                icon: "dollarsign.circle.fill",
                isSelected: selectedTab == 2,
                action: { selectedTab = 2 }
            )
            
            TabButton(
                title: "Activity",
                icon: "clock.fill",
                isSelected: selectedTab == 3,
                action: { selectedTab = 3 }
            )
        }
        .padding(.horizontal)
        .background(Color(.systemBackground))
    }
    
    // MARK: - Expenses View
    
    private var expensesView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if group.expenses.isEmpty {
                    emptyExpensesView
                } else {
                    ForEach(group.expenses.sorted(by: { $0.date > $1.date })) { expense in
                        ExpenseCard(expense: expense, group: group)
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Members View
    
    private var membersView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(group.members) { member in
                    MemberCard(member: member, group: group)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Balances View
    
    private var balancesView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                // Balance Summary
                balanceSummaryView
                
                // Individual Balances
                ForEach(group.members) { member in
                    MemberBalanceCard(member: member)
                }
            }
            .padding()
        }
    }
    
    // MARK: - Activity View
    
    private var activityView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                let groupActivities = groupWalletService.getGroupActivities(groupId: group.id)
                
                if groupActivities.isEmpty {
                    emptyActivityView
                } else {
                    ForEach(groupActivities) { activity in
                        ActivityCard(activity: activity)
                    }
                }
            }
            .padding()
        }
    }
    
    // MARK: - Supporting Views
    
    private var emptyExpensesView: some View {
        VStack(spacing: 16) {
            Image(systemName: "list.bullet")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            
            Text("No Expenses Yet")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text("Start adding expenses to track shared costs")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: { showingAddExpense = true }) {
                Text("Add First Expense")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding(40)
    }
    
    private var balanceSummaryView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Balance Summary")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                HStack {
                    Text("Total Expenses:")
                    Spacer()
                    Text("N$\(group.balance.totalExpenses, specifier: "%.2f")")
                        .fontWeight(.semibold)
                }
                
                HStack {
                    Text("Total Settled:")
                    Spacer()
                    Text("N$\(group.balance.totalSettled, specifier: "%.2f")")
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
                
                HStack {
                    Text("Outstanding:")
                    Spacer()
                    Text("N$\(group.balance.outstandingBalance, specifier: "%.2f")")
                        .fontWeight(.semibold)
                        .foregroundColor(group.balance.outstandingBalance > 0 ? .red : .green)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
    }
    
    private var emptyActivityView: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            
            Text("No Recent Activity")
                .font(.headline)
                .fontWeight(.semibold)
            
            Text("Group activities will appear here")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

// MARK: - Supporting Components

struct BalanceCard: View {
    let title: String
    let amount: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("N$\(amount, specifier: "%.2f")")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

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
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ExpenseCard: View {
    let expense: GroupExpense
    let group: GroupWallet
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(expense.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(expense.date, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("N$\(expense.amount, specifier: "%.2f")")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Text(expense.category.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if let description = expense.description {
                Text(description)
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Text("Paid by \(getMemberName(userId: expense.paidBy))")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if expense.isSettled {
                    Text("Settled")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.2))
                        .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private func getMemberName(userId: String) -> String {
        group.members.first { $0.userId == userId }?.displayName ?? "Unknown"
    }
}

struct MemberCard: View {
    let member: GroupMember
    let group: GroupWallet
    
    var body: some View {
        HStack(spacing: 12) {
            // Profile Image
            Circle()
                .fill(Color.blue.opacity(0.7))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(String(member.displayName.prefix(1)).uppercased())
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(member.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text("@\(member.username)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(member.role.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(6)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("N$\(member.balance, specifier: "%.2f")")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(member.balance > 0 ? .red : member.balance < 0 ? .green : .primary)
                
                Text(member.balance > 0 ? "Owes" : member.balance < 0 ? "Owed" : "Settled")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct MemberBalanceCard: View {
    let member: GroupMember
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(member.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Text("@\(member.username)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("N$\(member.balance, specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(member.balance > 0 ? .red : member.balance < 0 ? .green : .primary)
                
                Text(member.balance > 0 ? "Owes Money" : member.balance < 0 ? "Owed Money" : "All Settled")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

#Preview {
    NavigationView {
        GroupDetailView(group: GroupWallet(
            name: "Trip to Cape Town",
            description: "Weekend getaway with friends",
            creatorId: "user1"
        ))
    }
}
