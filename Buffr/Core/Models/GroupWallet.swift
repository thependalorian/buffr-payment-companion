//
//  GroupWallet.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Group wallet models for split bills and shared expenses
//

import Foundation

// MARK: - Group Wallet Models

struct GroupWallet: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var description: String?
    var creatorId: String
    var members: [GroupMember]
    var expenses: [GroupExpense]
    var balance: GroupBalance
    var settings: GroupSettings
    var createdAt: Date
    var updatedAt: Date
    var isActive: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        description: String? = nil,
        creatorId: String,
        members: [GroupMember] = [],
        expenses: [GroupExpense] = [],
        balance: GroupBalance = GroupBalance(),
        settings: GroupSettings = GroupSettings(),
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.creatorId = creatorId
        self.members = members
        self.expenses = expenses
        self.balance = balance
        self.settings = settings
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isActive = isActive
    }
}

struct GroupMember: Identifiable, Codable, Hashable {
    let id: String
    let userId: String
    let username: String
    let displayName: String
    let email: String?
    let phoneNumber: String?
    let profileImageURL: String?
    let role: GroupMemberRole
    let status: GroupMemberStatus
    let joinedAt: Date
    let invitedBy: String?
    let balance: Double // Positive = owes money, Negative = is owed money
    
    init(
        id: String = UUID().uuidString,
        userId: String,
        username: String,
        displayName: String,
        email: String? = nil,
        phoneNumber: String? = nil,
        profileImageURL: String? = nil,
        role: GroupMemberRole = .member,
        status: GroupMemberStatus = .active,
        joinedAt: Date = Date(),
        invitedBy: String? = nil,
        balance: Double = 0.0
    ) {
        self.id = id
        self.userId = userId
        self.username = username
        self.displayName = displayName
        self.email = email
        self.phoneNumber = phoneNumber
        self.profileImageURL = profileImageURL
        self.role = role
        self.status = status
        self.joinedAt = joinedAt
        self.invitedBy = invitedBy
        self.balance = balance
    }
}

enum GroupMemberRole: String, CaseIterable, Codable {
    case creator = "creator"
    case admin = "admin"
    case member = "member"
    
    var displayName: String {
        switch self {
        case .creator:
            return "Creator"
        case .admin:
            return "Admin"
        case .member:
            return "Member"
        }
    }
    
    var canInviteMembers: Bool {
        switch self {
        case .creator, .admin:
            return true
        case .member:
            return false
        }
    }
    
    var canRemoveMembers: Bool {
        switch self {
        case .creator:
            return true
        case .admin, .member:
            return false
        }
    }
    
    var canEditGroupSettings: Bool {
        switch self {
        case .creator, .admin:
            return true
        case .member:
            return false
        }
    }
}

enum GroupMemberStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case active = "active"
    case inactive = "inactive"
    case removed = "removed"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .active:
            return "Active"
        case .inactive:
            return "Inactive"
        case .removed:
            return "Removed"
        }
    }
}

struct GroupExpense: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var description: String?
    var amount: Double
    var currency: String
    var paidBy: String // User ID
    var splitType: ExpenseSplitType
    var splitDetails: [String: Double] // User ID: Amount
    var category: ExpenseCategory
    var date: Date
    var receiptImageURL: String?
    var tags: [String]
    var isSettled: Bool
    var createdAt: Date
    var updatedAt: Date
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String? = nil,
        amount: Double,
        currency: String = "NAD",
        paidBy: String,
        splitType: ExpenseSplitType,
        splitDetails: [String: Double] = [:],
        category: ExpenseCategory = .other,
        date: Date = Date(),
        receiptImageURL: String? = nil,
        tags: [String] = [],
        isSettled: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.amount = amount
        self.currency = currency
        self.paidBy = paidBy
        self.splitType = splitType
        self.splitDetails = splitDetails
        self.category = category
        self.date = date
        self.receiptImageURL = receiptImageURL
        self.tags = tags
        self.isSettled = isSettled
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

enum ExpenseSplitType: String, CaseIterable, Codable {
    case equally = "equally"
    case byAmount = "by_amount"
    case byPercentage = "by_percentage"
    case byShares = "by_shares"
    
    var displayName: String {
        switch self {
        case .equally:
            return "Split Equally"
        case .byAmount:
            return "Split by Amount"
        case .byPercentage:
            return "Split by Percentage"
        case .byShares:
            return "Split by Shares"
        }
    }
}

