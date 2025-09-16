//
//  GroupWalletView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Main view for group wallet functionality
//

import SwiftUI

struct GroupWalletView: View {
    @StateObject private var groupWalletService = GroupWalletService.shared
    @State private var selectedTab = 0
    @State private var showingCreateGroup = false
    @State private var showingInvitations = false
    @State private var showingPaymentRequests = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Tab Selection
                tabSelectionView
                
                // Content
                TabView(selection: $selectedTab) {
                    groupsListView
                        .tag(0)
                    
                    invitationsView
                        .tag(1)
                    
                    paymentRequestsView
                        .tag(2)
                    
                    activitiesView
                        .tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
            .navigationTitle("Group Wallets")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateGroup = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.blue)
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showingInvitations = true }) {
                        ZStack {
                            Image(systemName: "envelope")
                                .foregroundColor(.blue)
                            
                            if !groupWalletService.pendingInvitations.isEmpty {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 8, height: 8)
                                    .offset(x: 8, y: -8)
                            }
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $showingCreateGroup) {
            CreateGroupView()
        }
        .sheet(isPresented: $showingInvitations) {
            GroupInvitationsView()
        }
        .sheet(isPresented: $showingPaymentRequests) {
            PaymentRequestsView()
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Split Bills & Share Expenses")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Create groups, track expenses, and settle balances")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(groupWalletService.groups.count)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    
                    Text("Groups")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Quick Stats
            HStack(spacing: 20) {
                StatCard(
                    title: "Pending",
                    value: "\(groupWalletService.pendingInvitations.count)",
                    icon: "envelope",
                    color: .orange
                )
                
                StatCard(
                    title: "Requests",
                    value: "\(groupWalletService.pendingPaymentRequests.count)",
                    icon: "dollarsign.circle",
                    color: .green
                )
                
                StatCard(
                    title: "Active",
                    value: "\(groupWalletService.groups.filter { $0.isActive }.count)",
                    icon: "checkmark.circle",
                    color: .blue
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }
    
    // MARK: - Tab Selection View
    
    private var tabSelectionView: some View {
        HStack(spacing: 0) {
            TabButton(
                title: "Groups",
                icon: "person.3.fill",
                isSelected: selectedTab == 0,
                action: { selectedTab = 0 }
            )
            
            TabButton(
                title: "Invitations",
                icon: "envelope.fill",
                isSelected: selectedTab == 1,
                action: { selectedTab = 1 },
                badge: groupWalletService.pendingInvitations.count
            )
            
            TabButton(
                title: "Requests",
                icon: "dollarsign.circle.fill",
                isSelected: selectedTab == 2,
                action: { selectedTab = 2 },
                badge: groupWalletService.pendingPaymentRequests.count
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
    
    // MARK: - Groups List View
    
    private var groupsListView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if groupWalletService.groups.isEmpty {
                    emptyGroupsView
                } else {
                    ForEach(groupWalletService.groups) { group in
                        NavigationLink(destination: GroupDetailView(group: group)) {
                            GroupCard(group: group)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
            .padding()
        }
        .refreshable {
            await refreshGroups()
        }
    }
    
    // MARK: - Invitations View
    
    private var invitationsView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if groupWalletService.pendingInvitations.isEmpty {
                    emptyInvitationsView
                } else {
                    ForEach(groupWalletService.pendingInvitations) { invitation in
                        InvitationCard(invitation: invitation)
                    }
                }
            }
            .padding()
        }
        .refreshable {
            await refreshInvitations()
        }
    }
    
    // MARK: - Payment Requests View
    
    private var paymentRequestsView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if groupWalletService.pendingPaymentRequests.isEmpty {
                    emptyPaymentRequestsView
                } else {
                    ForEach(groupWalletService.pendingPaymentRequests) { request in
                        PaymentRequestCard(paymentRequest: request)
                    }
                }
            }
            .padding()
        }
        .refreshable {
            await refreshPaymentRequests()
        }
    }
    
    // MARK: - Activities View
    
    private var activitiesView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if groupWalletService.activities.isEmpty {
                    emptyActivitiesView
                } else {
                    ForEach(groupWalletService.activities) { activity in
                        ActivityCard(activity: activity)
                    }
                }
            }
            .padding()
        }
        .refreshable {
            await refreshActivities()
        }
    }
    
    // MARK: - Empty States
    
    private var emptyGroupsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.3")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Groups Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Create your first group to start splitting bills and sharing expenses with friends")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: { showingCreateGroup = true }) {
                Text("Create Group")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding(40)
    }
    
    private var emptyInvitationsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "envelope")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Pending Invitations")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("You'll see group invitations here when friends invite you to join their groups")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
    
    private var emptyPaymentRequestsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "dollarsign.circle")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Payment Requests")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Payment requests from group members will appear here")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
    
    private var emptyActivitiesView: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Recent Activity")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Group activities and updates will appear here")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
    
    // MARK: - Refresh Methods
    
    private func refreshGroups() async {
        // Implementation for refreshing groups
    }
    
    private func refreshInvitations() async {
        // Implementation for refreshing invitations
    }
    
    private func refreshPaymentRequests() async {
        // Implementation for refreshing payment requests
    }
    
    private func refreshActivities() async {
        // Implementation for refreshing activities
    }
}

