import Foundation
import CoreData

@objc(Savings)
public class Savings: NSManagedObject {
    
}

extension Savings {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Savings> {
        return NSFetchRequest<Savings>(entityName: "Savings")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var savingsProductId: Int64
    @NSManaged public var accountName: String
    @NSManaged public var balance: NSDecimalNumber
    @NSManaged public var currency: String
    @NSManaged public var interestRate: NSDecimalNumber
    @NSManaged public var status: String
    @NSManaged public var openedDate: Date
    @NSManaged public var maturityDate: Date?
    @NSManaged public var goalAmount: NSDecimalNumber?
    @NSManaged public var goalDate: Date?
    @NSManaged public var fineractSavingsId: Int64
    @NSManaged public var user: User?
    @NSManaged public var transactions: NSSet?
}

// MARK: Generated accessors for transactions
extension Savings {
    @objc(addTransactionsObject:)
    @NSManaged public func addToTransactions(_ value: Transaction)
    
    @objc(removeTransactionsObject:)
    @NSManaged public func removeFromTransactions(_ value: Transaction)
    
    @objc(addTransactions:)
    @NSManaged public func addToTransactions(_ values: NSSet)
    
    @objc(removeTransactions:)
    @NSManaged public func removeFromTransactions(_ values: NSSet)
}

extension Savings: Identifiable {
    
}

// MARK: - Savings Status
enum SavingsStatus: String, CaseIterable, Codable {
    case active = "active"
    case dormant = "dormant"
    case closed = "closed"
    case suspended = "suspended"
    case matured = "matured"
    
    var displayName: String {
        switch self {
        case .active: return "Active"
        case .dormant: return "Dormant"
        case .closed: return "Closed"
        case .suspended: return "Suspended"
        case .matured: return "Matured"
        }
    }
    
    var color: String {
        switch self {
        case .active: return "green"
        case .dormant: return "orange"
        case .closed: return "gray"
        case .suspended: return "red"
        case .matured: return "blue"
        }
    }
}

// MARK: - Savings DTO for API communication
struct SavingsDTO: Codable {
    let id: UUID
    let savingsProductId: Int64
    let accountName: String
    let balance: String
    let currency: String
    let interestRate: String
    let status: String
    let openedDate: Date
    let maturityDate: Date?
    let goalAmount: String?
    let goalDate: Date?
    let fineractSavingsId: Int64
    let interestEarned: String?
    let lastInterestDate: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, balance, currency, status
        case savingsProductId = "savings_product_id"
        case accountName = "account_name"
        case interestRate = "interest_rate"
        case openedDate = "opened_date"
        case maturityDate = "maturity_date"
        case goalAmount = "goal_amount"
        case goalDate = "goal_date"
        case fineractSavingsId = "fineract_savings_id"
        case interestEarned = "interest_earned"
        case lastInterestDate = "last_interest_date"
    }
}

// MARK: - Savings Account Creation Request
struct SavingsAccountCreationRequest: Codable {
    let savingsProductId: Int64
    let accountName: String
    let initialDeposit: String?
    let goalAmount: String?
    let goalDate: Date?
    
    enum CodingKeys: String, CodingKey {
        case savingsProductId = "savings_product_id"
        case accountName = "account_name"
        case initialDeposit = "initial_deposit"
        case goalAmount = "goal_amount"
        case goalDate = "goal_date"
    }
}

// MARK: - Savings Product
struct SavingsProduct: Codable, Identifiable {
    let id: Int64
    let name: String
    let shortName: String
    let description: String
    let currency: String
    let interestRate: String
    let minimumBalance: String
    let minimumDeposit: String
    let maximumDeposit: String
    let withdrawalFee: String
    let isActive: Bool
    let features: [String]
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, currency, features
        case shortName = "short_name"
        case interestRate = "interest_rate"
        case minimumBalance = "minimum_balance"
        case minimumDeposit = "minimum_deposit"
        case maximumDeposit = "maximum_deposit"
        case withdrawalFee = "withdrawal_fee"
        case isActive = "is_active"
    }
}

// MARK: - Savings Transaction Request
struct SavingsTransactionRequest: Codable {
    let savingsId: UUID
    let amount: String
    let type: String
    let description: String?
    
    enum CodingKeys: String, CodingKey {
        case savingsId = "savings_id"
        case amount, type, description
    }
}

// MARK: - Group Savings
@objc(GroupSavings)
public class GroupSavings: NSManagedObject {
    
}

