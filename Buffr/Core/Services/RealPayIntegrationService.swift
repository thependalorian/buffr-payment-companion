import Foundation
import SwiftUI
import CryptoKit

// MARK: - RealPay Integration Service
class RealPayIntegrationService: ObservableObject {
    @Published var isConnected = false
    @Published var merchantInfo: RealPayMerchantInfo?
    @Published var activeLoans: [RealPayLoan] = []
    @Published var loanHistory: [RealPayLoan] = []
    @Published var mandates: [RealPayMandate] = []
    @Published var instalments: [RealPayInstalment] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let logger: BuffrLogger
    private let apiClient: APIClient
    private let keychainService: KeychainService
    
    // RealPay Configuration
    private let realPayBaseURL = "https://api.realpaycollect.com"
    private let realPayCallbackIP = "197.231.169.160"
    private let webhookSecret: String
    
    init(logger: BuffrLogger = BuffrLogger(category: "RealPayIntegration"),
         apiClient: APIClient = APIClient.shared,
         keychainService: KeychainService = KeychainService.shared) {
        self.logger = logger
        self.apiClient = apiClient
        self.keychainService = keychainService
        self.webhookSecret = keychainService.retrieve(forKey: "realpay_webhook_secret") ?? ""
    }
    
    // MARK: - Connection Management
    
