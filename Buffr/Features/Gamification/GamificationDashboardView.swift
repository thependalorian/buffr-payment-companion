//
//  GamificationDashboardView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

// MARK: - Gamification Dashboard View
struct GamificationDashboardView: View {
    @StateObject private var pointsService = BuffrPointsService()
    @State private var showingLevelUpAnimation = false
    @State private var showingBadgeAnimation = false
    @State private var selectedBadge: Badge?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: .buffrSpacingL) {
                    // Header with points and level
                    pointsHeaderSection
                    
                    // Level progress bar
                    levelProgressSection
                    
                    // Quick stats
                    quickStatsSection
                    
                    // Active challenges
                    challengesSection
                    
                    // Badges showcase
                    badgesSection
                    
                    // Streaks
                    streaksSection
                    
                    // Financial education
                    educationSection
                    
                    // Rewards
                    rewardsSection
                    
                    // Leaderboard
                    leaderboardSection
                }
                .padding(.buffrSpacingM)
            }
            .background(Color.buffrBackground)
            .navigationTitle("Buffr Points")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                pointsService.loadUserState()
            }
            .overlay(
                // Level up animation overlay
                Group {
                    if pointsService.showingLevelUpAnimation {
                        LevelUpAnimationView(
                            show: $pointsService.showingLevelUpAnimation,
                            newLevel: pointsService.newLevelReached,
                            bonusPoints: pointsService.newLevelReached * 50
                        )
                    }
                }
            )
            .overlay(
                // Badge unlock animation overlay
                Group {
                    if showingBadgeAnimation, let badge = selectedBadge {
                        BadgeUnlockAnimationView(
                            show: $showingBadgeAnimation,
                            badge: badge
                        )
                    }
                }
            )
        }
    }
    
    // MARK: - Points Header Section
    private var pointsHeaderSection: some View {
        VStack(spacing: .buffrSpacingM) {
            HStack {
                VStack(alignment: .leading, spacing: .buffrSpacingXS) {
                    Text("Your Points")
                        .font(.buffrSubheadline)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Text("\(pointsService.currentPoints)")
                        .font(.buffrLargeTitle)
                        .foregroundColor(.buffrText)
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: .buffrSpacingXS) {
                    Text("Level")
                        .font(.buffrSubheadline)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Text("\(pointsService.currentLevel)")
                        .font(.buffrTitle1)
                        .foregroundColor(.buffrPrimary)
                        .fontWeight(.bold)
                }
            }
            
            // User segment indicator
            HStack {
                Image(systemName: userSegmentIcon)
                    .foregroundColor(userSegmentColor)
                
                Text(userSegmentTitle)
                    .font(.buffrCaption1)
                    .foregroundColor(userSegmentColor)
                
                Spacer()
                
                Text("Engagement: \(Int(pointsService.engagementScore * 100))%")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrTextSecondary)
            }
            .padding(.buffrSpacingS)
            .background(userSegmentColor.opacity(0.1))
            .cornerRadius(8)
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
    
    // MARK: - Level Progress Section
    private var levelProgressSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Level Progress")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Text("\(pointsService.pointsToNextLevel) to next level")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrTextSecondary)
            }
            
            ProgressView(value: pointsService.levelProgress)
                .progressViewStyle(LinearProgressViewStyle(tint: .buffrPrimary))
                .scaleEffect(x: 1, y: 2, anchor: .center)
            
            HStack {
                Text("Level \(pointsService.currentLevel)")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrTextSecondary)
                
                Spacer()
                
                Text("Level \(pointsService.currentLevel + 1)")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrTextSecondary)
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
    
    // MARK: - Quick Stats Section
    private var quickStatsSection: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: .buffrSpacingM) {
            StatCard(
                title: "Total Earned",
                value: "\(pointsService.totalEarnedPoints())",
                icon: "arrow.up.circle.fill",
                color: .buffrSuccess
            )
            
            StatCard(
                title: "Total Spent",
                value: "\(pointsService.totalSpentPoints())",
                icon: "arrow.down.circle.fill",
                color: .buffrError
            )
            
            StatCard(
                title: "Badges",
                value: "\(pointsService.badges.filter { $0.isUnlocked }.count)",
                icon: "star.fill",
                color: .buffrWarning
            )
            
            StatCard(
                title: "Challenges",
                value: "\(pointsService.activeChallenges.filter { $0.isCompleted }.count)",
                icon: "trophy.fill",
                color: .buffrPrimary
            )
        }
    }
    
    // MARK: - Challenges Section
    private var challengesSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Active Challenges")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to challenges view
                }
                .font(.buffrCaption1)
                .foregroundColor(.buffrPrimary)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: .buffrSpacingM) {
                    ForEach(pointsService.activeChallenges.prefix(3)) { challenge in
                        ChallengeCard(challenge: challenge) {
                            pointsService.completeChallenge(challenge)
                        }
                    }
                }
                .padding(.horizontal, .buffrSpacingM)
            }
        }
    }
    
    // MARK: - Badges Section
    private var badgesSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Badges")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to badges view
                }
                .font(.buffrCaption1)
                .foregroundColor(.buffrPrimary)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: .buffrSpacingM) {
                ForEach(pointsService.badges.prefix(8)) { badge in
                    BadgeCard(badge: badge) {
                        selectedBadge = badge
                        showingBadgeAnimation = true
                    }
                }
            }
        }
    }
    
    // MARK: - Streaks Section
    private var streaksSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Streaks")
                .font(.buffrHeadline)
                .foregroundColor(.buffrText)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: .buffrSpacingM) {
                ForEach(pointsService.streaks) { streak in
                    StreakCard(streak: streak)
                }
            }
        }
    }
    
    // MARK: - Education Section
    private var educationSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Financial Education")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to education view
                }
                .font(.buffrCaption1)
                .foregroundColor(.buffrPrimary)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: .buffrSpacingM) {
                    ForEach(pointsService.financialEducationModules.prefix(3)) { module in
                        EducationCard(module: module) {
                            pointsService.completeEducationModule(module)
                        }
                    }
                }
                .padding(.horizontal, .buffrSpacingM)
            }
        }
    }
    
    // MARK: - Rewards Section
    private var rewardsSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Available Rewards")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to rewards view
                }
                .font(.buffrCaption1)
                .foregroundColor(.buffrPrimary)
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: .buffrSpacingM) {
                ForEach(pointsService.availableRewards.prefix(4)) { reward in
                    RewardCard(reward: reward) {
                        _ = pointsService.redeemReward(reward)
                    }
                }
            }
        }
    }
    
    // MARK: - Leaderboard Section
    private var leaderboardSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Leaderboard")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to leaderboard view
                }
                .font(.buffrCaption1)
                .foregroundColor(.buffrPrimary)
            }
            
            VStack(spacing: .buffrSpacingS) {
                ForEach(pointsService.leaderboard.prefix(5)) { entry in
                    LeaderboardRow(entry: entry)
                }
            }
            .padding(.buffrSpacingM)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Computed Properties
    private var userSegmentIcon: String {
        switch pointsService.userSegment {
        case .newUser: return "person.circle"
        case .activeUser: return "person.circle.fill"
        case .engagedUser: return "star.circle.fill"
        case .powerUser: return "crown.fill"
        }
    }
    
    private var userSegmentColor: Color {
        switch pointsService.userSegment {
        case .newUser: return .buffrTextSecondary
        case .activeUser: return .buffrPrimary
        case .engagedUser: return .buffrSecondary
        case .powerUser: return .buffrWarning
        }
    }
    
    private var userSegmentTitle: String {
        switch pointsService.userSegment {
        case .newUser: return "New User"
        case .activeUser: return "Active User"
        case .engagedUser: return "Engaged User"
        case .powerUser: return "Power User"
        }
    }
}

