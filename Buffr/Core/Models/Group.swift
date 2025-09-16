//
//  Group.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Data model for group lending and collaborative financial features
//

import Foundation

struct Group: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let description: String
    let createdBy: String
    let createdAt: Date
    var members: [GroupMember]
    var totalAmount: Double
    var collectedAmount: Double
    var status: GroupStatus
    var dueDate: Date
    var purpose: String
    var category: GroupCategory
    var isPublic: Bool
    var maxMembers: Int
    var minimumContribution: Double
    
    init(
        id: String = UUID().uuidString,
        name: String,
        description: String,
        createdBy: String,
        createdAt: Date = Date(),
        members: [GroupMember] = [],
        totalAmount: Double,
        collectedAmount: Double = 0.0,
        status: GroupStatus = .active,
        dueDate: Date,
        purpose: String,
        category: GroupCategory,
        isPublic: Bool = false,
        maxMembers: Int = 10,
        minimumContribution: Double = 50.0
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.createdBy = createdBy
        self.createdAt = createdAt
        self.members = members
        self.totalAmount = totalAmount
        self.collectedAmount = collectedAmount
        self.status = status
        self.dueDate = dueDate
        self.purpose = purpose
        self.category = category
        self.isPublic = isPublic
        self.maxMembers = maxMembers
        self.minimumContribution = minimumContribution
    }
}

struct GroupMember: Identifiable, Codable, Hashable {
    let id: String
    let userId: String
    let name: String
    let phoneNumber: String
    let email: String?
    var contributionAmount: Double
    var paidAmount: Double
    var status: MemberStatus
    var joinedAt: Date
    var lastPaymentDate: Date?
    var role: MemberRole
    
    init(
        id: String = UUID().uuidString,
        userId: String,
        name: String,
        phoneNumber: String,
        email: String? = nil,
        contributionAmount: Double,
        paidAmount: Double = 0.0,
        status: MemberStatus = .pending,
        joinedAt: Date = Date(),
        lastPaymentDate: Date? = nil,
        role: MemberRole = .member
    ) {
        self.id = id
        self.userId = userId
        self.name = name
        self.phoneNumber = phoneNumber
        self.email = email
        self.contributionAmount = contributionAmount
        self.paidAmount = paidAmount
        self.status = status
        self.joinedAt = joinedAt
        self.lastPaymentDate = lastPaymentDate
        self.role = role
    }
}

enum GroupStatus: String, CaseIterable, Codable {
    case active = "Active"
    case completed = "Completed"
    case cancelled = "Cancelled"
    case paused = "Paused"
    
    var color: String {
        switch self {
        case .active:
            return "green"
        case .completed:
            return "blue"
        case .cancelled:
            return "red"
        case .paused:
            return "orange"
        }
    }
}

enum MemberStatus: String, CaseIterable, Codable {
    case pending = "Pending"
    case active = "Active"
    case paid = "Paid"
    case defaulted = "Defaulted"
    case left = "Left"
    
    var color: String {
        switch self {
        case .pending:
            return "orange"
        case .active:
            return "green"
        case .paid:
            return "blue"
        case .defaulted:
            return "red"
        case .left:
            return "gray"
        }
    }
}

enum MemberRole: String, CaseIterable, Codable {
    case admin = "Admin"
    case member = "Member"
    case moderator = "Moderator"
}

enum GroupCategory: String, CaseIterable, Codable {
    case savings = "Savings"
    case emergency = "Emergency"
    case investment = "Investment"
    case education = "Education"
    case healthcare = "Healthcare"
    case business = "Business"
    case social = "Social"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .savings:
            return "banknote.fill"
        case .emergency:
            return "exclamationmark.triangle.fill"
        case .investment:
            return "chart.line.uptrend.xyaxis"
        case .education:
            return "book.fill"
        case .healthcare:
            return "cross.fill"
        case .business:
            return "briefcase.fill"
        case .social:
            return "person.3.fill"
        case .other:
            return "folder.fill"
        }
    }
    
    var color: String {
        switch self {
        case .savings:
            return "green"
        case .emergency:
            return "red"
        case .investment:
            return "blue"
        case .education:
            return "purple"
        case .healthcare:
            return "pink"
        case .business:
            return "orange"
        case .social:
            return "yellow"
        case .other:
            return "gray"
        }
    }
}

struct GroupContribution: Identifiable, Codable, Hashable {
    let id: String
    let groupId: String
    let memberId: String
    let amount: Double
    let timestamp: Date
    let paymentMethod: PaymentMethod
    let referenceNumber: String
    let status: PaymentStatus
    
    init(
        id: String = UUID().uuidString,
        groupId: String,
        memberId: String,
        amount: Double,
        timestamp: Date = Date(),
        paymentMethod: PaymentMethod,
        referenceNumber: String,
        status: PaymentStatus = .completed
    ) {
        self.id = id
        self.groupId = groupId
        self.memberId = memberId
        self.amount = amount
        self.timestamp = timestamp
        self.paymentMethod = paymentMethod
        self.referenceNumber = referenceNumber
        self.status = status
    }
}

struct GroupInvitation: Identifiable, Codable, Hashable {
    let id: String
    let groupId: String
    let invitedBy: String
    let invitedTo: String
    let phoneNumber: String
    let message: String?
    let status: InvitationStatus
    let createdAt: Date
    let expiresAt: Date
    
    init(
        id: String = UUID().uuidString,
        groupId: String,
        invitedBy: String,
        invitedTo: String,
        phoneNumber: String,
        message: String? = nil,
        status: InvitationStatus = .pending,
        createdAt: Date = Date(),
        expiresAt: Date = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    ) {
        self.id = id
        self.groupId = groupId
        self.invitedBy = invitedBy
        self.invitedTo = invitedTo
        self.phoneNumber = phoneNumber
        self.message = message
        self.status = status
        self.createdAt = createdAt
        self.expiresAt = expiresAt
    }
}

enum InvitationStatus: String, CaseIterable, Codable {
    case pending = "Pending"
    case accepted = "Accepted"
    case declined = "Declined"
    case expired = "Expired"
    
    var color: String {
        switch self {
        case .pending:
            return "orange"
        case .accepted:
            return "green"
        case .declined:
            return "red"
        case .expired:
            return "gray"
        }
    }
}