    func connectToRealPay(merchantNumber: String, apiKey: String, webhookSecret: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            // Store credentials securely
            try keychainService.store(merchantNumber, forKey: "realpay_merchant_number")
            try keychainService.store(apiKey, forKey: "realpay_api_key")
            try keychainService.store(webhookSecret, forKey: "realpay_webhook_secret")
            
            // Test connection
            let merchantInfo = try await fetchMerchantInfo(merchantNumber: merchantNumber)
            
            await MainActor.run {
                self.merchantInfo = merchantInfo
                self.isConnected = true
                self.isLoading = false
            }
            
            // Load active loans and mandates
            try await loadActiveLoans()
            try await loadMandates()
            
            logger.info("Successfully connected to RealPay", metadata: [
                "merchantNumber": merchantNumber,
                "merchantName": merchantInfo.businessName
            ])
            
        } catch {
            await MainActor.run {
                self.errorMessage = "Failed to connect to RealPay: \(error.localizedDescription)"
                self.isLoading = false
            }
            throw error
        }
    }
    
    func disconnectFromRealPay() async {
        // Clear stored credentials
        keychainService.delete(forKey: "realpay_merchant_number")
        keychainService.delete(forKey: "realpay_api_key")
        keychainService.delete(forKey: "realpay_webhook_secret")
        
        await MainActor.run {
            self.isConnected = false
            self.merchantInfo = nil
            self.activeLoans = []
            self.loanHistory = []
            self.mandates = []
            self.instalments = []
        }
        
        logger.info("Disconnected from RealPay")
    }
    
    // MARK: - Loan Management
    
    func createLoan(_ loanRequest: RealPayLoanRequest) async throws -> RealPayLoan {
        logger.info("Creating loan via RealPay", metadata: [
            "amount": "\(loanRequest.amount)",
            "customerId": loanRequest.customerId,
            "merchantNumber": loanRequest.merchantNumber
        ])
        
        let response: RealPayLoanResponse = try await apiClient.post(
            endpoint: "/api/v1/loans",
            body: loanRequest,
            baseURL: realPayBaseURL
        )
        
        // Log loan creation
        await logLoanCreation(response.loan)
        
        logger.info("Loan created successfully", metadata: [
            "loanId": response.loan.id,
            "status": response.loan.status.rawValue
        ])
        
        return response.loan
    }
    
    func getLoanDetails(loanId: String) async throws -> RealPayLoan {
        let loan: RealPayLoan = try await apiClient.get(
            endpoint: "/api/v1/loans/\(loanId)",
            baseURL: realPayBaseURL
        )
        
        return loan
    }
    
    func updateLoanStatus(loanId: String, status: RealPayLoanStatus, reason: String? = nil) async throws -> RealPayLoan {
        let updateRequest = RealPayLoanUpdateRequest(
            loanId: loanId,
            status: status,
            reason: reason,
            updatedAt: Date()
        )
        
        let response: RealPayLoanResponse = try await apiClient.put(
            endpoint: "/api/v1/loans/\(loanId)",
            body: updateRequest,
            baseURL: realPayBaseURL
        )
        
        logger.info("Loan status updated", metadata: [
            "loanId": loanId,
            "newStatus": status.rawValue,
            "reason": reason ?? "No reason provided"
        ])
        
        return response.loan
    }
    
    // MARK: - Mandate Management (Debicheck)
    
    func createMandate(_ mandateRequest: RealPayMandateRequest) async throws -> RealPayMandate {
        logger.info("Creating mandate via RealPay", metadata: [
            "customerId": mandateRequest.customerId,
            "accountNumber": mandateRequest.accountNumber,
            "amount": "\(mandateRequest.amount)"
        ])
        
        let response: RealPayMandateResponse = try await apiClient.post(
            endpoint: "/api/v1/mandates",
            body: mandateRequest,
            baseURL: realPayBaseURL
        )
        
        // Log mandate creation
        await logMandateCreation(response.mandate)
        
        logger.info("Mandate created successfully", metadata: [
            "mandateId": response.mandate.id,
            "status": response.mandate.status.rawValue
        ])
        
        return response.mandate
    }
    
    func getMandateDetails(mandateId: String) async throws -> RealPayMandate {
        let mandate: RealPayMandate = try await apiClient.get(
            endpoint: "/api/v1/mandates/\(mandateId)",
            baseURL: realPayBaseURL
        )
        
        return mandate
    }
    
    func updateMandate(mandateId: String, updateRequest: RealPayMandateUpdateRequest) async throws -> RealPayMandate {
        let response: RealPayMandateResponse = try await apiClient.put(
            endpoint: "/api/v1/mandates/\(mandateId)",
            body: updateRequest,
            baseURL: realPayBaseURL
        )
        
        logger.info("Mandate updated", metadata: [
            "mandateId": mandateId,
            "newStatus": response.mandate.status.rawValue
        ])
        
        return response.mandate
    }
    
    func cancelMandate(mandateId: String, reason: String) async throws -> RealPayMandate {
        let cancelRequest = RealPayMandateUpdateRequest(
            mandateId: mandateId,
            status: .cancelled,
            reason: reason,
            updatedAt: Date()
        )
        
        return try await updateMandate(mandateId: mandateId, updateRequest: cancelRequest)
    }
    
    // MARK: - Instalment Management
    
    func createInstalment(_ instalmentRequest: RealPayInstalmentRequest) async throws -> RealPayInstalment {
        logger.info("Creating instalment via RealPay", metadata: [
            "loanId": instalmentRequest.loanId,
            "amount": "\(instalmentRequest.amount)",
            "dueDate": instalmentRequest.dueDate.ISO8601Format()
        ])
        
        let response: RealPayInstalmentResponse = try await apiClient.post(
            endpoint: "/api/v1/instalments",
            body: instalmentRequest,
            baseURL: realPayBaseURL
        )
        
        // Log instalment creation
        await logInstalmentCreation(response.instalment)
        
        logger.info("Instalment created successfully", metadata: [
            "instalmentId": response.instalment.id,
            "status": response.instalment.status.rawValue
        ])
        
        return response.instalment
    }
    
    func getInstalmentDetails(instalmentId: String) async throws -> RealPayInstalment {
        let instalment: RealPayInstalment = try await apiClient.get(
            endpoint: "/api/v1/instalments/\(instalmentId)",
            baseURL: realPayBaseURL
        )
        
        return instalment
    }
    
    func processInstalmentPayment(instalmentId: String, paymentRequest: RealPayPaymentRequest) async throws -> RealPayPaymentResponse {
        logger.info("Processing instalment payment", metadata: [
            "instalmentId": instalmentId,
            "amount": "\(paymentRequest.amount)"
        ])
        
        let response: RealPayPaymentResponse = try await apiClient.post(
            endpoint: "/api/v1/instalments/\(instalmentId)/payments",
            body: paymentRequest,
            baseURL: realPayBaseURL
        )
        
        logger.info("Instalment payment processed", metadata: [
            "instalmentId": instalmentId,
            "paymentId": response.paymentId,
            "status": response.status.rawValue
        ])
        
        return response
    }
    
    // MARK: - Webhook Handling
    
    func handleWebhook(headers: [String: String], body: Data) async throws -> RealPayWebhookResponse {
        // Verify HMAC signature
        guard let hmacHeader = headers["x-hmac"],
              let callbackType = headers["x-callback"],
              let beneficiaryUser = headers["x-beneficiary-user"] else {
            throw RealPayError.invalidWebhookHeaders
        }
        
        // Verify HMAC signature
        let calculatedHMAC = calculateHMAC(data: body, secret: webhookSecret)
        guard hmacHeader == calculatedHMAC else {
            throw RealPayError.invalidHMACSignature
        }
        
        // Parse webhook data based on callback type
        switch callbackType {
        case "MANDATE":
            let mandate: RealPayMandate = try JSONDecoder().decode(RealPayMandate.self, from: body)
            await handleMandateWebhook(mandate: mandate, beneficiaryUser: beneficiaryUser)
            
        case "INSTALMENT":
            let instalment: RealPayInstalment = try JSONDecoder().decode(RealPayInstalment.self, from: body)
            await handleInstalmentWebhook(instalment: instalment, beneficiaryUser: beneficiaryUser)
            
        default:
            throw RealPayError.unknownCallbackType(callbackType)
        }
        
        return RealPayWebhookResponse(
            success: true,
            message: "Webhook processed successfully",
            processedAt: Date()
        )
    }
    
    private func calculateHMAC(data: Data, secret: String) -> String {
        let key = SymmetricKey(data: secret.data(using: .utf8)!)
        let hmac = HMAC<SHA256>.authenticationCode(for: data, using: key)
        return Data(hmac).base64EncodedString()
    }
    
    private func handleMandateWebhook(mandate: RealPayMandate, beneficiaryUser: String) async {
        logger.info("Processing mandate webhook", metadata: [
            "mandateId": mandate.id,
            "status": mandate.status.rawValue,
            "beneficiaryUser": beneficiaryUser
        ])
        
        // Update local mandate data
        await MainActor.run {
            if let index = self.mandates.firstIndex(where: { $0.id == mandate.id }) {
                self.mandates[index] = mandate
            } else {
                self.mandates.append(mandate)
            }
        }
    }
    
    private func handleInstalmentWebhook(instalment: RealPayInstalment, beneficiaryUser: String) async {
        logger.info("Processing instalment webhook", metadata: [
            "instalmentId": instalment.id,
            "status": instalment.status.rawValue,
            "beneficiaryUser": beneficiaryUser
        ])
        
        // Update local instalment data
        await MainActor.run {
            if let index = self.instalments.firstIndex(where: { $0.id == instalment.id }) {
                self.instalments[index] = instalment
            } else {
                self.instalments.append(instalment)
            }
        }
    }
    
    // MARK: - Reporting & Analytics
    
    func generateLoanReport(dateRange: DateRange) async throws -> RealPayLoanReport {
        let report: RealPayLoanReport = try await apiClient.get(
            endpoint: "/api/v1/reports/loans?startDate=\(dateRange.startDate.ISO8601Format())&endDate=\(dateRange.endDate.ISO8601Format())",
            baseURL: realPayBaseURL
        )
        
        return report
    }
    
    func generateMandateReport(dateRange: DateRange) async throws -> RealPayMandateReport {
        let report: RealPayMandateReport = try await apiClient.get(
            endpoint: "/api/v1/reports/mandates?startDate=\(dateRange.startDate.ISO8601Format())&endDate=\(dateRange.endDate.ISO8601Format())",
            baseURL: realPayBaseURL
        )
        
        return report
    }
    
    func generateInstalmentReport(dateRange: DateRange) async throws -> RealPayInstalmentReport {
        let report: RealPayInstalmentReport = try await apiClient.get(
            endpoint: "/api/v1/reports/instalments?startDate=\(dateRange.startDate.ISO8601Format())&endDate=\(dateRange.endDate.ISO8601Format())",
            baseURL: realPayBaseURL
        )
        
        return report
    }
    
    // MARK: - Helper Methods
    
    private func fetchMerchantInfo(merchantNumber: String) async throws -> RealPayMerchantInfo {
        let merchantInfo: RealPayMerchantInfo = try await apiClient.get(
            endpoint: "/api/v1/merchants/\(merchantNumber)",
            baseURL: realPayBaseURL
        )
        
        return merchantInfo
    }
    
    private func loadActiveLoans() async throws {
        let loans: [RealPayLoan] = try await apiClient.get(
            endpoint: "/api/v1/loans?status=active",
            baseURL: realPayBaseURL
        )
        
        await MainActor.run {
            self.activeLoans = loans
        }
    }
    
    private func loadMandates() async throws {
        let mandates: [RealPayMandate] = try await apiClient.get(
            endpoint: "/api/v1/mandates",
            baseURL: realPayBaseURL
        )
        
        await MainActor.run {
            self.mandates = mandates
        }
    }
    
    private func logLoanCreation(_ loan: RealPayLoan) async {
        logger.info("RealPay loan created", metadata: [
            "loanId": loan.id,
            "amount": "\(loan.amount)",
            "customerId": loan.customerId,
            "status": loan.status.rawValue
        ])
    }
    
    private func logMandateCreation(_ mandate: RealPayMandate) async {
        logger.info("RealPay mandate created", metadata: [
            "mandateId": mandate.id,
            "customerId": mandate.customerId,
            "amount": "\(mandate.amount)",
            "status": mandate.status.rawValue
        ])
    }
    
    private func logInstalmentCreation(_ instalment: RealPayInstalment) async {
        logger.info("RealPay instalment created", metadata: [
            "instalmentId": instalment.id,
            "loanId": instalment.loanId,
            "amount": "\(instalment.amount)",
            "status": instalment.status.rawValue
        ])
    }
}