// MARK: - Supporting Views

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: .buffrSpacingS) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.buffrTitle3)
                .foregroundColor(.buffrText)
                .fontWeight(.bold)
            
            Text(title)
                .font(.buffrCaption1)
                .foregroundColor(.buffrTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.buffrSpacingM)
        .background(Color.buffrSurface)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct ChallengeCard: View {
    let challenge: Challenge
    let onComplete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingS) {
            HStack {
                Text(challenge.title)
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Text("+\(challenge.pointsReward)")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrSuccess)
                    .padding(.buffrSpacingXS)
                    .background(Color.buffrSuccess.opacity(0.1))
                    .cornerRadius(4)
            }
            
            Text(challenge.description)
                .font(.buffrCaption1)
                .foregroundColor(.buffrTextSecondary)
                .lineLimit(2)
            
            ProgressView(value: challenge.progress)
                .progressViewStyle(LinearProgressViewStyle(tint: .buffrPrimary))
            
            HStack {
                Text("\(Int(challenge.progress * 100))% Complete")
                    .font(.buffrCaption2)
                    .foregroundColor(.buffrTextSecondary)
                
                Spacer()
                
                if challenge.progress >= 1.0 {
                    Button("Complete") {
                        onComplete()
                    }
                    .font(.buffrCaption1)
                    .foregroundColor(.white)
                    .padding(.horizontal, .buffrSpacingS)
                    .padding(.vertical, .buffrSpacingXS)
                    .background(Color.buffrSuccess)
                    .cornerRadius(6)
                }
            }
        }
        .padding(.buffrSpacingM)
        .frame(width: 200)
        .background(Color.buffrSurface)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct BadgeCard: View {
    let badge: Badge
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: .buffrSpacingS) {
            ZStack {
                Circle()
                    .fill(badge.isUnlocked ? Color.buffrWarning : Color.buffrBorder)
                    .frame(width: 50, height: 50)
                
                Image(systemName: badge.icon)
                    .font(.title3)
                    .foregroundColor(badge.isUnlocked ? .white : .buffrTextSecondary)
            }
            
            Text(badge.title)
                .font(.buffrCaption2)
                .foregroundColor(.buffrText)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .onTapGesture {
            if badge.isUnlocked {
                onTap()
            }
        }
        .opacity(badge.isUnlocked ? 1.0 : 0.5)
    }
}