extension GroupSavings {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<GroupSavings> {
        return NSFetchRequest<GroupSavings>(entityName: "GroupSavings")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var groupName: String
    @NSManaged public var groupCode: String
    @NSManaged public var totalBalance: NSDecimalNumber
    @NSManaged public var currency: String
    @NSManaged public var memberCount: Int32
    @NSManaged public var status: String
    @NSManaged public var createdDate: Date
    @NSManaged public var maturityDate: Date?
    @NSManaged public var contributionAmount: NSDecimalNumber
    @NSManaged public var contributionFrequency: String
    @NSManaged public var fineractGroupId: Int64
    @NSManaged public var members: NSSet?
    @NSManaged public var transactions: NSSet?
}

// MARK: Generated accessors for members
extension GroupSavings {
    @objc(addMembersObject:)
    @NSManaged public func addToMembers(_ value: User)
    
    @objc(removeMembersObject:)
    @NSManaged public func removeFromMembers(_ value: User)
    
    @objc(addMembers:)
    @NSManaged public func addToMembers(_ values: NSSet)
    
    @objc(removeMembers:)
    @NSManaged public func removeFromMembers(_ values: NSSet)
}

// MARK: Generated accessors for transactions
extension GroupSavings {
    @objc(addTransactionsObject:)
    @NSManaged public func addToTransactions(_ value: Transaction)
    
    @objc(removeTransactionsObject:)
    @NSManaged public func removeFromTransactions(_ value: Transaction)
    
    @objc(addTransactions:)
    @NSManaged public func addToTransactions(_ values: NSSet)
    
    @objc(removeTransactions:)
    @NSManaged public func removeFromTransactions(_ values: NSSet)
}

extension GroupSavings: Identifiable {
    
}

// MARK: - Group Savings DTO
struct GroupSavingsDTO: Codable {
    let id: UUID
    let groupName: String
    let groupCode: String
    let totalBalance: String
    let currency: String
    let memberCount: Int
    let status: String
    let createdDate: Date
    let maturityDate: Date?
    let contributionAmount: String
    let contributionFrequency: String
    let fineractGroupId: Int64
    let members: [GroupMemberDTO]
    
    enum CodingKeys: String, CodingKey {
        case id, currency, status, members
        case groupName = "group_name"
        case groupCode = "group_code"
        case totalBalance = "total_balance"
        case memberCount = "member_count"
        case createdDate = "created_date"
        case maturityDate = "maturity_date"
        case contributionAmount = "contribution_amount"
        case contributionFrequency = "contribution_frequency"
        case fineractGroupId = "fineract_group_id"
    }
}

// MARK: - Group Member
struct GroupMemberDTO: Codable {
    let userId: UUID
    let firstName: String
    let lastName: String
    let email: String
    let phoneNumber: String?
    let joinedDate: Date
    let totalContributions: String
    let isActive: Bool
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case firstName = "first_name"
        case lastName = "last_name"
        case email, phoneNumber
        case joinedDate = "joined_date"
        case totalContributions = "total_contributions"
        case isActive = "is_active"
    }
}

// MARK: - Group Savings Creation Request
struct GroupSavingsCreationRequest: Codable {
    let groupName: String
    let contributionAmount: String
    let contributionFrequency: String
    let maturityDate: Date?
    let memberEmails: [String]
    
    enum CodingKeys: String, CodingKey {
        case groupName = "group_name"
        case contributionAmount = "contribution_amount"
        case contributionFrequency = "contribution_frequency"
        case maturityDate = "maturity_date"
        case memberEmails = "member_emails"
    }
}

// MARK: - Group Contribution Request
struct GroupContributionRequest: Codable {
    let groupId: UUID
    let amount: String
    let description: String?
    
    enum CodingKeys: String, CodingKey {
        case groupId = "group_id"
        case amount, description
    }
}

// MARK: - Savings Goal
struct SavingsGoal: Codable, Identifiable {
    let id: UUID
    let name: String
    let targetAmount: String
    let currentAmount: String
    let targetDate: Date
    let currency: String
    let isCompleted: Bool
    let progressPercentage: Double
    
    enum CodingKeys: String, CodingKey {
        case id, name, currency
        case targetAmount = "target_amount"
        case currentAmount = "current_amount"
        case targetDate = "target_date"
        case isCompleted = "is_completed"
        case progressPercentage = "progress_percentage"
    }
}

