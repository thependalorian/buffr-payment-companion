//
//  BuffrPointsView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

struct BuffrPointsView: View {
    @StateObject private var buffrPointsService = BuffrPointsService()
    @State private var selectedTab = 0
    @State private var showingRewards = false
    @State private var showingChallenges = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header Section
                headerSection
                
                // Tab Selection
                tabSelection
                
                // Content based on selected tab
                TabView(selection: $selectedTab) {
                    // Points Overview
                    pointsOverviewTab
                        .tag(0)
                    
                    // Challenges
                    challengesTab
                        .tag(1)
                    
                    // Rewards
                    rewardsTab
                        .tag(2)
                    
                    // Leaderboard
                    leaderboardTab
                        .tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
            .background(Color(red: 0.98, green: 0.98, blue: 0.98)) // #FAFAFA
            .navigationTitle("Buffr Points")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingRewards.toggle() }) {
                        Image(systemName: "gift.fill")
                            .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.0)) // Gold for rewards
                    }
                }
            }
            .sheet(isPresented: $showingRewards) {
                RewardsView()
            }
        }
        .onAppear {
            buffrPointsService.loadCurrentPoints()
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 16) {
            // Points Display
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your Buffr Points")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text("\(buffrPointsService.currentPoints)")
                        .font(.system(size: 36, weight: .bold, design: .monospaced))
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                // Level Badge
                VStack(spacing: 4) {
                    Text("Level \(buffrPointsService.currentLevel)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(getLevelTitle(buffrPointsService.currentLevel))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.0, green: 0.7, blue: 0.85), // Buffr primary
                            Color(red: 0.0, green: 0.6, blue: 0.75)  // Buffr primary dark
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(20)
            }
            
            // Progress Bar
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Progress to Next Level")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("\(buffrPointsService.pointsToNextLevel) points to go")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85)) // #00B4D8
                }
                
                ProgressView(value: Double(buffrPointsService.currentPoints), total: Double(buffrPointsService.pointsForNextLevel))
                    .progressViewStyle(LinearProgressViewStyle(tint: Color(red: 0.0, green: 0.71, blue: 0.85)))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }
    
    // MARK: - Tab Selection
    private var tabSelection: some View {
        HStack(spacing: 0) {
            TabButton(title: "Overview", isSelected: selectedTab == 0) {
                selectedTab = 0
            }
            
            TabButton(title: "Challenges", isSelected: selectedTab == 1) {
                selectedTab = 1
            }
            
            TabButton(title: "Rewards", isSelected: selectedTab == 2) {
                selectedTab = 2
            }
            
            TabButton(title: "Leaderboard", isSelected: selectedTab == 3) {
                selectedTab = 3
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }
    
    // MARK: - Points Overview Tab
    private var pointsOverviewTab: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Statistics Cards
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                    StatCard(
                        title: "Total Earned",
                        value: "\(buffrPointsService.totalEarned)",
                        icon: "arrow.up.circle.fill",
                        color: Color(red: 0.0, green: 0.8, blue: 0.32) // #00C851
                    )
                    
                    StatCard(
                        title: "Total Spent",
                        value: "\(buffrPointsService.totalSpent)",
                        icon: "arrow.down.circle.fill",
                        color: Color(red: 1.0, green: 0.27, blue: 0.27) // #FF4444
                    )
                    
                    StatCard(
                        title: "Current Streak",
                        value: "\(buffrPointsService.currentStreak) days",
                        icon: "flame.fill",
                        color: Color(red: 1.0, green: 0.6, blue: 0.0) // #FF9800
                    )
                    
                    StatCard(
                        title: "Achievements",
                        value: "\(buffrPointsService.achievementsCount)",
                        icon: "trophy.fill",
                        color: Color(red: 1.0, green: 0.84, blue: 0.0) // #FFD700
                    )
                }
                .padding(.horizontal, 16)
                
                // Recent Activity
                recentActivitySection
                
                // Quick Actions
                quickActionsSection
            }
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Challenges Tab
    private var challengesTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Active Challenges
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Active Challenges")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Button("View All") {
                            showingChallenges = true
                        }
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85)) // #00B4D8
                    }
                    
                    LazyVStack(spacing: 12) {
                        ForEach(buffrPointsService.activeChallenges) { challenge in
                            ChallengeCard(challenge: challenge)
                        }
                    }
                }
                .padding(.horizontal, 16)
                
                // Available Challenges
                VStack(alignment: .leading, spacing: 12) {
                    Text("Available Challenges")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 16)
                    
                    LazyVStack(spacing: 12) {
                        ForEach(buffrPointsService.availableChallenges) { challenge in
                            ChallengeCard(challenge: challenge)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Rewards Tab
    private var rewardsTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Available Rewards
                VStack(alignment: .leading, spacing: 12) {
                    Text("Available Rewards")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 16)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        ForEach(buffrPointsService.availableRewards) { reward in
                            RewardCard(reward: reward)
                        }
                    }
                    .padding(.horizontal, 16)
                }
                
                // Redeemed Rewards
                VStack(alignment: .leading, spacing: 12) {
                    Text("Redeemed Rewards")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 16)
                    
                    LazyVStack(spacing: 12) {
                        ForEach(buffrPointsService.redeemedRewards) { reward in
                            RedeemedRewardCard(reward: reward)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Leaderboard Tab
    private var leaderboardTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Leaderboard Header
                VStack(spacing: 12) {
                    Text("Weekly Leaderboard")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Compete with other Buffr users and climb the ranks!")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 16)
                
                // Leaderboard List
                LazyVStack(spacing: 8) {
                    ForEach(Array(buffrPointsService.leaderboard.enumerated()), id: \.element.id) { index, user in
                        LeaderboardRow(
                            rank: index + 1,
                            user: user,
                            isCurrentUser: user.id == buffrPointsService.currentUserId
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Recent Activity Section
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
                .padding(.horizontal, 16)
            
            LazyVStack(spacing: 8) {
                ForEach(buffrPointsService.recentTransactions) { transaction in
                    PointsTransactionRow(transaction: transaction)
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    // MARK: - Quick Actions Section
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
                .padding(.horizontal, 16)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                QuickActionButton(
                    title: "Daily Check-in",
                    icon: "calendar.badge.checkmark",
                    color: Color(red: 0.0, green: 0.71, blue: 0.85) // #00B4D8
                ) {
                    buffrPointsService.completeDailyCheckIn()
                }
                
                QuickActionButton(
                    title: "Share Achievement",
                    icon: "square.and.arrow.up",
                    color: Color(red: 0.0, green: 0.8, blue: 0.32) // #00C851
                ) {
                    // Share achievement
                }
            }
            .padding(.horizontal, 16)
        }
    }
    
    // MARK: - Helper Methods
    private func getLevelTitle(_ level: Int) -> String {
        switch level {
        case 1...4:
            return "Novice Saver"
        case 5...9:
            return "Skilled Investor"
        case 10...14:
            return "Financial Guru"
        case 15...19:
            return "Wealth Master"
        default:
            return "Buffr Legend"
        }
    }
}

// MARK: - Supporting Views
struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(isSelected ? Color(red: 0.0, green: 0.71, blue: 0.85) : .secondary)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(
                    Rectangle()
                        .fill(isSelected ? Color(red: 0.0, green: 0.71, blue: 0.85).opacity(0.1) : Color.clear)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .semibold))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .monospaced))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct ChallengeCard: View {
    let challenge: Challenge
    
    var body: some View {
        HStack(spacing: 12) {
            // Challenge Icon
            Image(systemName: challenge.icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(challenge.color)
                .cornerRadius(20)
            
            // Challenge Details
            VStack(alignment: .leading, spacing: 4) {
                Text(challenge.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(challenge.description)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                // Progress Bar
                if challenge.isActive {
                    ProgressView(value: Double(challenge.progress), total: Double(challenge.target))
                        .progressViewStyle(LinearProgressViewStyle(tint: challenge.color))
                        .scaleEffect(x: 1, y: 1.5, anchor: .center)
                }
            }
            
            Spacer()
            
            // Points Reward
            VStack(spacing: 4) {
                Text("\(challenge.pointsReward)")
                    .font(.system(size: 16, weight: .bold, design: .monospaced))
                    .foregroundColor(challenge.color)
                
                Text("BP")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct RewardCard: View {
    let reward: Reward
    
    var body: some View {
        VStack(spacing: 12) {
            // Reward Icon
            Image(systemName: reward.icon)
                .font(.system(size: 32, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 60, height: 60)
                .background(reward.color)
                .cornerRadius(30)
            
            // Reward Details
            VStack(spacing: 4) {
                Text(reward.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                Text("\(reward.pointsCost) BP")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(reward.color)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct RedeemedRewardCard: View {
    let reward: Reward
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: reward.icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(reward.color)
                .cornerRadius(20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(reward.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text("Redeemed on \(formatDate(reward.redeemedAt))")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 20))
                .foregroundColor(Color(red: 0.0, green: 0.8, blue: 0.32)) // #00C851
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
    
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "Unknown" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

struct LeaderboardRow: View {
    let rank: Int
    let user: LeaderboardUser
    let isCurrentUser: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Rank
            Text("\(rank)")
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundColor(rank <= 3 ? Color(red: 1.0, green: 0.84, blue: 0.0) : .secondary)
                .frame(width: 30)
            
            // User Avatar
            Circle()
                .fill(isCurrentUser ? Color(red: 0.0, green: 0.71, blue: 0.85) : Color.gray.opacity(0.3))
                .frame(width: 40, height: 40)
                .overlay(
                    Text(user.name.prefix(1).uppercased())
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                )
            
            // User Info
            VStack(alignment: .leading, spacing: 2) {
                Text(user.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text("Level \(user.level)")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Points
            Text("\(user.points)")
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundColor(.primary)
        }
        .padding(16)
        .background(isCurrentUser ? Color(red: 0.0, green: 0.71, blue: 0.85).opacity(0.1) : Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct PointsTransactionRow: View {
    let transaction: PointsTransaction
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.type == "earn" ? "plus.circle.fill" : "minus.circle.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(transaction.type == "earn" ? Color(red: 0.0, green: 0.8, blue: 0.32) : Color(red: 1.0, green: 0.27, blue: 0.27))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.description)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Text(formatDate(transaction.createdAt))
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text("\(transaction.type == "earn" ? "+" : "-")\(transaction.points)")
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundColor(transaction.type == "earn" ? Color(red: 0.0, green: 0.8, blue: 0.32) : Color(red: 1.0, green: 0.27, blue: 0.27))
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(8)
    }
    
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: date)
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
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Placeholder Views
struct RewardsView: View {
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("Rewards Store")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("Rewards store coming soon")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Rewards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview
struct BuffrPointsView_Previews: PreviewProvider {
    static var previews: some View {
        BuffrPointsView()
    }
}