enum ExpenseCategory: String, CaseIterable, Codable {
    case food = "food"
    case transportation = "transportation"
    case accommodation = "accommodation"
    case entertainment = "entertainment"
    case utilities = "utilities"
    case shopping = "shopping"
    case healthcare = "healthcare"
    case education = "education"
    case travel = "travel"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .food:
            return "Food & Dining"
        case .transportation:
            return "Transportation"
        case .accommodation:
            return "Accommodation"
        case .entertainment:
            return "Entertainment"
        case .utilities:
            return "Utilities"
        case .shopping:
            return "Shopping"
        case .healthcare:
            return "Healthcare"
        case .education:
            return "Education"
        case .travel:
            return "Travel"
        case .other:
            return "Other"
        }
    }
    
    var icon: String {
        switch self {
        case .food:
            return "fork.knife"
        case .transportation:
            return "car.fill"
        case .accommodation:
            return "house.fill"
        case .entertainment:
            return "tv.fill"
        case .utilities:
            return "bolt.fill"
        case .shopping:
            return "bag.fill"
        case .healthcare:
            return "cross.fill"
        case .education:
            return "book.fill"
        case .travel:
            return "airplane"
        case .other:
            return "questionmark.circle.fill"
        }
    }
}

struct GroupBalance: Codable, Hashable {
    var totalExpenses: Double
    var totalSettled: Double
    var outstandingBalance: Double
    var memberBalances: [String: Double] // User ID: Balance
    
    init(
        totalExpenses: Double = 0.0,
        totalSettled: Double = 0.0,
        outstandingBalance: Double = 0.0,
        memberBalances: [String: Double] = [:]
    ) {
        self.totalExpenses = totalExpenses
        self.totalSettled = totalSettled
        self.outstandingBalance = outstandingBalance
        self.memberBalances = memberBalances
    }
}

struct GroupSettings: Codable, Hashable {
    var allowMemberInvites: Bool
    var requireApprovalForExpenses: Bool
    var defaultCurrency: String
    var notificationSettings: GroupNotificationSettings
    var privacySettings: GroupPrivacySettings
    
    init(
        allowMemberInvites: Bool = true,
        requireApprovalForExpenses: Bool = false,
        defaultCurrency: String = "NAD",
        notificationSettings: GroupNotificationSettings = GroupNotificationSettings(),
        privacySettings: GroupPrivacySettings = GroupPrivacySettings()
    ) {
        self.allowMemberInvites = allowMemberInvites
        self.requireApprovalForExpenses = requireApprovalForExpenses
        self.defaultCurrency = defaultCurrency
        self.notificationSettings = notificationSettings
        self.privacySettings = privacySettings
    }
}

struct GroupNotificationSettings: Codable, Hashable {
    var newExpenseNotifications: Bool
    var paymentNotifications: Bool
    var memberJoinNotifications: Bool
    var balanceChangeNotifications: Bool
    
    init(
        newExpenseNotifications: Bool = true,
        paymentNotifications: Bool = true,
        memberJoinNotifications: Bool = true,
        balanceChangeNotifications: Bool = true
    ) {
        self.newExpenseNotifications = newExpenseNotifications
        self.paymentNotifications = paymentNotifications
        self.memberJoinNotifications = memberJoinNotifications
        self.balanceChangeNotifications = balanceChangeNotifications
    }
}

struct GroupPrivacySettings: Codable, Hashable {
    var isPublic: Bool
    var allowSearch: Bool
    var showMemberList: Bool
    
    init(
        isPublic: Bool = false,
        allowSearch: Bool = false,
        showMemberList: Bool = true
    ) {
        self.isPublic = isPublic
        self.allowSearch = allowSearch
        self.showMemberList = showMemberList
    }
}

// MARK: - Group Invitation Models

struct GroupInvitation: Identifiable, Codable, Hashable {
    let id: UUID
    let groupId: UUID
    let groupName: String
    let invitedBy: String // User ID
    let invitedByUsername: String
    let invitedUser: String // User ID or email/phone
    let invitedUserType: InvitationType
    let status: InvitationStatus
    let message: String?
    let expiresAt: Date
    let createdAt: Date
    let respondedAt: Date?
    
