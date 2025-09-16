//
//  GroupService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Handles group lending, collaborative savings, and group management
//

import Foundation
import Combine

class GroupService: ObservableObject {
    static let shared = GroupService()
    
    @Published var groups: [Group] = []
    @Published var myGroups: [Group] = []
    @Published var invitations: [GroupInvitation] = []
    @Published var contributions: [GroupContribution] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        loadGroups()
        loadInvitations()
        loadContributions()
    }
    
    // MARK: - Group Management
    
    func loadGroups() {
        isLoading = true
        
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.groups = self.generateSampleGroups()
            self.myGroups = self.groups.filter { group in
                group.members.contains { $0.userId == "current_user_id" }
            }
            self.isLoading = false
        }
    }
    
    func createGroup(_ group: Group) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        // Validate group
        guard validateGroup(group) else {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Invalid group details"
            }
            return false
        }
        
        // Process group creation
        do {
            let createdGroup = try await processGroupCreation(group)
            
            await MainActor.run {
                self.groups.append(createdGroup)
                self.myGroups.append(createdGroup)
                self.isLoading = false
            }
            
            return true
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    private func validateGroup(_ group: Group) -> Bool {
        guard !group.name.isEmpty else { return false }
        guard group.totalAmount > 0 else { return false }
        guard group.maxMembers > 1 else { return false }
        guard group.minimumContribution > 0 else { return false }
        guard group.dueDate > Date() else { return false }
        return true
    }
    
    private func processGroupCreation(_ group: Group) async throws -> Group {
        // Simulate API call delay
        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        // Simulate group creation
        let success = Bool.random() ? true : false
        
        if !success {
            throw GroupError.creationFailed
        }
        
        return group
    }
    
    func joinGroup(_ groupId: String, contributionAmount: Double) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        guard let groupIndex = groups.firstIndex(where: { $0.id == groupId }) else {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Group not found"
            }
            return false
        }
        
        var group = groups[groupIndex]
        
        // Validate joining
        guard validateJoiningGroup(group, contributionAmount: contributionAmount) else {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Cannot join this group"
            }
            return false
        }
        
        // Add member to group
        let newMember = GroupMember(
            userId: "current_user_id",
            name: "Current User",
            phoneNumber: "+264811234567",
            email: "user@example.com",
            contributionAmount: contributionAmount,
            role: .member
        )
        
        group.members.append(newMember)
        groups[groupIndex] = group
        
        await MainActor.run {
            self.isLoading = false
        }
        
        return true
    }
    
    private func validateJoiningGroup(_ group: Group, contributionAmount: Double) -> Bool {
        guard group.status == .active else { return false }
        guard group.members.count < group.maxMembers else { return false }
        guard contributionAmount >= group.minimumContribution else { return false }
        guard group.dueDate > Date() else { return false }
        return true
    }
    
    func leaveGroup(_ groupId: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        guard let groupIndex = groups.firstIndex(where: { $0.id == groupId }) else {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Group not found"
            }
            return false
        }
        
        var group = groups[groupIndex]
        
        // Remove current user from group
        group.members.removeAll { $0.userId == "current_user_id" }
        
        // If no members left, cancel group
        if group.members.isEmpty {
            group.status = .cancelled
        }
        
        groups[groupIndex] = group
        
        await MainActor.run {
            self.isLoading = false
        }
        
        return true
    }
    
    // MARK: - Group Invitations
    
    func loadInvitations() {
        invitations = generateSampleInvitations()
    }
    
    func sendInvitation(_ invitation: GroupInvitation) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        // Validate invitation
        guard validateInvitation(invitation) else {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Invalid invitation details"
            }
            return false
        }
        
        // Process invitation
        do {
            let sentInvitation = try await processInvitation(invitation)
            
            await MainActor.run {
                self.invitations.append(sentInvitation)
                self.isLoading = false
            }
            
            return true
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    private func validateInvitation(_ invitation: GroupInvitation) -> Bool {
        guard !invitation.phoneNumber.isEmpty else { return false }
        guard invitation.expiresAt > Date() else { return false }
        return true
    }
    
    private func processInvitation(_ invitation: GroupInvitation) async throws -> GroupInvitation {
        // Simulate API call delay
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        return invitation
    }
    
    func acceptInvitation(_ invitationId: String) async -> Bool {
        guard let invitationIndex = invitations.firstIndex(where: { $0.id == invitationId }) else {
            return false
        }
        
        var invitation = invitations[invitationIndex]
        invitation.status = .accepted
        invitations[invitationIndex] = invitation
        
        // Add user to group
        if let groupIndex = groups.firstIndex(where: { $0.id == invitation.groupId }) {
            var group = groups[groupIndex]
            let newMember = GroupMember(
                userId: "invited_user_id",
                name: invitation.invitedTo,
                phoneNumber: invitation.phoneNumber,
                contributionAmount: group.minimumContribution,
                role: .member
            )
            group.members.append(newMember)
            groups[groupIndex] = group
        }
        
        return true
    }
    
    func declineInvitation(_ invitationId: String) async -> Bool {
        guard let invitationIndex = invitations.firstIndex(where: { $0.id == invitationId }) else {
            return false
        }
        
        var invitation = invitations[invitationIndex]
        invitation.status = .declined
        invitations[invitationIndex] = invitation
        
        return true
    }
    
    // MARK: - Group Contributions
    
    func loadContributions() {
        contributions = generateSampleContributions()
    }
    
    func makeContribution(_ groupId: String, amount: Double, paymentMethod: PaymentMethod) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        guard let groupIndex = groups.firstIndex(where: { $0.id == groupId }) else {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Group not found"
            }
            return false
        }
        
        var group = groups[groupIndex]
        
        // Validate contribution
        guard validateContribution(group, amount: amount) else {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Invalid contribution amount"
            }
            return false
        }
        
        // Process contribution
        do {
            let contribution = try await processContribution(
                groupId: groupId,
                amount: amount,
                paymentMethod: paymentMethod
            )
            
            await MainActor.run {
                self.contributions.insert(contribution, at: 0)
                self.updateGroupAfterContribution(&group, contribution: contribution)
                self.groups[groupIndex] = group
                self.isLoading = false
            }
            
            return true
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    private func validateContribution(_ group: Group, amount: Double) -> Bool {
        guard amount > 0 else { return false }
        guard group.status == .active else { return false }
        guard group.collectedAmount + amount <= group.totalAmount else { return false }
        return true
    }
    
    private func processContribution(
        groupId: String,
        amount: Double,
        paymentMethod: PaymentMethod
    ) async throws -> GroupContribution {
        // Simulate API call delay
        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        // Simulate contribution processing
        let success = Bool.random() ? true : false
        
        if !success {
            throw GroupError.contributionFailed
        }
        
        return GroupContribution(
            id: UUID().uuidString,
            groupId: groupId,
            memberId: "current_user_id",
            amount: amount,
            paymentMethod: paymentMethod,
            referenceNumber: generateReferenceNumber()
        )
    }
    
    private func updateGroupAfterContribution(_ group: inout Group, contribution: GroupContribution) {
        group.collectedAmount += contribution.amount
        
        // Update member's paid amount
        if let memberIndex = group.members.firstIndex(where: { $0.id == contribution.memberId }) {
            group.members[memberIndex].paidAmount += contribution.amount
            group.members[memberIndex].lastPaymentDate = contribution.timestamp
        }
        
        // Check if group is complete
        if group.collectedAmount >= group.totalAmount {
            group.status = .completed
        }
    }
    
    // MARK: - Group Analytics
    
    func getGroupProgress(_ group: Group) -> Double {
        return group.collectedAmount / group.totalAmount
    }
    
    func getMemberProgress(_ member: GroupMember) -> Double {
        return member.paidAmount / member.contributionAmount
    }
    
    func getGroupStatistics(_ group: Group) -> GroupStatistics {
        let totalMembers = group.members.count
        let activeMembers = group.members.filter { $0.status == .active }.count
        let paidMembers = group.members.filter { $0.paidAmount > 0 }.count
        let averageContribution = group.members.map { $0.contributionAmount }.reduce(0, +) / Double(totalMembers)
        
        return GroupStatistics(
            totalMembers: totalMembers,
            activeMembers: activeMembers,
            paidMembers: paidMembers,
            averageContribution: averageContribution,
            completionRate: getGroupProgress(group),
            daysRemaining: Calendar.current.dateComponents([.day], from: Date(), to: group.dueDate).day ?? 0
        )
    }
    
    // MARK: - Group Categories
    
    func getGroupsByCategory(_ category: GroupCategory) -> [Group] {
        return groups.filter { $0.category == category }
    }
    
    func getPublicGroups() -> [Group] {
        return groups.filter { $0.isPublic && $0.status == .active }
    }
    
    func searchGroups(query: String) -> [Group] {
        return groups.filter { group in
            group.name.localizedCaseInsensitiveContains(query) ||
            group.description.localizedCaseInsensitiveContains(query) ||
            group.purpose.localizedCaseInsensitiveContains(query)
        }
    }
    
    // MARK: - Utilities
    
    private func generateReferenceNumber() -> String {
        let timestamp = Int(Date().timeIntervalSince1970)
        let random = Int.random(in: 1000...9999)
        return "GC\(timestamp)\(random)"
    }
    
    // MARK: - Sample Data
    
    private func generateSampleGroups() -> [Group] {
        return [
            Group(
                name: "Emergency Fund",
                description: "Building an emergency fund for unexpected expenses",
                createdBy: "user1",
                totalAmount: 10000.0,
                collectedAmount: 7500.0,
                dueDate: Calendar.current.date(byAdding: .month, value: 3, to: Date()) ?? Date(),
                purpose: "Emergency savings",
                category: .emergency,
                isPublic: true,
                maxMembers: 10,
                minimumContribution: 100.0
            ),
            Group(
                name: "Business Investment",
                description: "Pooling resources for a business opportunity",
                createdBy: "user2",
                totalAmount: 50000.0,
                collectedAmount: 25000.0,
                dueDate: Calendar.current.date(byAdding: .month, value: 6, to: Date()) ?? Date(),
                purpose: "Business investment",
                category: .business,
                isPublic: false,
                maxMembers: 5,
                minimumContribution: 1000.0
            ),
            Group(
                name: "Education Fund",
                description: "Saving for children's education",
                createdBy: "user3",
                totalAmount: 20000.0,
                collectedAmount: 12000.0,
                dueDate: Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date(),
                purpose: "Education savings",
                category: .education,
                isPublic: true,
                maxMembers: 8,
                minimumContribution: 200.0
            )
        ]
    }
    
    private func generateSampleInvitations() -> [GroupInvitation] {
        return [
            GroupInvitation(
                groupId: "1",
                invitedBy: "user1",
                invitedTo: "John Doe",
                phoneNumber: "+264811234567",
                message: "Join our emergency fund group!",
                status: .pending
            ),
            GroupInvitation(
                groupId: "2",
                invitedBy: "user2",
                invitedTo: "Jane Smith",
                phoneNumber: "+264812345678",
                message: "Great business opportunity waiting for you!",
                status: .accepted
            )
        ]
    }
    
    private func generateSampleContributions() -> [GroupContribution] {
        return [
            GroupContribution(
                groupId: "1",
                memberId: "user1",
                amount: 500.0,
                paymentMethod: .bankAccount,
                referenceNumber: "GC1234567890"
            ),
            GroupContribution(
                groupId: "1",
                memberId: "user2",
                amount: 1000.0,
                paymentMethod: .wallet,
                referenceNumber: "GC1234567891"
            )
        ]
    }
}

