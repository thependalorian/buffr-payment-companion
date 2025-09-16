//
//  GroupLendingView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

struct GroupLendingView: View {
    @StateObject private var viewModel = GroupLendingViewModel()
    @State private var showingCreateGroup = false
    @State private var showingJoinGroup = false
    @State private var selectedGroup: LendingGroup?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Section
                    headerSection
                    
                    // Quick Actions
                    quickActionsSection
                    
                    // My Groups
                    myGroupsSection
                    
                    // Available Groups
                    availableGroupsSection
                    
                    // Recent Activity
                    recentActivitySection
                }
                .padding()
            }
            .navigationTitle("Group Lending")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Create Group") {
                            showingCreateGroup = true
                        }
                        
                        Button("Join Group") {
                            showingJoinGroup = true
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.blue)
                    }
                }
            }
            .sheet(isPresented: $showingCreateGroup) {
                CreateGroupView(viewModel: viewModel)
            }
            .sheet(isPresented: $showingJoinGroup) {
                JoinGroupView(viewModel: viewModel)
            }
            .sheet(item: $selectedGroup) { group in
                GroupDetailView(group: group, viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadGroupLendingData()
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Group Lending")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("N$\(viewModel.totalGroupSavings, specifier: "%.2f")")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Active Groups")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("\(viewModel.activeGroupsCount)")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                }
            }
            
            Text("Build financial resilience through community savings and lending")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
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
                    title: "Create Group",
                    icon: "person.3.fill",
                    color: .blue
                ) {
                    showingCreateGroup = true
                }
                
                QuickActionButton(
                    title: "Join Group",
                    icon: "person.badge.plus",
                    color: .green
                ) {
                    showingJoinGroup = true
                }
                
                QuickActionButton(
                    title: "Make Payment",
                    icon: "creditcard.fill",
                    color: .orange
                ) {
                    viewModel.makeGroupPayment()
                }
            }
        }
    }
    
    // MARK: - My Groups Section
    
    private var myGroupsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("My Groups")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to all groups
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if viewModel.myGroups.isEmpty {
                EmptyStateView(
                    icon: "person.3",
                    title: "No Groups Yet",
                    message: "Join or create a lending group to start building community savings."
                ) {
                    showingCreateGroup = true
                }
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.myGroups.prefix(3)) { group in
                        GroupCard(group: group) {
                            selectedGroup = group
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Available Groups Section
    
    private var availableGroupsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Available Groups")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to all available groups
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if viewModel.availableGroups.isEmpty {
                EmptyStateView(
                    icon: "magnifyingglass",
                    title: "No Available Groups",
                    message: "Check back later for new lending groups in your area."
                )
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.availableGroups.prefix(3)) { group in
                        AvailableGroupCard(group: group) {
                            selectedGroup = group
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Recent Activity Section
    
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Activity")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to activity history
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if viewModel.recentActivity.isEmpty {
                EmptyStateView(
                    icon: "clock",
                    title: "No Recent Activity",
                    message: "Your group lending activity will appear here."
                )
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.recentActivity.prefix(5)) { activity in
                        ActivityRow(activity: activity)
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct GroupCard: View {
    let group: LendingGroup
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(group.name)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("\(group.memberCount) members")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("N$\(group.totalSavings, specifier: "%.2f")")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Round \(group.currentRound)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Progress Bar
                ProgressView(value: group.roundProgress, total: 1.0)
                    .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                    .scaleEffect(x: 1, y: 1.5, anchor: .center)
                
                HStack {
                    Text("Next payment: N$\(group.monthlyContribution, specifier: "%.2f")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("Due: \(group.nextPaymentDate, formatter: dateFormatter)")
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

struct AvailableGroupCard: View {
    let group: LendingGroup
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(group.name)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text("\(group.memberCount)/\(group.maxMembers) members")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("N$\(group.monthlyContribution, specifier: "%.2f")")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("per month")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                HStack {
                    Text(group.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                    
                    Spacer()
                    
                    Button("Join") {
                        onTap()
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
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

struct ActivityRow: View {
    let activity: GroupActivity
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: activity.type.icon)
                .foregroundColor(activity.type.color)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.description)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(activity.date, formatter: dateFormatter)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if let amount = activity.amount {
                Text("N$\(amount, specifier: "%.2f")")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(activity.type.color)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Date Formatter

private let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    return formatter
}()

// MARK: - Preview

struct GroupLendingView_Previews: PreviewProvider {
    static var previews: some View {
        GroupLendingView()
    }
}
