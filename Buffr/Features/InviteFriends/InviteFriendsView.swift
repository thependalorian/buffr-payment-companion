//
//  InviteFriendsView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI
import MessageUI

struct InviteFriendsView: View {
    @StateObject private var viewModel = InviteFriendsViewModel()
    @State private var showingShareSheet = false
    @State private var showingReferralCode = false
    @State private var selectedInviteMethod: InviteMethod?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Section
                    headerSection
                    
                    // Rewards Section
                    rewardsSection
                    
                    // Invite Methods
                    inviteMethodsSection
                    
                    // Referral Code
                    referralCodeSection
                    
                    // Invited Friends
                    invitedFriendsSection
                    
                    // Leaderboard
                    leaderboardSection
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
    
    // MARK: - Header Section
    
    private var headerSection: some View {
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
                    Text("\(viewModel.totalPointsEarned)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Text("Points Earned")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Progress towards next reward
            if let nextReward = viewModel.nextReward {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Next Reward: \(nextReward.title)")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        Spacer()
                        
                        Text("\(viewModel.invitedFriendsCount)/\(nextReward.requiredInvites)")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                    }
                    
                    ProgressView(value: Double(viewModel.invitedFriendsCount), total: Double(nextReward.requiredInvites))
                        .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                        .scaleEffect(x: 1, y: 2, anchor: .center)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Rewards Section
    
    private var rewardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Rewards")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(viewModel.availableRewards) { reward in
                    RewardCard(reward: reward, isEarned: viewModel.invitedFriendsCount >= reward.requiredInvites)
                }
            }
        }
    }
    
    // MARK: - Invite Methods Section
    
    private var inviteMethodsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Invite Methods")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(InviteMethod.allCases) { method in
                    InviteMethodCard(method: method) {
                        selectedInviteMethod = method
                    }
                }
            }
        }
    }
    
    // MARK: - Referral Code Section
    
    private var referralCodeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Your Referral Code")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button("View Details") {
                    showingReferralCode = true
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            
            HStack {
                Text(viewModel.referralCode)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                
                Spacer()
                
                Button(action: {
                    UIPasteboard.general.string = viewModel.referralCode
                    // Show success feedback
                }) {
                    Image(systemName: "doc.on.doc")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
        }
    }
    
    // MARK: - Invited Friends Section
    
    private var invitedFriendsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Invited Friends")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(viewModel.invitedFriendsCount) friends")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            if viewModel.invitedFriends.isEmpty {
                EmptyStateView(
                    icon: "person.2",
                    title: "No Friends Invited Yet",
                    message: "Start inviting friends to earn Buffr Points and unlock rewards!"
                ) {
                    showingShareSheet = true
                }
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(viewModel.invitedFriends.prefix(5)) { friend in
                        InvitedFriendRow(friend: friend)
                    }
                    
                    if viewModel.invitedFriends.count > 5 {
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
    
    // MARK: - Leaderboard Section
    
    private var leaderboardSection: some View {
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
            
            if viewModel.leaderboard.isEmpty {
                EmptyStateView(
                    icon: "trophy",
                    title: "No Leaderboard Data",
                    message: "Invite friends to see your ranking!"
                )
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(Array(viewModel.leaderboard.prefix(5).enumerated()), id: \.element.id) { index, user in
                        LeaderboardRow(user: user, rank: index + 1, isCurrentUser: user.id == viewModel.currentUserId)
                    }
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct RewardCard: View {
    let reward: InviteReward
    let isEarned: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: reward.icon)
                .font(.title)
                .foregroundColor(isEarned ? .green : .secondary)
            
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
        .background(isEarned ? Color.green.opacity(0.1) : Color(.systemGray6))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isEarned ? Color.green : Color.clear, lineWidth: 2)
        )
    }
}

struct InviteMethodCard: View {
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

struct InvitedFriendRow: View {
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

struct LeaderboardRow: View {
    let user: LeaderboardUser
    let rank: Int
    let isCurrentUser: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Rank
            Text("\(rank)")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(rank <= 3 ? .orange : .secondary)
                .frame(width: 24)
            
            // Profile Image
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
            
            // Name
            Text(user.name)
                .font(.subheadline)
                .fontWeight(isCurrentUser ? .semibold : .medium)
                .foregroundColor(.primary)
            
            Spacer()
            
            // Stats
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
        .background(isCurrentUser ? Color.blue.opacity(0.1) : Color.clear)
        .cornerRadius(8)
    }
}

// MARK: - Supporting Models

struct InviteReward: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let points: Int
    let requiredInvites: Int
    let icon: String
    let isUnlocked: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, title, description, points
        case requiredInvites = "required_invites"
        case icon
        case isUnlocked = "is_unlocked"
    }
}

enum InviteMethod: String, CaseIterable, Identifiable {
    case share = "share"
    case sms = "sms"
    case email = "email"
    case social = "social"
    case qr = "qr"
    case link = "link"
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .share: return "Share"
        case .sms: return "SMS"
        case .email: return "Email"
        case .social: return "Social Media"
        case .qr: return "QR Code"
        case .link: return "Copy Link"
        }
    }
    
    var icon: String {
        switch self {
        case .share: return "square.and.arrow.up"
        case .sms: return "message"
        case .email: return "envelope"
        case .social: return "person.2"
        case .qr: return "qrcode"
        case .link: return "link"
        }
    }
    
    var color: Color {
        switch self {
        case .share: return .blue
        case .sms: return .green
        case .email: return .orange
        case .social: return .purple
        case .qr: return .red
        case .link: return .gray
        }
    }
}

struct InvitedFriend: Codable, Identifiable {
    let id: String
    let name: String
    let email: String?
    let phone: String?
    let profileImageUrl: String?
    let status: FriendStatus
    let pointsEarned: Int
    let invitedDate: Date
    let joinedDate: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, name, email, phone
        case profileImageUrl = "profile_image_url"
        case status
        case pointsEarned = "points_earned"
        case invitedDate = "invited_date"
        case joinedDate = "joined_date"
    }
}

enum FriendStatus: String, Codable, CaseIterable {
    case invited = "invited"
    case joined = "joined"
    case active = "active"
    case inactive = "inactive"
    
    var displayName: String {
        switch self {
        case .invited: return "Invited"
        case .joined: return "Joined"
        case .active: return "Active"
        case .inactive: return "Inactive"
        }
    }
    
    var color: Color {
        switch self {
        case .invited: return .orange
        case .joined: return .green
        case .active: return .blue
        case .inactive: return .gray
        }
    }
}

struct LeaderboardUser: Codable, Identifiable {
    let id: String
    let name: String
    let profileImageUrl: String?
    let invitesCount: Int
    let pointsEarned: Int
    let rank: Int
    
    enum CodingKeys: String, CodingKey {
        case id, name
        case profileImageUrl = "profile_image_url"
        case invitesCount = "invites_count"
        case pointsEarned = "points_earned"
        case rank
    }
}

// MARK: - Date Formatter

private let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    return formatter
}()

// MARK: - Preview

struct InviteFriendsView_Previews: PreviewProvider {
    static var previews: some View {
        InviteFriendsView()
    }
}
