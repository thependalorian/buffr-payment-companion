//
//  NamibianPaymentService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-14.
//  Namibian Payment Service - Local payment methods and compliance
//

import Foundation
import Combine

// MARK: - Namibian Payment Methods
enum NamibianPaymentMethod: String, CaseIterable, Codable {
    case bankTransfer = "bank_transfer"
    case mobileMoney = "mobile_money"
    case eWallet = "ewallet"
    case cashDeposit = "cash_deposit"
    case cardPayment = "card_payment"
    case instantEFT = "instant_eft"
    
    var displayName: String {
        switch self {
        case .bankTransfer: return "Bank Transfer"
        case .mobileMoney: return "Mobile Money"
        case .eWallet: return "eWallet"
        case .cashDeposit: return "Cash Deposit"
        case .cardPayment: return "Card Payment"
        case .instantEFT: return "Instant EFT"
        }
    }
    
    var icon: String {
        switch self {
        case .bankTransfer: return "building.2"
        case .mobileMoney: return "phone"
        case .eWallet: return "wallet.pass"
        case .cashDeposit: return "banknote"
        case .cardPayment: return "creditcard"
        case .instantEFT: return "bolt"
        }
    }
}

// MARK: - Namibian Banks
enum NamibianBank: String, CaseIterable, Codable {
    case bankWindhoek = "bank_windhoek"
    case firstNationalBank = "fnb"
    case standardBank = "standard_bank"
    case nedbank = "nedbank"
    case bankBIC = "bank_bic"
    case letshego = "letshego"
    case bancoAtlantico = "banco_atlantico"
    case trustcoBank = "trustco_bank"
    
    var displayName: String {
        switch self {
        case .bankWindhoek: return "Bank Windhoek Limited"
        case .firstNationalBank: return "First National Bank Namibia"
        case .standardBank: return "Standard Bank Namibia"
        case .nedbank: return "Nedbank Namibia"
        case .bankBIC: return "Bank BIC Namibia"
        case .letshego: return "Letshego Bank Namibia"
        case .bancoAtlantico: return "Banco Privado Atlântico"
        case .trustcoBank: return "Trustco Bank"
        }
    }
    
    var bankCode: String {
        switch self {
        case .bankWindhoek: return "0001"
        case .firstNationalBank: return "0002"
        case .standardBank: return "0003"
        case .nedbank: return "0004"
        case .bankBIC: return "0005"
        case .letshego: return "0006"
        case .bancoAtlantico: return "0007"
        case .trustcoBank: return "0008"
        }
    }
}

// MARK: - Namclear Integration (National Payment Clearing House)
struct NamclearIntegration {
    static let namPayEndpoint = "https://api.namclear.com.na/nampay"
    static let namSwitchEndpoint = "https://api.namclear.com.na/namswitch"
    
    // Namclear handles interbank clearing and settlement
    static func processInterbankTransfer(_ transfer: InterbankTransfer) -> AnyPublisher<NamclearResponse, Error> {
        return Future<NamclearResponse, Error> { promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                // Demo Namclear processing
                let response = NamclearResponse(
                    transactionId: "NC_\(Int.random(in: 100000...999999))",
                    status: "cleared",
                    clearingTime: ISO8601DateFormatter().string(from: Date()),
                    settlementDate: Calendar.current.date(byAdding: .day, value: 1, to: Date())?.ISO8601Format() ?? "",
                    fees: 2.50, // NAD
                    reference: transfer.reference
                )
                promise(.success(response))
            }
        }
        .eraseToAnyPublisher()
    }
}

struct InterbankTransfer: Codable {
    let fromBank: NamibianBank
    let toBank: NamibianBank
    let amount: Double
    let currency: String
    let reference: String
    let description: String
}

struct NamclearResponse: Codable {
    let transactionId: String
    let status: String
    let clearingTime: String
    let settlementDate: String
    let fees: Double
    let reference: String
}

// MARK: - Payment Request Models
struct NamibianPaymentRequest: Codable {
    let amount: Double
    let currency: String // NAD
    let paymentMethod: NamibianPaymentMethod
    let recipientName: String
    let recipientAccount: String?
    let recipientPhone: String?
    let recipientBank: NamibianBank?
    let description: String
    let reference: String
    let pin: String
    let biometricAuth: Bool
}

struct NamibianPaymentResponse: Codable {
    let transactionId: String
    let status: PaymentStatus
    let amount: Double
    let currency: String
    let fees: Double
    let totalAmount: Double
    let reference: String
    let timestamp: String
    let bankReference: String?
    let processingTime: Int // seconds
}

enum PaymentStatus: String, Codable {
    case pending = "pending"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
    case requiresApproval = "requires_approval"
}

