import Foundation
import CoreData

@objc(Transaction)
public class Transaction: NSManagedObject {
    
}

extension Transaction {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Transaction> {
        return NSFetchRequest<Transaction>(entityName: "Transaction")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var amount: NSDecimalNumber
    @NSManaged public var currency: String
    @NSManaged public var type: String
    @NSManaged public var status: String
    @NSManaged public var transactionDescription: String?
    @NSManaged public var reference: String?
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
    @NSManaged public var fineractTransactionId: Int64
    @NSManaged public var senderWalletId: UUID?
    @NSManaged public var receiverWalletId: UUID?
    // @NSManaged public var user: User?
    // @NSManaged public var wallet: Wallet?
}

extension Transaction: Identifiable {
    
}

// MARK: - Transaction Types
enum TransactionType: String, CaseIterable, Codable {
    case send = "send"
    case receive = "receive"
    case payment = "payment"
    case withdrawal = "withdrawal"
    case deposit = "deposit"
    case loanDisbursement = "loan_disbursement"
    case loanRepayment = "loan_repayment"
    case savingsDeposit = "savings_deposit"
    case savingsWithdrawal = "savings_withdrawal"
    case groupContribution = "group_contribution"
    case groupDisbursement = "group_disbursement"
    case fee = "fee"
    case refund = "refund"
    
    var displayName: String {
        switch self {
        case .send: return "Send Money"
        case .receive: return "Receive Money"
        case .payment: return "Payment"
        case .withdrawal: return "Withdrawal"
        case .deposit: return "Deposit"
        case .loanDisbursement: return "Loan Disbursement"
        case .loanRepayment: return "Loan Repayment"
        case .savingsDeposit: return "Savings Deposit"
        case .savingsWithdrawal: return "Savings Withdrawal"
        case .groupContribution: return "Group Contribution"
        case .groupDisbursement: return "Group Disbursement"
        case .fee: return "Fee"
        case .refund: return "Refund"
        }
    }
    
    var icon: String {
        switch self {
        case .send: return "arrow.up.right"
        case .receive: return "arrow.down.left"
        case .payment: return "creditcard"
        case .withdrawal: return "arrow.up.circle"
        case .deposit: return "arrow.down.circle"
        case .loanDisbursement: return "banknote"
        case .loanRepayment: return "banknote.fill"
        case .savingsDeposit: return "plus.circle"
        case .savingsWithdrawal: return "minus.circle"
        case .groupContribution: return "person.3"
        case .groupDisbursement: return "person.3.fill"
        case .fee: return "exclamationmark.triangle"
        case .refund: return "arrow.uturn.backward"
        }
    }
}

// MARK: - Transaction Status
enum TransactionStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
    case refunded = "refunded"
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .processing: return "Processing"
        case .completed: return "Completed"
        case .failed: return "Failed"
        case .cancelled: return "Cancelled"
        case .refunded: return "Refunded"
        }
    }
    
    var color: String {
        switch self {
        case .pending: return "orange"
        case .processing: return "blue"
        case .completed: return "green"
        case .failed: return "red"
        case .cancelled: return "gray"
        case .refunded: return "purple"
        }
    }
}



