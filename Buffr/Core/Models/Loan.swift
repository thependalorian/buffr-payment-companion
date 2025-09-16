import Foundation
import CoreData

@objc(Loan)
public class Loan: NSManagedObject {
    
}

extension Loan {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Loan> {
        return NSFetchRequest<Loan>(entityName: "Loan")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var loanProductId: Int64
    @NSManaged public var principalAmount: NSDecimalNumber
    @NSManaged public var approvedAmount: NSDecimalNumber?
    @NSManaged public var currency: String
    @NSManaged public var interestRate: NSDecimalNumber
    @NSManaged public var termInMonths: Int32
    @NSManaged public var status: String
    @NSManaged public var applicationDate: Date
    @NSManaged public var approvalDate: Date?
    @NSManaged public var disbursementDate: Date?
    @NSManaged public var maturityDate: Date?
    @NSManaged public var purpose: String?
    @NSManaged public var fineractLoanId: Int64
    @NSManaged public var user: User?
    @NSManaged public var repayments: NSSet?
}

// MARK: Generated accessors for repayments
extension Loan {
    @objc(addRepaymentsObject:)
    @NSManaged public func addToRepayments(_ value: LoanRepayment)
    
    @objc(removeRepaymentsObject:)
    @NSManaged public func removeFromRepayments(_ value: LoanRepayment)
    
    @objc(addRepayments:)
    @NSManaged public func addToRepayments(_ values: NSSet)
    
    @objc(removeRepayments:)
    @NSManaged public func removeFromRepayments(_ values: NSSet)
}

extension Loan: Identifiable {
    
}

// MARK: - Loan Status
enum LoanStatus: String, CaseIterable, Codable {
    case draft = "draft"
    case submitted = "submitted"
    case underReview = "under_review"
    case approved = "approved"
    case disbursed = "disbursed"
    case active = "active"
    case closed = "closed"
    case rejected = "rejected"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .draft: return "Draft"
        case .submitted: return "Submitted"
        case .underReview: return "Under Review"
        case .approved: return "Approved"
        case .disbursed: return "Disbursed"
        case .active: return "Active"
        case .closed: return "Closed"
        case .rejected: return "Rejected"
        case .cancelled: return "Cancelled"
        }
    }
    
    var color: String {
        switch self {
        case .draft: return "gray"
        case .submitted: return "blue"
        case .underReview: return "orange"
        case .approved: return "green"
        case .disbursed: return "green"
        case .active: return "blue"
        case .closed: return "gray"
        case .rejected: return "red"
        case .cancelled: return "gray"
        }
    }
}

// MARK: - Loan DTO for API communication
struct LoanDTO: Codable {
    let id: UUID
    let loanProductId: Int64
    let principalAmount: String
    let approvedAmount: String?
    let currency: String
    let interestRate: String
    let termInMonths: Int
    let status: String
    let applicationDate: Date
    let approvalDate: Date?
    let disbursementDate: Date?
    let maturityDate: Date?
    let purpose: String?
    let fineractLoanId: Int64
    let outstandingBalance: String?
    let nextPaymentDate: Date?
    let nextPaymentAmount: String?
    
    enum CodingKeys: String, CodingKey {
        case id, currency, status, purpose
        case loanProductId = "loan_product_id"
        case principalAmount = "principal_amount"
        case approvedAmount = "approved_amount"
        case interestRate = "interest_rate"
        case termInMonths = "term_in_months"
        case applicationDate = "application_date"
        case approvalDate = "approval_date"
        case disbursementDate = "disbursement_date"
        case maturityDate = "maturity_date"
        case fineractLoanId = "fineract_loan_id"
        case outstandingBalance = "outstanding_balance"
        case nextPaymentDate = "next_payment_date"
        case nextPaymentAmount = "next_payment_amount"
    }
}

// MARK: - Loan Application Request
struct LoanApplicationRequest: Codable {
    let loanProductId: Int64
    let principalAmount: String
    let purpose: String
    let termInMonths: Int
    let additionalDocuments: [String]?
    
    enum CodingKeys: String, CodingKey {
        case loanProductId = "loan_product_id"
        case principalAmount = "principal_amount"
        case purpose
        case termInMonths = "term_in_months"
        case additionalDocuments = "additional_documents"
    }
}

// MARK: - Loan Product
struct LoanProduct: Codable, Identifiable {
    let id: Int64
    let name: String
    let shortName: String
    let description: String
    let currency: String
    let principalMin: String
    let principalMax: String
    let interestRateMin: String
    let interestRateMax: String
    let termMin: Int
    let termMax: Int
    let isActive: Bool
    let requirements: [String]
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, currency, requirements
        case shortName = "short_name"
        case principalMin = "principal_min"
        case principalMax = "principal_max"
        case interestRateMin = "interest_rate_min"
        case interestRateMax = "interest_rate_max"
        case termMin = "term_min"
        case termMax = "term_max"
        case isActive = "is_active"
    }
}

// MARK: - Loan Repayment
@objc(LoanRepayment)
public class LoanRepayment: NSManagedObject {
    
}

extension LoanRepayment {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<LoanRepayment> {
        return NSFetchRequest<LoanRepayment>(entityName: "LoanRepayment")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var amount: NSDecimalNumber
    @NSManaged public var principalAmount: NSDecimalNumber
    @NSManaged public var interestAmount: NSDecimalNumber
    @NSManaged public var dueDate: Date
    @NSManaged public var paidDate: Date?
    @NSManaged public var status: String
    @NSManaged public var loan: Loan?
}

extension LoanRepayment: Identifiable {
    
}

// MARK: - Loan Repayment DTO
struct LoanRepaymentDTO: Codable {
    let id: UUID
    let amount: String
    let principalAmount: String
    let interestAmount: String
    let dueDate: Date
    let paidDate: Date?
    let status: String
    
    enum CodingKeys: String, CodingKey {
        case id, amount, status
        case principalAmount = "principal_amount"
        case interestAmount = "interest_amount"
        case dueDate = "due_date"
        case paidDate = "paid_date"
    }
}

// MARK: - Loan Repayment Request
struct LoanRepaymentRequest: Codable {
    let loanId: UUID
    let amount: String
    let paymentMethod: String
    
    enum CodingKeys: String, CodingKey {
        case loanId = "loan_id"
        case amount
        case paymentMethod = "payment_method"
    }
}

// MARK: - Credit Score
struct CreditScore: Codable {
    let score: Int
    let rating: String
    let factors: [CreditFactor]
    let lastUpdated: Date
    let nextReviewDate: Date
    
    enum CodingKeys: String, CodingKey {
        case score, rating, factors
        case lastUpdated = "last_updated"
        case nextReviewDate = "next_review_date"
    }
}

// MARK: - Credit Factor
struct CreditFactor: Codable {
    let name: String
    let impact: String
    let description: String
    let weight: Double
}

// MARK: - Loan Eligibility
struct LoanEligibility: Codable {
    let isEligible: Bool
    let maxAmount: String
    let recommendedAmount: String
    let interestRate: String
    let termInMonths: Int
    let reasons: [String]
    let suggestions: [String]
    
    enum CodingKeys: String, CodingKey {
        case isEligible, reasons, suggestions
        case maxAmount = "max_amount"
        case recommendedAmount = "recommended_amount"
        case interestRate = "interest_rate"
        case termInMonths = "term_in_months"
    }
}