// MARK: - RealPay Models

struct RealPayMerchantInfo: Codable {
    let merchantNumber: String
    let businessName: String
    let businessType: String
    let contactEmail: String
    let contactPhone: String
    let address: RealPayAddress
    let bankDetails: RealPayBankDetails
    let isActive: Bool
    let createdAt: Date
    let lastUpdated: Date
}

struct RealPayAddress: Codable {
    let street: String
    let city: String
    let postalCode: String
    let country: String
}

struct RealPayBankDetails: Codable {
    let bankName: String
    let accountNumber: String
    let branchCode: String
    let accountHolder: String
}

// MARK: - Loan Models

struct RealPayLoanRequest: Codable {
    let customerId: String
    let amount: Double
    let term: Int // months
    let interestRate: Double
    let merchantNumber: String
    let purpose: String
    let customerInfo: RealPayCustomerInfo
    let collateral: RealPayCollateral?
    let repaymentSchedule: RealPayRepaymentSchedule
}

struct RealPayCustomerInfo: Codable {
    let firstName: String
    let lastName: String
    let idNumber: String
    let phoneNumber: String
    let email: String
    let address: RealPayAddress
    let employment: RealPayEmployment
}

struct RealPayEmployment: Codable {
    let employer: String
    let position: String
    let monthlyIncome: Double
    let employmentType: String
    let startDate: Date
}