struct StreakCard: View {
    let streak: Streak
    
    var body: some View {
        VStack(spacing: .buffrSpacingS) {
            Image(systemName: streakIcon)
                .font(.title2)
                .foregroundColor(streakColor)
            
            Text("\(streak.currentCount)")
                .font(.buffrTitle3)
                .foregroundColor(.buffrText)
                .fontWeight(.bold)
            
            Text(streakTitle)
                .font(.buffrCaption1)
                .foregroundColor(.buffrTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.buffrSpacingM)
        .background(Color.buffrSurface)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var streakIcon: String {
        switch streak.type {
        case .dailyLogin: return "calendar"
        case .savings: return "banknote"
        case .education: return "book"
        }
    }
    
    private var streakColor: Color {
        switch streak.type {
        case .dailyLogin: return .buffrPrimary
        case .savings: return .buffrSuccess
        case .education: return .buffrSecondary
        }
    }
    
    private var streakTitle: String {
        switch streak.type {
        case .dailyLogin: return "Login Streak"
        case .savings: return "Savings Streak"
        case .education: return "Learning Streak"
        }
    }
}

struct EducationCard: View {
    let module: EducationModule
    let onComplete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingS) {
            HStack {
                Image(systemName: "graduationcap.fill")
                    .foregroundColor(.buffrSecondary)
                
                Spacer()
                
                Text("+\(module.pointsReward)")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrSuccess)
                    .padding(.buffrSpacingXS)
                    .background(Color.buffrSuccess.opacity(0.1))
                    .cornerRadius(4)
            }
            
            Text(module.title)
                .font(.buffrHeadline)
                .foregroundColor(.buffrText)
                .lineLimit(2)
            
            Text(module.description)
                .font(.buffrCaption1)
                .foregroundColor(.buffrTextSecondary)
                .lineLimit(3)
            
            HStack {
                Text("\(module.estimatedTimeMinutes) min")
                    .font(.buffrCaption2)
                    .foregroundColor(.buffrTextSecondary)
                
                Spacer()
                
                if !module.isCompleted {
                    Button("Start") {
                        onComplete()
                    }
                    .font(.buffrCaption1)
                    .foregroundColor(.white)
                    .padding(.horizontal, .buffrSpacingS)
                    .padding(.vertical, .buffrSpacingXS)
                    .background(Color.buffrSecondary)
                    .cornerRadius(6)
                } else {
                    Text("Completed")
                        .font(.buffrCaption1)
                        .foregroundColor(.buffrSuccess)
                }
            }
        }
        .padding(.buffrSpacingM)
        .frame(width: 200)
        .background(Color.buffrSurface)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct RewardCard: View {
    let reward: Reward
    let onRedeem: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingS) {
            HStack {
                Text(reward.title)
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Text("\(reward.pointsCost)")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrWarning)
                    .padding(.buffrSpacingXS)
                    .background(Color.buffrWarning.opacity(0.1))
                    .cornerRadius(4)
            }
            
            Text(reward.description)
                .font(.buffrCaption1)
                .foregroundColor(.buffrTextSecondary)
                .lineLimit(2)
            
            Spacer()
            
            Button("Redeem") {
                onRedeem()
            }
            .font(.buffrCaption1)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.buffrSpacingS)
            .background(reward.isAvailable ? Color.buffrPrimary : Color.buffrBorder)
            .cornerRadius(8)
            .disabled(!reward.isAvailable)
        }
        .padding(.buffrSpacingM)
        .frame(height: 120)
        .background(Color.buffrSurface)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct LeaderboardRow: View {
    let entry: LeaderboardEntry
    
    var body: some View {
        HStack(spacing: .buffrSpacingM) {
            // Rank
            Text("#\(entry.rank)")
                .font(.buffrHeadline)
                .foregroundColor(rankColor)
                .frame(width: 30)
            
            // Avatar
            Circle()
                .fill(rankColor.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(
                    Text(String(entry.username.prefix(1)).uppercased())
                        .font(.buffrHeadline)
                        .foregroundColor(rankColor)
                )
            
            // Username and level
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.username)
                    .font(.buffrBody)
                    .foregroundColor(.buffrText)
                
                Text("Level \(entry.level)")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrTextSecondary)
            }
            
            Spacer()
            
            // Points
            Text("\(entry.points)")
                .font(.buffrHeadline)
                .foregroundColor(.buffrPrimary)
        }
        .padding(.buffrSpacingS)
    }
    
    private var rankColor: Color {
        switch entry.rank {
        case 1: return .buffrWarning
        case 2: return .buffrTextSecondary
        case 3: return Color.orange
        default: return .buffrPrimary
        }
    }
}

// MARK: - Preview
struct GamificationDashboardView_Previews: PreviewProvider {
    static var previews: some View {
        GamificationDashboardView()
    }
}
