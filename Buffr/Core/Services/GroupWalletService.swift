//
//  GroupWalletService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Service for managing group wallets, split bills, and shared expenses
//

import Foundation
import Combine

class GroupWalletService: ObservableObject {
    static let shared = GroupWalletService()
    
    @Published var groups: [GroupWallet] = []
    @Published var invitations: [GroupInvitation] = []
    @Published var paymentRequests: [PaymentRequest] = []
    @Published var activities: [GroupActivity] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let apiService = BuffrAPIService.shared
    private let notificationService = NotificationService.shared
    
    private init() {
        loadGroups()
        loadInvitations()
        loadPaymentRequests()
        loadActivities()
    }
    
    // MARK: - Group Management
    
    func createGroup(name: String, description: String?, settings: GroupSettings = GroupSettings()) async -> Result<GroupWallet, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            let currentUser = try await getCurrentUser()
            let group = GroupWallet(
                name: name,
                description: description,
                creatorId: currentUser.id,
                members: [GroupMember(
                    userId: currentUser.id,
                    username: currentUser.username,
                    displayName: currentUser.displayName,
                    email: currentUser.email,
                    phoneNumber: currentUser.phoneNumber,
                    profileImageURL: currentUser.profileImageURL,
                    role: .creator,
                    status: .active
                )],
                settings: settings
            )
            
            // Save to backend
            let savedGroup = try await apiService.createGroupWallet(group)
            
            await MainActor.run {
                self.groups.append(savedGroup)
                self.isLoading = false
                
                // Add activity
                let activity = GroupActivity(
                    groupId: savedGroup.id,
                    type: .groupCreated,
                    userId: currentUser.id,
                    username: currentUser.username,
                    description: "Created group '\(name)'"
                )
                self.activities.insert(activity, at: 0)
            }
            
