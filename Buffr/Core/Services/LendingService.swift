import Foundation
import Combine

/// LendingService handles all loan-related operations and business logic
class LendingService: ObservableObject {
    private let apiClient: APIClient
    private let tokenManager: TokenManager
    private var cancellables = Set<AnyCancellable>()
    
    @Published var loans: [Loan] = []
    @Published var loanOffers: [LoanOffer] = []
    @Published var creditScore: CreditScore?
    @Published var isLoading = false
    @Published var error: Error?
    
    init(apiClient: APIClient, tokenManager: TokenManager) {
        self.apiClient = apiClient
        self.tokenManager = tokenManager
    }
    
    // MARK: - Loan Management
    
    /// Fetch all user loans
    func fetchLoans() {
        isLoading = true
        error = nil
        
        apiClient.request(endpoint: .loans, method: .GET)
            .decode(type: [Loan].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error
                    }
                },
                receiveValue: { [weak self] loans in
                    self?.loans = loans
                }
            )
            .store(in: &cancellables)
    }
    
    /// Apply for a new loan
    func applyForLoan(_ application: LoanApplication) -> AnyPublisher<Loan, Error> {
        return apiClient.request(endpoint: .loanApplications, method: .POST, body: application)
            .decode(type: Loan.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .handleEvents(receiveOutput: { [weak self] loan in
                self?.loans.append(loan)
            })
            .eraseToAnyPublisher()
    }
    
    /// Get loan offers based on user profile
    func fetchLoanOffers() {
        isLoading = true
        error = nil
        
        apiClient.request(endpoint: .loanOffers, method: .GET)
            .decode(type: [LoanOffer].self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error
                    }
                },
                receiveValue: { [weak self] offers in
                    self?.loanOffers = offers
                }
            )
            .store(in: &cancellables)
    }
    
    /// Calculate loan eligibility
    func calculateEligibility(amount: Double, term: Int) -> AnyPublisher<LoanEligibility, Error> {
        let request = LoanEligibilityRequest(amount: amount, term: term)
        
        return apiClient.request(endpoint: .loanEligibility, method: .POST, body: request)
            .decode(type: LoanEligibility.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    /// Make a loan payment
    func makeLoanPayment(loanId: UUID, amount: Double, paymentMethod: PaymentMethod) -> AnyPublisher<PaymentResponse, Error> {
        let payment = LoanPayment(loanId: loanId, amount: amount, method: paymentMethod)
        
        return apiClient.request(endpoint: .loanPayments, method: .POST, body: payment)
            .decode(type: PaymentResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .handleEvents(receiveOutput: { [weak self] _ in
                // Refresh loans after payment
                self?.fetchLoans()
            })
            .eraseToAnyPublisher()
    }
    
    /// Get loan payment history
    func fetchLoanPaymentHistory(loanId: UUID) -> AnyPublisher<[LoanPayment], Error> {
        return apiClient.request(endpoint: .loanPaymentHistory(loanId), method: .GET)
            .decode(type: [LoanPayment].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    // MARK: - Credit Score Management
    
    /// Fetch user's credit score
    func fetchCreditScore() {
        isLoading = true
        error = nil
        
        apiClient.request(endpoint: .creditScore, method: .GET)
            .decode(type: CreditScore.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error
                    }
                },
                receiveValue: { [weak self] creditScore in
                    self?.creditScore = creditScore
                }
            )
            .store(in: &cancellables)
    }
    
    /// Get credit improvement plan
    func fetchCreditImprovementPlan() -> AnyPublisher<CreditImprovementPlan, Error> {
        return apiClient.request(endpoint: .creditImprovementPlan, method: .GET)
            .decode(type: CreditImprovementPlan.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    /// Update credit improvement action
    func updateCreditAction(actionId: UUID, status: ActionStatus) -> AnyPublisher<ImprovementAction, Error> {
        let update = CreditActionUpdate(actionId: actionId, status: status)
        
        return apiClient.request(endpoint: .creditActionUpdate, method: .PUT, body: update)
            .decode(type: ImprovementAction.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    // MARK: - Loan Calculator
    
    /// Calculate loan terms and payments
    func calculateLoanTerms(amount: Double, interestRate: Double, term: Int) -> LoanCalculation {
        let monthlyRate = interestRate / 100 / 12
        let numberOfPayments = Double(term)
        
        // Calculate monthly payment using PMT formula
        let monthlyPayment: Double
        if monthlyRate > 0 {
            monthlyPayment = amount * (monthlyRate * pow(1 + monthlyRate, numberOfPayments)) / (pow(1 + monthlyRate, numberOfPayments) - 1)
        } else {
            monthlyPayment = amount / numberOfPayments
        }
        
        let totalPayment = monthlyPayment * numberOfPayments
        let totalInterest = totalPayment - amount
        
        return LoanCalculation(
            principal: amount,
            monthlyPayment: monthlyPayment,
            totalPayment: totalPayment,
            totalInterest: totalInterest,
            interestRate: interestRate,
            term: term
        )
    }
    
    // MARK: - Business Logic Validation
    
    /// Validate loan application
    func validateLoanApplication(_ application: LoanApplication) -> ValidationResult {
        var errors: [String] = []
        
        // Amount validation
        if application.amount <= 0 {
            errors.append("Loan amount must be greater than zero")
        }
        
        if application.amount > 1000000 { // Max loan amount
            errors.append("Loan amount exceeds maximum limit")
        }
        
        // Term validation
        if application.term < 1 || application.term > 60 {
            errors.append("Loan term must be between 1 and 60 months")
        }
        
        // Purpose validation
        if application.purpose.isEmpty {
            errors.append("Loan purpose is required")
        }
        
        // Income validation
        if application.monthlyIncome <= 0 {
            errors.append("Monthly income must be provided")
        }
        
        // Debt-to-income ratio validation
        let debtToIncomeRatio = (application.monthlyDebt / application.monthlyIncome) * 100
        if debtToIncomeRatio > 40 {
            errors.append("Debt-to-income ratio is too high")
        }
        
        return ValidationResult(isValid: errors.isEmpty, errors: errors)
    }
    
    /// Check loan eligibility based on credit score and income
    func checkEligibility(creditScore: Int, monthlyIncome: Double, requestedAmount: Double) -> EligibilityResult {
        var eligible = true
        var maxAmount = 0.0
        var interestRate = 0.0
        var reasons: [String] = []
        
        // Credit score requirements
        if creditScore < 300 {
            eligible = false
            reasons.append("Credit score too low")
        } else if creditScore < 500 {
            interestRate = 25.0
            maxAmount = monthlyIncome * 2
        } else if creditScore < 650 {
            interestRate = 18.0
            maxAmount = monthlyIncome * 3
        } else if creditScore < 750 {
            interestRate = 12.0
            maxAmount = monthlyIncome * 4
        } else {
            interestRate = 8.0
            maxAmount = monthlyIncome * 5
        }
        
        // Income requirements
        if monthlyIncome < 5000 {
            eligible = false
            reasons.append("Monthly income too low")
        }
        
        // Amount requirements
        if requestedAmount > maxAmount {
            eligible = false
            reasons.append("Requested amount exceeds maximum based on income")
        }
        
        return EligibilityResult(
            eligible: eligible,
            maxAmount: maxAmount,
            interestRate: interestRate,
            reasons: reasons
        )
    }
}

// MARK: - Supporting Models

struct LoanApplication: Codable {
    let amount: Double
    let term: Int
    let purpose: String
    let monthlyIncome: Double
    let monthlyDebt: Double
    let employmentStatus: EmploymentStatus
    let employmentDuration: Int
    let collateral: String?
    let guarantor: GuarantorInfo?
    
    enum CodingKeys: String, CodingKey {
        case amount, term, purpose
        case monthlyIncome = "monthly_income"
        case monthlyDebt = "monthly_debt"
        case employmentStatus = "employment_status"
        case employmentDuration = "employment_duration"
        case collateral, guarantor
    }
}

struct LoanOffer: Codable, Identifiable {
    let id: UUID
    let amount: Double
    let interestRate: Double
    let term: Int
    let monthlyPayment: Double
    let totalPayment: Double
    let type: LoanType
    let features: [String]
    let isPreApproved: Bool
    let expiresAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, amount, interestRate = "interest_rate"
        case term, monthlyPayment = "monthly_payment"
        case totalPayment = "total_payment"
        case type, features
        case isPreApproved = "is_pre_approved"
        case expiresAt = "expires_at"
    }
}

struct LoanEligibility: Codable {
    let eligible: Bool
    let maxAmount: Double
    let interestRate: Double
    let reasons: [String]
    let recommendations: [String]
}

struct LoanEligibilityRequest: Codable {
    let amount: Double
    let term: Int
}

struct LoanPayment: Codable, Identifiable {
    let id: UUID
    let loanId: UUID
    let amount: Double
    let method: PaymentMethod
    let status: PaymentStatus
    let paidAt: Date
    let reference: String
    
    enum CodingKeys: String, CodingKey {
        case id, loanId = "loan_id"
        case amount, method, status
        case paidAt = "paid_at"
        case reference
    }
}

struct LoanCalculation: Codable {
    let principal: Double
    let monthlyPayment: Double
    let totalPayment: Double
    let totalInterest: Double
    let interestRate: Double
    let term: Int
}

struct ValidationResult {
    let isValid: Bool
    let errors: [String]
}

struct EligibilityResult {
    let eligible: Bool
    let maxAmount: Double
    let interestRate: Double
    let reasons: [String]
}

enum EmploymentStatus: String, Codable, CaseIterable {
    case employed = "employed"
    case selfEmployed = "self_employed"
    case unemployed = "unemployed"
    case student = "student"
    case retired = "retired"
    
    var displayName: String {
        switch self {
        case .employed: return "Employed"
        case .selfEmployed: return "Self-Employed"
        case .unemployed: return "Unemployed"
        case .student: return "Student"
        case .retired: return "Retired"
        }
    }
}

struct GuarantorInfo: Codable {
    let name: String
    let phone: String
    let relationship: String
    let monthlyIncome: Double
    let isVerified: Bool
    
    enum CodingKeys: String, CodingKey {
        case name, phone, relationship
        case monthlyIncome = "monthly_income"
        case isVerified = "is_verified"
    }
}

struct CreditActionUpdate: Codable {
    let actionId: UUID
    let status: ActionStatus
    
    enum CodingKeys: String, CodingKey {
        case actionId = "action_id"
        case status
    }
}

// MARK: - API Endpoints Extension

extension APIEndpoint {
    static let loans = APIEndpoint(path: "/api/v1/loans")
    static let loanApplications = APIEndpoint(path: "/api/v1/loans/applications")
    static let loanOffers = APIEndpoint(path: "/api/v1/loans/offers")
    static let loanEligibility = APIEndpoint(path: "/api/v1/loans/eligibility")
    static let loanPayments = APIEndpoint(path: "/api/v1/loans/payments")
    static let loanPaymentHistory = { (loanId: UUID) in
        APIEndpoint(path: "/api/v1/loans/\(loanId)/payments")
    }
    static let creditScore = APIEndpoint(path: "/api/v1/credit/score")
    static let creditImprovementPlan = APIEndpoint(path: "/api/v1/credit/improvement-plan")
    static let creditActionUpdate = APIEndpoint(path: "/api/v1/credit/actions/update")
}
