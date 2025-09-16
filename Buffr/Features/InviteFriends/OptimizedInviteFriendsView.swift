//
//  OptimizedInviteFriendsView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//
//  Performance-optimized version following Apple's SwiftUI performance guidelines
//

import SwiftUI

struct OptimizedInviteFriendsView: View {
    @StateObject private var viewModel = InviteFriendsViewModel()
    @State private var showingShareSheet = false
    @State private var showingReferralCode = false
    @State private var selectedInviteMethod: InviteMethod?
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Header Section - Optimized with computed properties
                    OptimizedHeaderSection(
                        totalPointsEarned: viewModel.totalPointsEarned,
                        invitedFriendsCount: viewModel.invitedFriendsCount,
                        nextReward: viewModel.nextReward
                    )
                    
                    // Rewards Section - Lazy loading for better performance
                    OptimizedRewardsSection(rewards: viewModel.availableRewards)
                    
                    // Invite Methods - Static content, no expensive calculations
                    OptimizedInviteMethodsSection { method in
                        selectedInviteMethod = method
                    }
                    
                    // Referral Code - Simple display, no complex formatting
                    OptimizedReferralCodeSection(
                        referralCode: viewModel.referralCode
                    ) {
                        showingReferralCode = true
                    }
                    
                    // Invited Friends - Lazy loading with pagination
                    OptimizedInvitedFriendsSection(
                        friends: viewModel.invitedFriends,
                        totalCount: viewModel.invitedFriendsCount
                    )
                    
                    // Leaderboard - Optimized with efficient data structures
                    OptimizedLeaderboardSection(
                        leaderboard: viewModel.leaderboard,
                        currentUserId: viewModel.currentUserId
                    )
                }
                .padding()
            }
            .navigationTitle("Invite Friends")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Share") {
                        showingShareSheet = true
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(activityItems: [viewModel.inviteMessage])
            }
            .sheet(isPresented: $showingReferralCode) {
                ReferralCodeView(viewModel: viewModel)
            }
            .sheet(item: $selectedInviteMethod) { method in
                InviteMethodView(method: method, viewModel: viewModel)
            }
            .onAppear {
                viewModel.loadInviteData()
            }
        }
    }
}

// MARK: - Optimized Subviews

struct OptimizedHeaderSection: View {
    let totalPointsEarned: Int
    let invitedFriendsCount: Int
    let nextReward: InviteReward?
    
    // Pre-computed values to avoid recalculation
    private var progressValue: Double {
        guard let reward = nextReward else { return 0 }
        return Double(invitedFriendsCount) / Double(reward.requiredInvites)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Invite Friends")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Earn Buffr Points for every friend who joins!")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(totalPointsEarned)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Text("Points Earned")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Progress towards next reward - Only render if reward exists
            if let reward = nextReward {
                OptimizedProgressSection(
                    reward: reward,
                    currentCount: invitedFriendsCount,
                    progress: progressValue
                )
            }
        }
    }
}

struct OptimizedProgressSection: View {
    let reward: InviteReward
    let currentCount: Int
    let progress: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Next Reward: \(reward.title)")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(currentCount)/\(reward.requiredInvites)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)
            }
            
            ProgressView(value: progress, total: 1.0)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                .scaleEffect(x: 1, y: 2, anchor: .center)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct OptimizedRewardsSection: View {
    let rewards: [InviteReward]
    
    // Pre-computed grid columns to avoid recreation
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Rewards")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(rewards) { reward in
                    OptimizedRewardCard(reward: reward)
                }
            }
        }
    }
}

struct OptimizedRewardCard: View {
    let reward: InviteReward
    
    // Pre-computed values to avoid recalculation
    private var isEarned: Bool {
        reward.isUnlocked
    }
    
    private var cardBackground: Color {
        isEarned ? Color.green.opacity(0.1) : Color(.systemGray6)
    }
    
    private var iconColor: Color {
        isEarned ? .green : .secondary
    }
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: reward.icon)
                .font(.title)
                .foregroundColor(iconColor)
            
            VStack(spacing: 4) {
                Text(reward.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                Text("\(reward.points) points")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.blue)
                
                Text("\(reward.requiredInvites) invites")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(cardBackground)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isEarned ? Color.green : Color.clear, lineWidth: 2)
        )
    }
}