// MARK: - Group Statistics

struct GroupStatistics: Codable {
    let totalMembers: Int
    let activeMembers: Int
    let paidMembers: Int
    let averageContribution: Double
    let completionRate: Double
    let daysRemaining: Int
    
    init(
        totalMembers: Int,
        activeMembers: Int,
        paidMembers: Int,
        averageContribution: Double,
        completionRate: Double,
        daysRemaining: Int
    ) {
        self.totalMembers = totalMembers
        self.activeMembers = activeMembers
        self.paidMembers = paidMembers
        self.averageContribution = averageContribution
        self.completionRate = completionRate
        self.daysRemaining = daysRemaining
    }
}

// MARK: - Group Errors

enum GroupError: LocalizedError {
    case creationFailed
    case contributionFailed
    case invitationFailed
    case groupNotFound
    case memberNotFound
    case insufficientPermissions
    
    var errorDescription: String? {
        switch self {
        case .creationFailed:
            return "Failed to create group. Please try again."
        case .contributionFailed:
            return "Failed to process contribution. Please try again."
        case .invitationFailed:
            return "Failed to send invitation. Please try again."
        case .groupNotFound:
            return "Group not found."
        case .memberNotFound:
            return "Member not found in group."
        case .insufficientPermissions:
            return "You don't have permission to perform this action."
        }
    }
}