            return .success(savedGroup)
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.creationFailed(error.localizedDescription))
        }
    }
    
    func joinGroup(groupId: UUID, invitationId: UUID) async -> Result<GroupWallet, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            let currentUser = try await getCurrentUser()
            let updatedGroup = try await apiService.joinGroupWallet(groupId: groupId, invitationId: invitationId)
            
            await MainActor.run {
                if let index = self.groups.firstIndex(where: { $0.id == groupId }) {
                    self.groups[index] = updatedGroup
                } else {
                    self.groups.append(updatedGroup)
                }
                
                // Update invitation status
                if let invitationIndex = self.invitations.firstIndex(where: { $0.id == invitationId }) {
                    self.invitations[invitationIndex] = GroupInvitation(
                        id: invitationId,
                        groupId: groupId,
                        groupName: updatedGroup.name,
                        invitedBy: self.invitations[invitationIndex].invitedBy,
                        invitedByUsername: self.invitations[invitationIndex].invitedByUsername,
                        invitedUser: currentUser.id,
                        invitedUserType: .userId,
                        status: .accepted,
                        message: self.invitations[invitationIndex].message,
                        expiresAt: self.invitations[invitationIndex].expiresAt,
                        createdAt: self.invitations[invitationIndex].createdAt,
                        respondedAt: Date()
                    )
                }
                
                // Add activity
                let activity = GroupActivity(
                    groupId: groupId,
                    type: .memberJoined,
                    userId: currentUser.id,
                    username: currentUser.username,
                    description: "\(currentUser.displayName) joined the group"
                )
                self.activities.insert(activity, at: 0)
                
                self.isLoading = false
            }
            
            return .success(updatedGroup)
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.joinFailed(error.localizedDescription))
        }
    }
    
    func leaveGroup(groupId: UUID) async -> Result<Void, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            let currentUser = try await getCurrentUser()
            try await apiService.leaveGroupWallet(groupId: groupId)
            
            await MainActor.run {
                if let index = self.groups.firstIndex(where: { $0.id == groupId }) {
                    self.groups.remove(at: index)
                }
                
                // Add activity
                let activity = GroupActivity(
                    groupId: groupId,
                    type: .memberLeft,
                    userId: currentUser.id,
                    username: currentUser.username,
                    description: "\(currentUser.displayName) left the group"
                )
                self.activities.insert(activity, at: 0)
                
                self.isLoading = false
            }
            
            return .success(())
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.leaveFailed(error.localizedDescription))
        }
    }
    
    func removeMember(groupId: UUID, memberId: String) async -> Result<Void, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            let currentUser = try await getCurrentUser()
            let updatedGroup = try await apiService.removeGroupMember(groupId: groupId, memberId: memberId)
            
            await MainActor.run {
                if let index = self.groups.firstIndex(where: { $0.id == groupId }) {
                    self.groups[index] = updatedGroup
                }
                
                // Add activity
                let removedMember = updatedGroup.members.first { $0.userId == memberId }
                let activity = GroupActivity(
                    groupId: groupId,
                    type: .memberRemoved,
                    userId: currentUser.id,
                    username: currentUser.username,
                    description: "\(removedMember?.displayName ?? "Member") was removed from the group"
                )
                self.activities.insert(activity, at: 0)
                
                self.isLoading = false
            }
            
            return .success(())
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.removeMemberFailed(error.localizedDescription))
        }
    }
    
    // MARK: - Member Invitations
    
    func inviteMember(groupId: UUID, userIdentifier: String, invitationType: InvitationType, message: String? = nil) async -> Result<GroupInvitation, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            let currentUser = try await getCurrentUser()
            let group = groups.first { $0.id == groupId }
            
            guard let group = group else {
                throw GroupWalletError.groupNotFound
            }
            
            let invitation = GroupInvitation(
                groupId: groupId,
                groupName: group.name,
                invitedBy: currentUser.id,
                invitedByUsername: currentUser.username,
                invitedUser: userIdentifier,
                invitedUserType: invitationType,
                message: message
            )
            
            let savedInvitation = try await apiService.sendGroupInvitation(invitation)
            
            await MainActor.run {
                self.invitations.append(savedInvitation)
                self.isLoading = false
            }
            
            // Send notification
            await notificationService.sendGroupInvitationNotification(invitation: savedInvitation)
            
            return .success(savedInvitation)
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.invitationFailed(error.localizedDescription))
        }
    }
    
    func respondToInvitation(invitationId: UUID, accept: Bool) async -> Result<Void, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            let currentUser = try await getCurrentUser()
            let invitation = invitations.first { $0.id == invitationId }
            
            guard let invitation = invitation else {
                throw GroupWalletError.invitationNotFound
            }
            
            if accept {
                let result = await joinGroup(groupId: invitation.groupId, invitationId: invitationId)
                switch result {
                case .success:
                    await MainActor.run {
                        self.isLoading = false
                    }
                    return .success(())
                case .failure(let error):
                    await MainActor.run {
                        self.isLoading = false
                    }
                    return .failure(error)
                }
            } else {
                try await apiService.declineGroupInvitation(invitationId: invitationId)
                
                await MainActor.run {
                    if let index = self.invitations.firstIndex(where: { $0.id == invitationId }) {
                        self.invitations[index] = GroupInvitation(
                            id: invitationId,
                            groupId: invitation.groupId,
                            groupName: invitation.groupName,
                            invitedBy: invitation.invitedBy,
                            invitedByUsername: invitation.invitedByUsername,
                            invitedUser: invitation.invitedUser,
                            invitedUserType: invitation.invitedUserType,
                            status: .declined,
                            message: invitation.message,
                            expiresAt: invitation.expiresAt,
                            createdAt: invitation.createdAt,
                            respondedAt: Date()
                        )
                    }
                    self.isLoading = false
                }
                
                return .success(())
            }
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.invitationResponseFailed(error.localizedDescription))
        }
    }
    
    // MARK: - Expense Management
    
    func addExpense(groupId: UUID, expense: GroupExpense) async -> Result<GroupExpense, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            let savedExpense = try await apiService.addGroupExpense(groupId: groupId, expense: expense)
            
            await MainActor.run {
                if let index = self.groups.firstIndex(where: { $0.id == groupId }) {
                    self.groups[index].expenses.append(savedExpense)
                    self.groups[index].updatedAt = Date()
                    
                    // Update balances
                    self.updateGroupBalances(groupId: groupId)
                }
                
                // Add activity
                let currentUser = try? await self.getCurrentUser()
                let activity = GroupActivity(
                    groupId: groupId,
                    type: .expenseAdded,
                    userId: expense.paidBy,
                    username: currentUser?.username ?? "Unknown",
                    description: "Added expense: \(expense.title) - N$\(expense.amount, specifier: "%.2f")"
                )
                self.activities.insert(activity, at: 0)
                
                self.isLoading = false
            }
            
            return .success(savedExpense)
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.expenseCreationFailed(error.localizedDescription))
        }
    }
    
    func updateExpense(groupId: UUID, expenseId: UUID, updatedExpense: GroupExpense) async -> Result<GroupExpense, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            let savedExpense = try await apiService.updateGroupExpense(groupId: groupId, expenseId: expenseId, expense: updatedExpense)
            
            await MainActor.run {
                if let groupIndex = self.groups.firstIndex(where: { $0.id == groupId }),
                   let expenseIndex = self.groups[groupIndex].expenses.firstIndex(where: { $0.id == expenseId }) {
                    self.groups[groupIndex].expenses[expenseIndex] = savedExpense
                    self.groups[groupIndex].updatedAt = Date()
                    
                    // Update balances
                    self.updateGroupBalances(groupId: groupId)
                }
                
                // Add activity
                let currentUser = try? await self.getCurrentUser()
                let activity = GroupActivity(
                    groupId: groupId,
                    type: .expenseUpdated,
                    userId: savedExpense.paidBy,
                    username: currentUser?.username ?? "Unknown",
                    description: "Updated expense: \(savedExpense.title)"
                )
                self.activities.insert(activity, at: 0)
                
                self.isLoading = false
            }
            
            return .success(savedExpense)
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.expenseUpdateFailed(error.localizedDescription))
        }
    }
    
    func deleteExpense(groupId: UUID, expenseId: UUID) async -> Result<Void, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            try await apiService.deleteGroupExpense(groupId: groupId, expenseId: expenseId)
            
            await MainActor.run {
                if let groupIndex = self.groups.firstIndex(where: { $0.id == groupId }),
                   let expenseIndex = self.groups[groupIndex].expenses.firstIndex(where: { $0.id == expenseId }) {
                    let expense = self.groups[groupIndex].expenses[expenseIndex]
                    self.groups[groupIndex].expenses.remove(at: expenseIndex)
                    self.groups[groupIndex].updatedAt = Date()
                    
                    // Update balances
                    self.updateGroupBalances(groupId: groupId)
                    
                    // Add activity
                    let currentUser = try? await self.getCurrentUser()
                    let activity = GroupActivity(
                        groupId: groupId,
                        type: .expenseDeleted,
                        userId: expense.paidBy,
                        username: currentUser?.username ?? "Unknown",
                        description: "Deleted expense: \(expense.title)"
                    )
                    self.activities.insert(activity, at: 0)
                }
                
                self.isLoading = false
            }
            
            return .success(())
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.expenseDeletionFailed(error.localizedDescription))
        }
    }
    
    // MARK: - Payment Requests
    
    func requestPayment(groupId: UUID, toUserId: String, amount: Double, description: String?) async -> Result<PaymentRequest, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            let currentUser = try await getCurrentUser()
            let paymentRequest = PaymentRequest(
                groupId: groupId,
                fromUserId: currentUser.id,
                toUserId: toUserId,
                amount: amount,
                description: description
            )
            
            let savedRequest = try await apiService.createPaymentRequest(paymentRequest)
            
            await MainActor.run {
                self.paymentRequests.append(savedRequest)
                self.isLoading = false
                
                // Add activity
                let activity = GroupActivity(
                    groupId: groupId,
                    type: .paymentRequested,
                    userId: currentUser.id,
                    username: currentUser.username,
                    description: "Requested payment of N$\(amount, specifier: "%.2f")"
                )
                self.activities.insert(activity, at: 0)
            }
            
            // Send notification
            await notificationService.sendPaymentRequestNotification(paymentRequest: savedRequest)
            
            return .success(savedRequest)
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.paymentRequestFailed(error.localizedDescription))
        }
    }
    
    func respondToPaymentRequest(requestId: UUID, accept: Bool) async -> Result<Void, GroupWalletError> {
        isLoading = true
        errorMessage = nil
        
        do {
            let currentUser = try await getCurrentUser()
            let request = paymentRequests.first { $0.id == requestId }
            
            guard let request = request else {
                throw GroupWalletError.paymentRequestNotFound
            }
            
            if accept {
                // Process payment
                try await apiService.processPaymentRequest(requestId: requestId, accept: true)
                
                await MainActor.run {
                    if let index = self.paymentRequests.firstIndex(where: { $0.id == requestId }) {
                        self.paymentRequests[index] = PaymentRequest(
                            id: requestId,
                            groupId: request.groupId,
                            fromUserId: request.fromUserId,
                            toUserId: request.toUserId,
                            amount: request.amount,
                            currency: request.currency,
                            description: request.description,
                            status: .accepted,
                            createdAt: request.createdAt,
                            respondedAt: Date(),
                            expiresAt: request.expiresAt
                        )
                    }
                    
                    // Update group balances
                    self.updateGroupBalances(groupId: request.groupId)
                    
                    // Add activity
                    let activity = GroupActivity(
                        groupId: request.groupId,
                        type: .paymentMade,
                        userId: currentUser.id,
                        username: currentUser.username,
                        description: "Paid N$\(request.amount, specifier: "%.2f")"
                    )
                    self.activities.insert(activity, at: 0)
                    
                    self.isLoading = false
                }
            } else {
                try await apiService.processPaymentRequest(requestId: requestId, accept: false)
                
                await MainActor.run {
                    if let index = self.paymentRequests.firstIndex(where: { $0.id == requestId }) {
                        self.paymentRequests[index] = PaymentRequest(
                            id: requestId,
                            groupId: request.groupId,
                            fromUserId: request.fromUserId,
                            toUserId: request.toUserId,
                            amount: request.amount,
                            currency: request.currency,
                            description: request.description,
                            status: .declined,
                            createdAt: request.createdAt,
                            respondedAt: Date(),
                            expiresAt: request.expiresAt
                        )
                    }
                    self.isLoading = false
                }
            }
            
            return .success(())
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return .failure(.paymentResponseFailed(error.localizedDescription))
        }
    }
    
    // MARK: - Balance Calculations
    
    private func updateGroupBalances(groupId: UUID) {
        guard let groupIndex = groups.firstIndex(where: { $0.id == groupId }) else { return }
        
        let group = groups[groupIndex]
        var memberBalances: [String: Double] = [:]
        var totalExpenses: Double = 0
        var totalSettled: Double = 0
        
        // Calculate balances for each member
        for member in group.members {
            memberBalances[member.userId] = 0.0
        }
        
        // Process expenses
        for expense in group.expenses {
            totalExpenses += expense.amount
            
            if expense.isSettled {
                totalSettled += expense.amount
            }
            
            // Add to payer's balance (they paid, so they're owed money)
            memberBalances[expense.paidBy, default: 0.0] += expense.amount
            
            // Subtract from each participant's balance
            for (userId, amount) in expense.splitDetails {
                memberBalances[userId, default: 0.0] -= amount
            }
        }
        
        // Update group balance
        let outstandingBalance = totalExpenses - totalSettled
        
        groups[groupIndex].balance = GroupBalance(
            totalExpenses: totalExpenses,
            totalSettled: totalSettled,
            outstandingBalance: outstandingBalance,
            memberBalances: memberBalances
        )
        
        // Update member balances
        for (index, member) in groups[groupIndex].members.enumerated() {
            groups[groupIndex].members[index].balance = memberBalances[member.userId] ?? 0.0
        }
    }
    
    // MARK: - Data Loading
    
    private func loadGroups() {
        Task {
            do {
                let loadedGroups = try await apiService.getGroupWallets()
                await MainActor.run {
                    self.groups = loadedGroups
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func loadInvitations() {
        Task {
            do {
                let loadedInvitations = try await apiService.getGroupInvitations()
                await MainActor.run {
                    self.invitations = loadedInvitations
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func loadPaymentRequests() {
        Task {
            do {
                let loadedRequests = try await apiService.getPaymentRequests()
                await MainActor.run {
                    self.paymentRequests = loadedRequests
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    private func loadActivities() {
        Task {
            do {
                let loadedActivities = try await apiService.getGroupActivities()
                await MainActor.run {
                    self.activities = loadedActivities
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func getCurrentUser() async throws -> User {
        // This should integrate with your authentication service
        // For now, returning a mock user
        return User(
            id: "current_user_id",
            username: "current_user",
            displayName: "Current User",
            email: "user@example.com",
            phoneNumber: "+264123456789",
            profileImageURL: nil
        )
    }
    
    // MARK: - Computed Properties
    
    var pendingInvitations: [GroupInvitation] {
        invitations.filter { $0.status == .pending && $0.expiresAt > Date() }
    }
    
    var pendingPaymentRequests: [PaymentRequest] {
        paymentRequests.filter { $0.status == .pending && $0.expiresAt > Date() }
    }
    
    func getGroupActivities(groupId: UUID) -> [GroupActivity] {
        activities.filter { $0.groupId == groupId }
    }
    
    func getGroupExpenses(groupId: UUID) -> [GroupExpense] {
        groups.first { $0.id == groupId }?.expenses ?? []
    }
    
    func getGroupMembers(groupId: UUID) -> [GroupMember] {
        groups.first { $0.id == groupId }?.members ?? []
    }
}

// MARK: - Error Types

enum GroupWalletError: Error, LocalizedError {
    case groupNotFound
    case invitationNotFound
    case paymentRequestNotFound
    case creationFailed(String)
    case joinFailed(String)
    case leaveFailed(String)
    case removeMemberFailed(String)
    case invitationFailed(String)
    case invitationResponseFailed(String)
    case expenseCreationFailed(String)
    case expenseUpdateFailed(String)
    case expenseDeletionFailed(String)
    case paymentRequestFailed(String)
    case paymentResponseFailed(String)
    case insufficientPermissions
    case invalidAmount
    case userNotFound
    
    var errorDescription: String? {
        switch self {
        case .groupNotFound:
            return "Group not found"
        case .invitationNotFound:
            return "Invitation not found"
        case .paymentRequestNotFound:
            return "Payment request not found"
        case .creationFailed(let message):
            return "Failed to create group: \(message)"
        case .joinFailed(let message):
            return "Failed to join group: \(message)"
        case .leaveFailed(let message):
            return "Failed to leave group: \(message)"
        case .removeMemberFailed(let message):
            return "Failed to remove member: \(message)"
        case .invitationFailed(let message):
            return "Failed to send invitation: \(message)"
        case .invitationResponseFailed(let message):
            return "Failed to respond to invitation: \(message)"
        case .expenseCreationFailed(let message):
            return "Failed to create expense: \(message)"
        case .expenseUpdateFailed(let message):
            return "Failed to update expense: \(message)"
        case .expenseDeletionFailed(let message):
            return "Failed to delete expense: \(message)"
        case .paymentRequestFailed(let message):
            return "Failed to create payment request: \(message)"
        case .paymentResponseFailed(let message):
            return "Failed to respond to payment request: \(message)"
        case .insufficientPermissions:
            return "Insufficient permissions for this action"
        case .invalidAmount:
            return "Invalid amount specified"
        case .userNotFound:
            return "User not found"
        }
    }
}

// MARK: - User Model (Temporary)

struct User: Codable {
    let id: String
    let username: String
    let displayName: String
    let email: String?
    let phoneNumber: String?
    let profileImageURL: String?
}