    init(
        id: UUID = UUID(),
        groupId: UUID,
        groupName: String,
        invitedBy: String,
        invitedByUsername: String,
        invitedUser: String,
        invitedUserType: InvitationType,
        status: InvitationStatus = .pending,
        message: String? = nil,
        expiresAt: Date = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date(),
        createdAt: Date = Date(),
        respondedAt: Date? = nil
    ) {
        self.id = id
        self.groupId = groupId
        self.groupName = groupName
        self.invitedBy = invitedBy
        self.invitedByUsername = invitedByUsername
        self.invitedUser = invitedUser
        self.invitedUserType = invitedUserType
        self.status = status
        self.message = message
        self.expiresAt = expiresAt
        self.createdAt = createdAt
        self.respondedAt = respondedAt
    }
}

enum InvitationType: String, CaseIterable, Codable {
    case userId = "user_id"
    case email = "email"
    case phoneNumber = "phone_number"
    case username = "username"
}

enum InvitationStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case accepted = "accepted"
    case declined = "declined"
    case expired = "expired"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .accepted:
            return "Accepted"
        case .declined:
            return "Declined"
        case .expired:
            return "Expired"
        case .cancelled:
            return "Cancelled"
        }
    }
}

// MARK: - Payment Request Models

struct PaymentRequest: Identifiable, Codable, Hashable {
    let id: UUID
    let groupId: UUID
    let fromUserId: String
    let toUserId: String
    let amount: Double
    let currency: String
    let description: String?
    let status: PaymentRequestStatus
    let createdAt: Date
    let respondedAt: Date?
    let expiresAt: Date
    
    init(
        id: UUID = UUID(),
        groupId: UUID,
        fromUserId: String,
        toUserId: String,
        amount: Double,
        currency: String = "NAD",
        description: String? = nil,
        status: PaymentRequestStatus = .pending,
        createdAt: Date = Date(),
        respondedAt: Date? = nil,
        expiresAt: Date = Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()
    ) {
        self.id = id
        self.groupId = groupId
        self.fromUserId = fromUserId
        self.toUserId = toUserId
        self.amount = amount
        self.currency = currency
        self.description = description
        self.status = status
        self.createdAt = createdAt
        self.respondedAt = respondedAt
        self.expiresAt = expiresAt
    }
}

enum PaymentRequestStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case accepted = "accepted"
    case declined = "declined"
    case expired = "expired"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .accepted:
            return "Accepted"
        case .declined:
            return "Declined"
        case .expired:
            return "Expired"
        case .cancelled:
            return "Cancelled"
        }
    }
}

// MARK: - Group Activity Models

struct GroupActivity: Identifiable, Codable, Hashable {
    let id: UUID
    let groupId: UUID
    let type: ActivityType
    let userId: String
    let username: String
    let description: String
    let metadata: [String: String]?
    let createdAt: Date
    
    init(
        id: UUID = UUID(),
        groupId: UUID,
        type: ActivityType,
        userId: String,
        username: String,
        description: String,
        metadata: [String: String]? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.groupId = groupId
        self.type = type
        self.userId = userId
        self.username = username
        self.description = description
        self.metadata = metadata
        self.createdAt = createdAt
    }
}

enum ActivityType: String, CaseIterable, Codable {
    case groupCreated = "group_created"
    case memberJoined = "member_joined"
    case memberLeft = "member_left"
    case memberRemoved = "member_removed"
    case expenseAdded = "expense_added"
    case expenseUpdated = "expense_updated"
    case expenseDeleted = "expense_deleted"
    case paymentMade = "payment_made"
    case paymentRequested = "payment_requested"
    case balanceSettled = "balance_settled"
    
    var displayName: String {
        switch self {
        case .groupCreated:
            return "Group Created"
        case .memberJoined:
            return "Member Joined"
        case .memberLeft:
            return "Member Left"
        case .memberRemoved:
            return "Member Removed"
        case .expenseAdded:
            return "Expense Added"
        case .expenseUpdated:
            return "Expense Updated"
        case .expenseDeleted:
            return "Expense Deleted"
        case .paymentMade:
            return "Payment Made"
        case .paymentRequested:
            return "Payment Requested"
        case .balanceSettled:
            return "Balance Settled"
        }
    }
    
    var icon: String {
        switch self {
        case .groupCreated:
            return "plus.circle.fill"
        case .memberJoined:
            return "person.badge.plus"
        case .memberLeft:
            return "person.badge.minus"
        case .memberRemoved:
            return "person.crop.circle.badge.minus"
        case .expenseAdded:
            return "plus.circle"
        case .expenseUpdated:
            return "pencil.circle"
        case .expenseDeleted:
            return "minus.circle"
        case .paymentMade:
            return "checkmark.circle.fill"
        case .paymentRequested:
            return "dollarsign.circle"
        case .balanceSettled:
            return "checkmark.circle"
        }
    }
}