struct RealPayCollateral: Codable {
    let type: String
    let description: String
    let value: Double
    let documents: [String]
}

struct RealPayRepaymentSchedule: Codable {
    let frequency: RealPayRepaymentFrequency
    let startDate: Date
    let endDate: Date
    let instalmentAmount: Double
}

enum RealPayRepaymentFrequency: String, CaseIterable, Codable {
    case weekly = "weekly"
    case biweekly = "biweekly"
    case monthly = "monthly"
    case quarterly = "quarterly"
}

struct RealPayLoan: Codable, Identifiable {
    let id: String
    let customerId: String
    let amount: Double
    let term: Int
    let interestRate: Double
    let status: RealPayLoanStatus
    let purpose: String
    let disbursedAmount: Double?
    let disbursedAt: Date?
    let maturityDate: Date
    let createdAt: Date
    let updatedAt: Date
    let customerInfo: RealPayCustomerInfo
    let repaymentSchedule: RealPayRepaymentSchedule
    let instalments: [RealPayInstalment]?
}

enum RealPayLoanStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case approved = "approved"
    case disbursed = "disbursed"
    case active = "active"
    case completed = "completed"
    case defaulted = "defaulted"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending Approval"
        case .approved:
            return "Approved"
        case .disbursed:
            return "Disbursed"
        case .active:
            return "Active"
        case .completed:
            return "Completed"
        case .defaulted:
            return "Defaulted"
        case .cancelled:
            return "Cancelled"
        }
    }
    
    var color: Color {
        switch self {
        case .pending:
            return .buffrWarning
        case .approved:
            return .buffrPrimary
        case .disbursed:
            return .buffrAccent
        case .active:
            return .buffrSuccess
        case .completed:
            return .buffrTextSecondary
        case .defaulted:
            return .buffrError
        case .cancelled:
            return .buffrTextSecondary
        }
    }
}