// MARK: - Supporting Views

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct TabButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    let badge: Int?
    
    init(title: String, icon: String, isSelected: Bool, action: @escaping () -> Void, badge: Int? = nil) {
        self.title = title
        self.icon = icon
        self.isSelected = isSelected
        self.action = action
        self.badge = badge
    }
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(isSelected ? .blue : .gray)
                    
                    if let badge = badge, badge > 0 {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 16, height: 16)
                            .overlay(
                                Text("\(badge)")
                                    .font(.caption2)
                                    .foregroundColor(.white)
                            )
                            .offset(x: 12, y: -12)
                    }
                }
                
                Text(title)
                    .font(.caption)
                    .foregroundColor(isSelected ? .blue : .gray)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.blue.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct GroupCard: View {
    let group: GroupWallet
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(group.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    if let description = group.description {
                        Text(description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("N$\(group.balance.outstandingBalance, specifier: "%.2f")")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(group.balance.outstandingBalance > 0 ? .red : .green)
                    
                    Text("Outstanding")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            HStack {
                HStack(spacing: -8) {
                    ForEach(Array(group.members.prefix(4).enumerated()), id: \.offset) { index, member in
                        Circle()
                            .fill(Color.blue.opacity(0.7))
                            .frame(width: 32, height: 32)
                            .overlay(
                                Text(String(member.displayName.prefix(1)).uppercased())
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color(.systemBackground), lineWidth: 2)
                            )
                    }
                    
                    if group.members.count > 4 {
                        Circle()
                            .fill(Color.gray.opacity(0.7))
                            .frame(width: 32, height: 32)
                            .overlay(
                                Text("+\(group.members.count - 4)")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                            )
                            .overlay(
                                Circle()
                                    .stroke(Color(.systemBackground), lineWidth: 2)
                            )
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(group.members.count) members")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("\(group.expenses.count) expenses")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct InvitationCard: View {
    let invitation: GroupInvitation
    @StateObject private var groupWalletService = GroupWalletService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(invitation.groupName)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("Invited by \(invitation.invitedByUsername)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text("Pending")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.orange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.2))
                    .cornerRadius(8)
            }
            
            if let message = invitation.message {
                Text(message)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .padding()
                    .background(Color(.tertiarySystemBackground))
                    .cornerRadius(8)
            }
            
            HStack(spacing: 12) {
                Button(action: { respondToInvitation(accept: false) }) {
                    Text("Decline")
                        .font(.headline)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Button(action: { respondToInvitation(accept: true) }) {
                    Text("Accept")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private func respondToInvitation(accept: Bool) {
        Task {
            let result = await groupWalletService.respondToInvitation(invitationId: invitation.id, accept: accept)
            switch result {
            case .success:
                // Handle success
                break
            case .failure(let error):
                // Handle error
                print("Error responding to invitation: \(error.localizedDescription)")
            }
        }
    }
}

struct PaymentRequestCard: View {
    let paymentRequest: PaymentRequest
    @StateObject private var groupWalletService = GroupWalletService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Payment Request")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("From group member")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text("N$\(paymentRequest.amount, specifier: "%.2f")")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            
            if let description = paymentRequest.description {
                Text(description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .padding()
                    .background(Color(.tertiarySystemBackground))
                    .cornerRadius(8)
            }
            
            HStack(spacing: 12) {
                Button(action: { respondToPaymentRequest(accept: false) }) {
                    Text("Decline")
                        .font(.headline)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                }
                
                Button(action: { respondToPaymentRequest(accept: true) }) {
                    Text("Pay")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    private func respondToPaymentRequest(accept: Bool) {
        Task {
            let result = await groupWalletService.respondToPaymentRequest(requestId: paymentRequest.id, accept: accept)
            switch result {
            case .success:
                // Handle success
                break
            case .failure(let error):
                // Handle error
                print("Error responding to payment request: \(error.localizedDescription)")
            }
        }
    }
}

struct ActivityCard: View {
    let activity: GroupActivity
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: activity.type.icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40, height: 40)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(activity.description)
                    .font(.body)
                    .fontWeight(.medium)
                
                Text(activity.createdAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

#Preview {
    GroupWalletView()
}