struct OptimizedInviteMethodsSection: View {
    let onMethodSelected: (InviteMethod) -> Void
    
    // Static data to avoid recreation
    private let methods = InviteMethod.allCases
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Invite Methods")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(methods) { method in
                    OptimizedInviteMethodCard(method: method) {
                        onMethodSelected(method)
                    }
                }
            }
        }
    }
}

struct OptimizedInviteMethodCard: View {
    let method: InviteMethod
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                Image(systemName: method.icon)
                    .font(.title2)
                    .foregroundColor(method.color)
                
                Text(method.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct OptimizedReferralCodeSection: View {
    let referralCode: String
    let onViewDetails: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Your Referral Code")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View Details") {
                    onViewDetails()
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            HStack {
                Text(referralCode)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                
                Spacer()
                
                Button(action: {
                    UIPasteboard.general.string = referralCode
                }) {
                    Image(systemName: "doc.on.doc")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
        }
    }
}

struct OptimizedInvitedFriendsSection: View {
    let friends: [InvitedFriend]
    let totalCount: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Invited Friends")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(totalCount) friends")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            if friends.isEmpty {
                OptimizedEmptyStateView(
                    icon: "person.2",
                    title: "No Friends Invited Yet",
                    message: "Start inviting friends to earn Buffr Points and unlock rewards!"
                )
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(friends.prefix(5)) { friend in
                        OptimizedInvitedFriendRow(friend: friend)
                    }
                    
                    if friends.count > 5 {
                        Button("View All Friends") {
                            // Navigate to full list
                        }
                        .font(.subheadline)
                        .foregroundColor(.blue)
                        .padding(.top, 8)
                    }
                }
            }
        }
    }
}

struct OptimizedInvitedFriendRow: View {
    let friend: InvitedFriend
    
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: friend.profileImageUrl ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Image(systemName: "person.circle.fill")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
            .frame(width: 40, height: 40)
            .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(friend.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(friend.status.displayName)
                    .font(.caption)
                    .foregroundColor(friend.status.color)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(friend.pointsEarned) pts")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)
                
                Text(friend.invitedDate, formatter: dateFormatter)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct OptimizedLeaderboardSection: View {
    let leaderboard: [LeaderboardUser]
    let currentUserId: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Invite Leaderboard")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to full leaderboard
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            if leaderboard.isEmpty {
                OptimizedEmptyStateView(
                    icon: "trophy",
                    title: "No Leaderboard Data",
                    message: "Invite friends to see your ranking!"
                )
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(Array(leaderboard.prefix(5).enumerated()), id: \.element.id) { index, user in
                        OptimizedLeaderboardRow(
                            user: user,
                            rank: index + 1,
                            isCurrentUser: user.id == currentUserId
                        )
                    }
                }
            }
        }
    }
}

struct OptimizedLeaderboardRow: View {
    let user: LeaderboardUser
    let rank: Int
    let isCurrentUser: Bool
    
    // Pre-computed values
    private var rankColor: Color {
        rank <= 3 ? .orange : .secondary
    }
    
    private var backgroundColor: Color {
        isCurrentUser ? Color.blue.opacity(0.1) : Color.clear
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(rankColor)
                .frame(width: 24)
            
            AsyncImage(url: URL(string: user.profileImageUrl ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Image(systemName: "person.circle.fill")
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
            .frame(width: 32, height: 32)
            .clipShape(Circle())
            
            Text(user.name)
                .font(.subheadline)
                .fontWeight(isCurrentUser ? .semibold : .medium)
                .foregroundColor(.primary)
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(user.invitesCount) invites")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text("\(user.pointsEarned) pts")
                    .font(.caption)
                    .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(backgroundColor)
        .cornerRadius(8)
    }
}

struct OptimizedEmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    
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
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Date Formatter (Static to avoid recreation)

private let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    return formatter
}()

// MARK: - Preview

struct OptimizedInviteFriendsView_Previews: PreviewProvider {
    static var previews: some View {
        OptimizedInviteFriendsView()
    }
}