struct RealPayLoanResponse: Codable {
    let loan: RealPayLoan
    let message: String
    let success: Bool
}

struct RealPayLoanUpdateRequest: Codable {
    let loanId: String
    let status: RealPayLoanStatus
    let reason: String?
    let updatedAt: Date
}

// MARK: - Mandate Models (Debicheck)

struct RealPayMandateRequest: Codable {
    let customerId: String
    let accountNumber: String
    let bankCode: String
    let amount: Double
    let frequency: RealPayMandateFrequency
    let startDate: Date
    let endDate: Date?
    let reference: String
    let customerInfo: RealPayCustomerInfo
}

enum RealPayMandateFrequency: String, CaseIterable, Codable {
    case once = "once"
    case weekly = "weekly"
    case monthly = "monthly"
    case quarterly = "quarterly"
    case annually = "annually"
}

struct RealPayMandate: Codable, Identifiable {
    let id: String
    let customerId: String
    let accountNumber: String
    let bankCode: String
    let amount: Double
    let frequency: RealPayMandateFrequency
    let status: RealPayMandateStatus
    let startDate: Date
    let endDate: Date?
    let reference: String
    let createdAt: Date
    let updatedAt: Date
    let customerInfo: RealPayCustomerInfo
    let lastCollectionDate: Date?
    let nextCollectionDate: Date?
}

enum RealPayMandateStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case active = "active"
    case suspended = "suspended"
    case cancelled = "cancelled"
    case expired = "expired"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .active:
            return "Active"
        case .suspended:
            return "Suspended"
        case .cancelled:
            return "Cancelled"
        case .expired:
            return "Expired"
        }
    }
    
    var color: Color {
        switch self {
        case .pending:
            return .buffrWarning
        case .active:
            return .buffrSuccess
        case .suspended:
            return .buffrError
        case .cancelled:
            return .buffrTextSecondary
        case .expired:
            return .buffrTextSecondary
        }
    }
}

struct RealPayMandateResponse: Codable {
    let mandate: RealPayMandate
    let message: String
    let success: Bool
}

struct RealPayMandateUpdateRequest: Codable {
    let mandateId: String
    let status: RealPayMandateStatus
    let reason: String?
    let updatedAt: Date
}

// MARK: - Instalment Models

struct RealPayInstalmentRequest: Codable {
    let loanId: String
    let amount: Double
    let dueDate: Date
    let instalmentNumber: Int
    let principalAmount: Double
    let interestAmount: Double
    let fees: Double
    let reference: String
}

struct RealPayInstalment: Codable, Identifiable {
    let id: String
    let loanId: String
    let amount: Double
    let dueDate: Date
    let instalmentNumber: Int
    let status: RealPayInstalmentStatus
    let principalAmount: Double
    let interestAmount: Double
    let fees: Double
    let paidAmount: Double
    let paidAt: Date?
    let reference: String
    let createdAt: Date
    let updatedAt: Date
    let paymentMethod: String?
    let transactionId: String?
}

enum RealPayInstalmentStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case paid = "paid"
    case overdue = "overdue"
    case defaulted = "defaulted"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .paid:
            return "Paid"
        case .overdue:
            return "Overdue"
        case .defaulted:
            return "Defaulted"
        case .cancelled:
            return "Cancelled"
        }
    }
    
    var color: Color {
        switch self {
        case .pending:
            return .buffrWarning
        case .paid:
            return .buffrSuccess
        case .overdue:
            return .buffrError
        case .defaulted:
            return .buffrError
        case .cancelled:
            return .buffrTextSecondary
        }
    }
}

struct RealPayInstalmentResponse: Codable {
    let instalment: RealPayInstalment
    let message: String
    let success: Bool
}

// MARK: - Payment Models

struct RealPayPaymentRequest: Codable {
    let amount: Double
    let paymentMethod: RealPayPaymentMethod
    let reference: String
    let customerInfo: RealPayCustomerInfo
    let bankDetails: RealPayBankDetails?
}

enum RealPayPaymentMethod: String, CaseIterable, Codable {
    case debitOrder = "debit_order"
    case bankTransfer = "bank_transfer"
    case cash = "cash"
    case card = "card"
    case mobileMoney = "mobile_money"
}

struct RealPayPaymentResponse: Codable {
    let paymentId: String
    let status: RealPayPaymentStatus
    let amount: Double
    let transactionId: String?
    let processedAt: Date
    let reference: String
}