// MARK: - Namibian Payment Service
class NamibianPaymentService: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var availablePaymentMethods: [NamibianPaymentMethod] = []
    @Published var supportedBanks: [NamibianBank] = []
    
    private var cancellables = Set<AnyCancellable>()
    private let baseURL = "https://api.buffr.com/namibian-payments"
    
    init() {
        loadSupportedPaymentMethods()
        loadSupportedBanks()
    }
    
    // MARK: - Payment Methods
    func processPayment(_ request: NamibianPaymentRequest) -> AnyPublisher<NamibianPaymentResponse, Error> {
        isLoading = true
        
        return Future<NamibianPaymentResponse, Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self?.isLoading = false
                
                // Demo payment processing with realistic Namibian banking
                let response = NamibianPaymentResponse(
                    transactionId: "TXN_\(Int.random(in: 100000...999999))",
                    status: .completed,
                    amount: request.amount,
                    currency: request.currency,
                    fees: self?.calculateFees(amount: request.amount, method: request.paymentMethod) ?? 0.0,
                    totalAmount: request.amount + (self?.calculateFees(amount: request.amount, method: request.paymentMethod) ?? 0.0),
                    reference: request.reference,
                    timestamp: ISO8601DateFormatter().string(from: Date()),
                    bankReference: "BANK_\(Int.random(in: 1000000...9999999))",
                    processingTime: Int.random(in: 30...120)
                )
                
                promise(.success(response))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func getPaymentStatus(transactionId: String) -> AnyPublisher<PaymentStatus, Error> {
        return Future<PaymentStatus, Error> { promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                // Demo status check
                let statuses: [PaymentStatus] = [.pending, .processing, .completed, .failed]
                promise(.success(statuses.randomElement() ?? .completed))
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Fee Calculation (Namibian Banking Standards)
    private func calculateFees(amount: Double, method: NamibianPaymentMethod) -> Double {
        switch method {
        case .bankTransfer:
            return amount <= 1000 ? 15.0 : 25.0 // NAD
        case .mobileMoney:
            return amount * 0.015 // 1.5%
        case .eWallet:
            return amount * 0.01 // 1%
        case .cashDeposit:
            return 10.0 // Fixed fee
        case .cardPayment:
            return amount * 0.025 // 2.5%
        case .instantEFT:
            return amount * 0.02 // 2%
        }
    }
    
    // MARK: - Compliance & Security
    func validatePaymentRequest(_ request: NamibianPaymentRequest) -> ValidationResult {
        var errors: [String] = []
        
        // Amount validation (Bank of Namibia regulations)
        if request.amount <= 0 {
            errors.append("Amount must be greater than zero")
        }
        
        if request.amount > 100000 { // NAD 100,000 limit for demo
            errors.append("Amount exceeds daily limit")
        }
        
        // Currency validation
        if request.currency != "NAD" {
            errors.append("Only Namibian Dollar (NAD) is supported")
        }
        
        // PIN validation
        if request.pin.count != 4 {
            errors.append("PIN must be 4 digits")
        }
        
        // Account validation based on payment method
        switch request.paymentMethod {
        case .bankTransfer, .instantEFT:
            if request.recipientAccount?.isEmpty != false {
                errors.append("Account number is required for bank transfers")
            }
            if request.recipientBank == nil {
                errors.append("Bank selection is required")
            }
        case .mobileMoney:
            if request.recipientPhone?.isEmpty != false {
                errors.append("Phone number is required for mobile money")
            }
        default:
            break
        }
        
        return ValidationResult(isValid: errors.isEmpty, errors: errors)
    }
    
    // MARK: - Demo Data Loading
    private func loadSupportedPaymentMethods() {
        availablePaymentMethods = NamibianPaymentMethod.allCases
    }
    
    private func loadSupportedBanks() {
        supportedBanks = NamibianBank.allCases
    }
    
    // MARK: - Banking Information
    func getSupportedBanks() -> [NamibianBank] {
        return supportedBanks
    }
    
    func getDevelopmentFinanceInstitutions() -> [NamibianDFI] {
        return developmentFinanceInstitutions
    }
    
    func getIndigenousBanks() -> [NamibianBank] {
        return supportedBanks.filter { $0.isIndigenous }
    }
    
    func getCommercialBanks() -> [NamibianBank] {
        return supportedBanks.filter { $0.bankType == .commercial }
    }
    
    // MARK: - Transaction Limits (Bank of Namibia Compliance)
    func getTransactionLimits() -> TransactionLimits {
        return TransactionLimits(
            dailyLimit: 100000, // NAD 100,000
            monthlyLimit: 2000000, // NAD 2,000,000
            singleTransactionLimit: 50000, // NAD 50,000
            minimumAmount: 1.0, // NAD 1
            maximumAmount: 100000 // NAD 100,000
        )
    }
}

// MARK: - Supporting Models
struct ValidationResult {
    let isValid: Bool
    let errors: [String]
}

struct TransactionLimits {
    let dailyLimit: Double
    let monthlyLimit: Double
    let singleTransactionLimit: Double
    let minimumAmount: Double
    let maximumAmount: Double
}

// MARK: - Mobile Money Integration
struct MobileMoneyProvider: Codable {
    let id: String
    let name: String
    let code: String
    let isActive: Bool
}

// MARK: - Bank Transfer Details
struct BankTransferDetails: Codable {
    let bankCode: String
    let branchCode: String
    let accountNumber: String
    let accountType: String
    let accountHolderName: String
}