enum RealPayPaymentStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .processing:
            return "Processing"
        case .completed:
            return "Completed"
        case .failed:
            return "Failed"
        case .cancelled:
            return "Cancelled"
        }
    }
    
    var color: Color {
        switch self {
        case .pending:
            return .buffrWarning
        case .processing:
            return .buffrPrimary
        case .completed:
            return .buffrSuccess
        case .failed:
            return .buffrError
        case .cancelled:
            return .buffrTextSecondary
        }
    }
}

// MARK: - Webhook Models

struct RealPayWebhookResponse: Codable {
    let success: Bool
    let message: String
    let processedAt: Date
}

// MARK: - Report Models

struct RealPayLoanReport: Codable {
    let reportId: String
    let dateRange: DateRange
    let totalLoans: Int
    let totalAmount: Double
    let totalDisbursed: Double
    let totalRepaid: Double
    let totalOutstanding: Double
    let averageLoanSize: Double
    let defaultRate: Double
    let loans: [RealPayLoan]
    let summary: RealPayLoanSummary
    let generatedAt: Date
}

struct RealPayLoanSummary: Codable {
    let activeLoans: Int
    let completedLoans: Int
    let defaultedLoans: Int
    let pendingLoans: Int
    let totalActiveAmount: Double
    let totalCompletedAmount: Double
    let totalDefaultedAmount: Double
    let totalPendingAmount: Double
}

struct RealPayMandateReport: Codable {
    let reportId: String
    let dateRange: DateRange
    let totalMandates: Int
    let activeMandates: Int
    let totalCollections: Int
    let totalAmount: Double
    let successRate: Double
    let mandates: [RealPayMandate]
    let summary: RealPayMandateSummary
    let generatedAt: Date
}

struct RealPayMandateSummary: Codable {
    let activeMandates: Int
    let suspendedMandates: Int
    let cancelledMandates: Int
    let expiredMandates: Int
    let totalActiveAmount: Double
    let totalSuspendedAmount: Double
    let totalCancelledAmount: Double
    let totalExpiredAmount: Double
}

struct RealPayInstalmentReport: Codable {
    let reportId: String
    let dateRange: DateRange
    let totalInstalments: Int
    let paidInstalments: Int
    let overdueInstalments: Int
    let defaultedInstalments: Int
    let totalAmount: Double
    let paidAmount: Double
    let overdueAmount: Double
    let defaultedAmount: Double
    let collectionRate: Double
    let instalments: [RealPayInstalment]
    let summary: RealPayInstalmentSummary
    let generatedAt: Date
}

struct RealPayInstalmentSummary: Codable {
    let paidInstalments: Int
    let overdueInstalments: Int
    let defaultedInstalments: Int
    let pendingInstalments: Int
    let totalPaidAmount: Double
    let totalOverdueAmount: Double
    let totalDefaultedAmount: Double
    let totalPendingAmount: Double
}

// MARK: - Error Models

enum RealPayError: Error, LocalizedError {
    case invalidWebhookHeaders
    case invalidHMACSignature
    case unknownCallbackType(String)
    case connectionFailed
    case authenticationFailed
    case insufficientFunds
    case loanNotFound
    case mandateNotFound
    case instalmentNotFound
    case invalidLoanAmount
    case invalidCustomerData
    case networkError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidWebhookHeaders:
            return "Invalid webhook headers provided"
        case .invalidHMACSignature:
            return "Invalid HMAC signature in webhook"
        case .unknownCallbackType(let type):
            return "Unknown callback type: \(type)"
        case .connectionFailed:
            return "Failed to connect to RealPay"
        case .authenticationFailed:
            return "Authentication failed with RealPay"
        case .insufficientFunds:
            return "Insufficient funds for transaction"
        case .loanNotFound:
            return "Loan not found"
        case .mandateNotFound:
            return "Mandate not found"
        case .instalmentNotFound:
            return "Instalment not found"
        case .invalidLoanAmount:
            return "Invalid loan amount"
        case .invalidCustomerData:
            return "Invalid customer data provided"
        case .networkError(let message):
            return "Network error: \(message)"
        }
    }
}

// MARK: - Date Range Helper

struct DateRange: Codable {
    let startDate: Date
    let endDate: Date
    
    init(startDate: Date, endDate: Date) {
        self.startDate = startDate
        self.endDate = endDate
    }
}
