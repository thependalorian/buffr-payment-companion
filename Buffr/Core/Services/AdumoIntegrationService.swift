import Foundation
import SwiftUI

// MARK: - Adumo Integration Service
class AdumoIntegrationService: ObservableObject {
    @Published var isConnected = false
    @Published var merchantInfo: AdumoMerchantInfo?
    @Published var paymentMethods: [AdumoPaymentMethod] = []
    @Published var transactionHistory: [AdumoTransaction] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let logger: BuffrLogger
    private let apiClient: APIClient
    private let keychainService: KeychainService
    
    // Adumo API Configuration - Based on official documentation
    private let adumoTestURL = "https://staging-apiv3.adumoonline.com"
    private let adumoProductionURL = "https://apiv3.adumoonline.com"
    private let adumoNamibiaURL = "https://api.innervation.co.na" // Innervation Namibia
    
    // Test credentials from Adumo documentation
    private let testMerchantID = "9BA5008C-08EE-4286-A349-54AF91A621B0"
    private let testJWTSecret = "yglTxLCSMm7PEsfaMszAKf2LSRvM2qVW"
    
    init(logger: BuffrLogger = BuffrLogger(category: "AdumoIntegration"),
         apiClient: APIClient = APIClient.shared,
         keychainService: KeychainService = KeychainService.shared) {
        self.logger = logger
        self.apiClient = apiClient
        self.keychainService = keychainService
    }
    
    // MARK: - Connection Management
    
    func connectToAdumo(apiKey: String, merchantId: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            // Store credentials securely
            try keychainService.store(apiKey, forKey: "adumo_api_key")
            try keychainService.store(merchantId, forKey: "adumo_merchant_id")
            
            // Test connection
            let merchantInfo = try await fetchMerchantInfo(merchantId: merchantId)
            
            await MainActor.run {
                self.merchantInfo = merchantInfo
                self.isConnected = true
                self.isLoading = false
            }
            
            // Load available payment methods
            try await loadPaymentMethods()
            
            logger.info("Successfully connected to Adumo", metadata: [
                "merchantId": merchantId,
                "merchantName": merchantInfo.businessName
            ])
            
        } catch {
            await MainActor.run {
                self.errorMessage = "Failed to connect to Adumo: \(error.localizedDescription)"
                self.isLoading = false
            }
            throw error
        }
    }
    
    func disconnectFromAdumo() async {
        // Clear stored credentials
        keychainService.delete(forKey: "adumo_api_key")
        keychainService.delete(forKey: "adumo_merchant_id")
        
        await MainActor.run {
            self.isConnected = false
            self.merchantInfo = nil
            self.paymentMethods = []
            self.transactionHistory = []
        }
        
        logger.info("Disconnected from Adumo")
    }
    
    // MARK: - JWT Token Generation
    
    func generateJWTToken(merchantID: String, applicationID: String, amount: String, merchantReference: String, notificationURL: String? = nil) -> String {
        let payload = [
            "iss": "Buffr App",
            "cuid": merchantID,
            "auid": applicationID,
            "amount": amount,
            "mref": merchantReference,
            "jti": generateJTI(),
            "iat": Int(Date().timeIntervalSince1970) - 60,
            "exp": Int(Date().timeIntervalSince1970) + 600
        ]
        
        var finalPayload = payload
        if let notificationURL = notificationURL {
            finalPayload["notificationURL"] = notificationURL
        }
        
        // In a real implementation, you would use a proper JWT library
        // For now, we'll create a simple token structure
        let tokenData = try! JSONSerialization.data(withJSONObject: finalPayload)
        let tokenString = tokenData.base64EncodedString()
        
        logger.info("JWT token generated", metadata: [
            "merchantID": merchantID,
            "amount": amount,
            "merchantReference": merchantReference
        ])
        
        return tokenString
    }
    
    private func generateJTI() -> String {
        let randomBytes = (0..<32).map { _ in UInt8.random(in: 0...255) }
        return Data(randomBytes).base64EncodedString()
    }
    
    // MARK: - Virtual Payment Processing
    
    func createVirtualPaymentRequest(amount: Double, merchantReference: String, applicationID: String, successURL: String, failedURL: String, additionalData: [String: String] = [:]) -> AdumoVirtualPaymentRequest {
        let merchantID = getMerchantID()
        let jwtToken = generateJWTToken(
            merchantID: merchantID,
            applicationID: applicationID,
            amount: String(format: "%.2f", amount),
            merchantReference: merchantReference,
            notificationURL: additionalData["notificationURL"]
        )
        
        return AdumoVirtualPaymentRequest(
            merchantID: merchantID,
            applicationID: applicationID,
            merchantReference: merchantReference,
            amount: amount,
            token: jwtToken,
            redirectSuccessfulURL: successURL,
            redirectFailedURL: failedURL,
            additionalData: additionalData
        )
    }
    
    func processVirtualPayment(_ request: AdumoVirtualPaymentRequest) async throws -> AdumoVirtualPaymentResponse {
        logger.info("Processing Virtual payment via Adumo", metadata: [
            "amount": "\(request.amount)",
            "merchantReference": request.merchantReference,
            "merchantID": request.merchantID
        ])
        
        // Create form data for Virtual payment
        var formData: [String: String] = [
            "MerchantID": request.merchantID,
            "ApplicationID": request.applicationID,
            "MerchantReference": request.merchantReference,
            "Amount": String(format: "%.2f", request.amount),
            "Token": request.token,
            "RedirectSuccessfulURL": request.redirectSuccessfulURL,
            "RedirectFailedURL": request.redirectFailedURL
        ]
        
        // Add additional data
        for (key, value) in request.additionalData {
            formData[key] = value
        }
        
        let response: AdumoVirtualPaymentResponse = try await apiClient.postForm(
            endpoint: "/product/payment/v1/initialisevirtual",
            formData: formData,
            baseURL: isTestMode() ? adumoTestURL : adumoProductionURL
        )
        
        // Log transaction
        await logVirtualTransaction(response)
        
        logger.info("Virtual payment processed", metadata: [
            "result": "\(response.result)",
            "status": response.status,
            "transactionIndex": response.transactionIndex
        ])
        
        return response
    }
    
    func processQRPayment(qrCode: String, amount: Double) async throws -> AdumoPaymentResponse {
        let paymentRequest = AdumoPaymentRequest(
            amount: amount,
            paymentMethod: .qrCode,
            merchantId: merchantInfo?.merchantId ?? "",
            reference: UUID().uuidString,
            description: "QR Code Payment",
            qrCode: qrCode
        )
        
        return try await processPayment(paymentRequest)
    }
    
    func processCardPayment(cardDetails: AdumoCardDetails, amount: Double) async throws -> AdumoPaymentResponse {
        let paymentRequest = AdumoPaymentRequest(
            amount: amount,
            paymentMethod: .card,
            merchantId: merchantInfo?.merchantId ?? "",
            reference: UUID().uuidString,
            description: "Card Payment",
            cardDetails: cardDetails
        )
        
        return try await processPayment(paymentRequest)
    }
    
    func processEWalletPayment(eWalletId: String, amount: Double) async throws -> AdumoPaymentResponse {
        let paymentRequest = AdumoPaymentRequest(
            amount: amount,
            paymentMethod: .eWallet,
            merchantId: merchantInfo?.merchantId ?? "",
            reference: UUID().uuidString,
            description: "eWallet Payment",
            eWalletId: eWalletId
        )
        
        return try await processPayment(paymentRequest)
    }
    
    // MARK: - Transaction Management
    
    func fetchTransactionHistory(limit: Int = 50, offset: Int = 0) async throws -> [AdumoTransaction] {
        let response: AdumoTransactionResponse = try await apiClient.get(
            endpoint: "/api/v1/transactions?limit=\(limit)&offset=\(offset)",
            baseURL: adumoNamibiaURL
        )
        
        await MainActor.run {
            self.transactionHistory = response.transactions
        }
        
        return response.transactions
    }
    
    func getTransactionStatus(transactionId: String) async throws -> AdumoTransactionStatus {
        let status: AdumoTransactionStatus = try await apiClient.get(
            endpoint: "/api/v1/transactions/\(transactionId)/status",
            baseURL: adumoNamibiaURL
        )
        
        return status
    }
    
    func refundTransaction(transactionId: String, amount: Double? = nil, reason: String) async throws -> AdumoRefundResponse {
        let refundRequest = AdumoRefundRequest(
            transactionId: transactionId,
            amount: amount,
            reason: reason
        )
        
        let response: AdumoRefundResponse = try await apiClient.post(
            endpoint: "/api/v1/transactions/\(transactionId)/refund",
            body: refundRequest,
            baseURL: adumoNamibiaURL
        )
        
        logger.info("Transaction refunded", metadata: [
            "transactionId": transactionId,
            "refundAmount": "\(response.refundAmount)",
            "refundId": response.refundId
        ])
        
        return response
    }
    
    // MARK: - Reconciliation
    
    func fetchReconciliationReport(dateRange: DateRange) async throws -> AdumoReconciliationReport {
        let report: AdumoReconciliationReport = try await apiClient.get(
            endpoint: "/api/v1/reconciliation?startDate=\(dateRange.startDate.ISO8601Format())&endDate=\(dateRange.endDate.ISO8601Format())",
            baseURL: adumoNamibiaURL
        )
        
        return report
    }
    
    // MARK: - Helper Methods
    
    private func getMerchantID() -> String {
        // In production, this would come from secure storage
        return isTestMode() ? testMerchantID : (keychainService.retrieve(forKey: "adumo_merchant_id") ?? "")
    }
    
    private func isTestMode() -> Bool {
        // In production, this would be determined by environment settings
        return true // For development
    }
    
    private func fetchMerchantInfo(merchantId: String) async throws -> AdumoMerchantInfo {
        let merchantInfo: AdumoMerchantInfo = try await apiClient.get(
            endpoint: "/api/v1/merchants/\(merchantId)",
            baseURL: adumoNamibiaURL
        )
        
        return merchantInfo
    }
    
    private func loadPaymentMethods() async throws {
        let methods: [AdumoPaymentMethod] = try await apiClient.get(
            endpoint: "/api/v1/payment-methods",
            baseURL: adumoNamibiaURL
        )
        
        await MainActor.run {
            self.paymentMethods = methods
        }
    }
    
    private func logTransaction(_ response: AdumoPaymentResponse) async {
        // Log transaction for audit purposes
        logger.info("Adumo transaction logged", metadata: [
            "transactionId": response.transactionId,
            "amount": "\(response.amount)",
            "status": response.status.rawValue,
            "paymentMethod": response.paymentMethod.rawValue
        ])
    }
    
    private func logVirtualTransaction(_ response: AdumoVirtualPaymentResponse) async {
        // Log Virtual transaction for audit purposes
        logger.info("Adumo Virtual transaction logged", metadata: [
            "transactionIndex": response.transactionIndex,
            "result": "\(response.result)",
            "status": response.status,
            "merchantReference": response.merchantReference
        ])
    }
}

// MARK: - Adumo Models

struct AdumoMerchantInfo: Codable {
    let merchantId: String
    let businessName: String
    let businessType: String
    let contactEmail: String
    let contactPhone: String
    let address: AdumoAddress
    let bankDetails: AdumoBankDetails
    let isActive: Bool
    let createdAt: Date
    let lastUpdated: Date
}

struct AdumoAddress: Codable {
    let street: String
    let city: String
    let postalCode: String
    let country: String
}

struct AdumoBankDetails: Codable {
    let bankName: String
    let accountNumber: String
    let branchCode: String
    let accountHolder: String
}

struct AdumoPaymentMethod: Codable, Identifiable {
    let id: String
    let name: String
    let type: AdumoPaymentMethodType
    let isEnabled: Bool
    let fees: AdumoFeeStructure
    let processingTime: String
}

enum AdumoPaymentMethodType: String, CaseIterable, Codable {
    case card = "card"
    case qrCode = "qr_code"
    case eWallet = "e_wallet"
    case bankTransfer = "bank_transfer"
    case cash = "cash"
    case bnpl = "bnpl"
    
    var displayName: String {
        switch self {
        case .card:
            return "Card Payment"
        case .qrCode:
            return "QR Code"
        case .eWallet:
            return "eWallet"
        case .bankTransfer:
            return "Bank Transfer"
        case .cash:
            return "Cash"
        case .bnpl:
            return "Buy Now Pay Later"
        }
    }
    
    var icon: String {
        switch self {
        case .card:
            return "creditcard"
        case .qrCode:
            return "qrcode"
        case .eWallet:
            return "wallet.pass"
        case .bankTransfer:
            return "building.columns"
        case .cash:
            return "banknote"
        case .bnpl:
            return "calendar.badge.clock"
        }
    }
}

struct AdumoFeeStructure: Codable {
    let percentage: Double
    let fixedAmount: Double
    let minimumFee: Double
    let maximumFee: Double
    let currency: String
}

struct AdumoPaymentRequest: Codable {
    let amount: Double
    let paymentMethod: AdumoPaymentMethodType
    let merchantId: String
    let reference: String
    let description: String
    let cardDetails: AdumoCardDetails?
    let qrCode: String?
    let eWalletId: String?
    let customerInfo: AdumoCustomerInfo?
    
    init(amount: Double, paymentMethod: AdumoPaymentMethodType, merchantId: String, reference: String, description: String, cardDetails: AdumoCardDetails? = nil, qrCode: String? = nil, eWalletId: String? = nil, customerInfo: AdumoCustomerInfo? = nil) {
        self.amount = amount
        self.paymentMethod = paymentMethod
        self.merchantId = merchantId
        self.reference = reference
        self.description = description
        self.cardDetails = cardDetails
        self.qrCode = qrCode
        self.eWalletId = eWalletId
        self.customerInfo = customerInfo
    }
}

struct AdumoCardDetails: Codable {
    let cardNumber: String
    let expiryMonth: Int
    let expiryYear: Int
    let cvv: String
    let cardholderName: String
}

struct AdumoCustomerInfo: Codable {
    let firstName: String
    let lastName: String
    let email: String
    let phone: String?
    let address: AdumoAddress?
}

struct AdumoPaymentResponse: Codable {
    let transactionId: String
    let status: AdumoPaymentStatus
    let amount: Double
    let currency: String
    let paymentMethod: AdumoPaymentMethodType
    let reference: String
    let timestamp: Date
    let fees: AdumoFeeStructure
    let authorizationCode: String?
    let errorMessage: String?
}

enum AdumoPaymentStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
    case refunded = "refunded"
    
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
        case .refunded:
            return "Refunded"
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
        case .refunded:
            return .buffrAccent
        }
    }
}

struct AdumoTransaction: Codable, Identifiable {
    let id: String
    let transactionId: String
    let amount: Double
    let currency: String
    let status: AdumoPaymentStatus
    let paymentMethod: AdumoPaymentMethodType
    let reference: String
    let description: String
    let timestamp: Date
    let fees: AdumoFeeStructure
    let customerInfo: AdumoCustomerInfo?
}

struct AdumoTransactionResponse: Codable {
    let transactions: [AdumoTransaction]
    let totalCount: Int
    let hasMore: Bool
}

struct AdumoTransactionStatus: Codable {
    let transactionId: String
    let status: AdumoPaymentStatus
    let lastUpdated: Date
    let errorMessage: String?
}

struct AdumoRefundRequest: Codable {
    let transactionId: String
    let amount: Double?
    let reason: String
}

struct AdumoRefundResponse: Codable {
    let refundId: String
    let transactionId: String
    let refundAmount: Double
    let status: AdumoPaymentStatus
    let timestamp: Date
    let reason: String
}

struct AdumoReconciliationReport: Codable {
    let reportId: String
    let dateRange: DateRange
    let totalTransactions: Int
    let totalAmount: Double
    let totalFees: Double
    let netAmount: Double
    let currency: String
    let transactions: [AdumoTransaction]
    let summary: AdumoReconciliationSummary
    let generatedAt: Date
}

struct AdumoReconciliationSummary: Codable {
    let completedTransactions: Int
    let failedTransactions: Int
    let pendingTransactions: Int
    let refundedTransactions: Int
    let totalCompletedAmount: Double
    let totalFailedAmount: Double
    let totalRefundedAmount: Double
}

// MARK: - Virtual Payment Models (Based on Adumo Documentation)

struct AdumoVirtualPaymentRequest: Codable {
    let merchantID: String
    let applicationID: String
    let merchantReference: String
    let amount: Double
    let token: String
    let redirectSuccessfulURL: String
    let redirectFailedURL: String
    let additionalData: [String: String]
    
    // Optional fields from Adumo documentation
    let currencyCode: String?
    let orderQty: String?
    let orderRef: String?
    let orderDescription: String?
    let orderAmount: Double?
    let orderShippingCost: Double?
    let orderDiscount: Double?
    let recipient: String?
    let shippingAddress1: String?
    let shippingAddress2: String?
    let shippingAddress3: String?
    let shippingAddress4: String?
    let shippingAddress5: String?
    let itemQty: String?
    let itemRef: String?
    let itemDescr: String?
    let itemAmount: Double?
    let itemShippingCost: Double?
    let itemDiscount: Double?
    let variable: String?
    let uci: String?
    let ipAddress: String?
    let shippingCountryCode: String?
    let countryCode: String?
    
    init(merchantID: String, applicationID: String, merchantReference: String, amount: Double, token: String, redirectSuccessfulURL: String, redirectFailedURL: String, additionalData: [String: String] = [:], currencyCode: String? = "NAD", orderQty: String? = nil, orderRef: String? = nil, orderDescription: String? = nil, orderAmount: Double? = nil, orderShippingCost: Double? = nil, orderDiscount: Double? = nil, recipient: String? = nil, shippingAddress1: String? = nil, shippingAddress2: String? = nil, shippingAddress3: String? = nil, shippingAddress4: String? = nil, shippingAddress5: String? = nil, itemQty: String? = nil, itemRef: String? = nil, itemDescr: String? = nil, itemAmount: Double? = nil, itemShippingCost: Double? = nil, itemDiscount: Double? = nil, variable: String? = nil, uci: String? = nil, ipAddress: String? = nil, shippingCountryCode: String? = nil, countryCode: String? = nil) {
        self.merchantID = merchantID
        self.applicationID = applicationID
        self.merchantReference = merchantReference
        self.amount = amount
        self.token = token
        self.redirectSuccessfulURL = redirectSuccessfulURL
        self.redirectFailedURL = redirectFailedURL
        self.additionalData = additionalData
        self.currencyCode = currencyCode
        self.orderQty = orderQty
        self.orderRef = orderRef
        self.orderDescription = orderDescription
        self.orderAmount = orderAmount
        self.orderShippingCost = orderShippingCost
        self.orderDiscount = orderDiscount
        self.recipient = recipient
        self.shippingAddress1 = shippingAddress1
        self.shippingAddress2 = shippingAddress2
        self.shippingAddress3 = shippingAddress3
        self.shippingAddress4 = shippingAddress4
        self.shippingAddress5 = shippingAddress5
        self.itemQty = itemQty
        self.itemRef = itemRef
        self.itemDescr = itemDescr
        self.itemAmount = itemAmount
        self.itemShippingCost = itemShippingCost
        self.itemDiscount = itemDiscount
        self.variable = variable
        self.uci = uci
        self.ipAddress = ipAddress
        self.shippingCountryCode = shippingCountryCode
        self.countryCode = countryCode
    }
}

struct AdumoVirtualPaymentResponse: Codable {
    let result: Int // 0 = successful, -1 = failed, 1 = successful with warning
    let status: String // APPROVED, DECLINED, USER_CANCELLED
    let merchantReference: String
    let transactionIndex: String
    let errorCode: String?
    let errorSource: String?
    let errorMessage: String?
    let errorDetail: String?
    let bankErrorCode: String?
    let bankErrorMessage: String?
    let threeDSStatus: String?
    let panHashed: String?
    let cardCountry: String?
    let variable1: String?
    let countryCode: String
    let currencyCode: String
    let amount: Double
    let payMethod: String
    let acquirerDateTime: String
    let responseToken: String
    let locale: String?
    let txtPrice: Double?
    let puid: String?
    let uci: String?
    
    var isSuccessful: Bool {
        return result == 0 || result == 1
    }
    
    var isFailed: Bool {
        return result == -1
    }
    
    var hasWarning: Bool {
        return result == 1
    }
}

// MARK: - Test Card Models (Based on Adumo Documentation)

struct AdumoTestCard: Codable, Identifiable {
    let id: String
    let name: String
    let cardNumber: String
    let cardType: String
    let expiryDate: String
    let cvv: String
    let expectedResult: String
    let applicationID: String
    let description: String
    
    static let testCards: [AdumoTestCard] = [
        // 3D Secure Test Cards
        AdumoTestCard(id: "visa_3d_success", name: "Joe Soap", cardNumber: "4000000000001091", cardType: "Visa", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Successful", applicationID: "23ADADC0-DA2D-4DAC-A128-4845A5D71293", description: "Visa 3D Secure Successful"),
        AdumoTestCard(id: "visa_3d_failed", name: "Joe Soap", cardNumber: "4000000000001109", cardType: "Visa", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Failed", applicationID: "23ADADC0-DA2D-4DAC-A128-4845A5D71293", description: "Visa 3D Secure Failed"),
        AdumoTestCard(id: "mastercard_3d_success", name: "Joe Soap", cardNumber: "5200000000001096", cardType: "MasterCard", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Successful", applicationID: "23ADADC0-DA2D-4DAC-A128-4845A5D71293", description: "MasterCard 3D Secure Successful"),
        AdumoTestCard(id: "mastercard_3d_failed", name: "Joe Soap", cardNumber: "5200000000001104", cardType: "MasterCard", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Failed", applicationID: "23ADADC0-DA2D-4DAC-A128-4845A5D71293", description: "MasterCard 3D Secure Failed"),
        
        // Frictionless 3D Secure Test Cards
        AdumoTestCard(id: "visa_frictionless_success", name: "Joe Soap", cardNumber: "4000000000001000", cardType: "Visa", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Successful", applicationID: "23ADADC0-DA2D-4DAC-A128-4845A5D71293", description: "Visa Frictionless 3D Secure Successful"),
        AdumoTestCard(id: "visa_frictionless_failed", name: "Joe Soap", cardNumber: "4000000000001018", cardType: "Visa", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Failed", applicationID: "23ADADC0-DA2D-4DAC-A128-4845A5D71293", description: "Visa Frictionless 3D Secure Failed"),
        AdumoTestCard(id: "mastercard_frictionless_success", name: "Joe Soap", cardNumber: "5200000000001005", cardType: "MasterCard", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Successful", applicationID: "23ADADC0-DA2D-4DAC-A128-4845A5D71293", description: "MasterCard Frictionless 3D Secure Successful"),
        AdumoTestCard(id: "mastercard_frictionless_failed", name: "Joe Soap", cardNumber: "5200000000001013", cardType: "MasterCard", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Failed", applicationID: "23ADADC0-DA2D-4DAC-A128-4845A5D71293", description: "MasterCard Frictionless 3D Secure Failed"),
        
        // Non 3D Secure Test Cards
        AdumoTestCard(id: "visa_non3d_success", name: "Joe Soap", cardNumber: "4111111111111111", cardType: "Visa", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Successful", applicationID: "904A34AF-0CE9-42B1-9C98-B69E6329D154", description: "Visa Non-3D Secure Successful"),
        AdumoTestCard(id: "visa_non3d_declined", name: "Joe Soap", cardNumber: "4242424242424242", cardType: "Visa", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Declined", applicationID: "904A34AF-0CE9-42B1-9C98-B69E6329D154", description: "Visa Non-3D Secure Declined"),
        AdumoTestCard(id: "mastercard_non3d_success", name: "Joe Soap", cardNumber: "5100080000000000", cardType: "MasterCard", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Successful", applicationID: "904A34AF-0CE9-42B1-9C98-B69E6329D154", description: "MasterCard Non-3D Secure Successful"),
        AdumoTestCard(id: "mastercard_non3d_declined", name: "Joe Soap", cardNumber: "5404000000000001", cardType: "MasterCard", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Declined", applicationID: "904A34AF-0CE9-42B1-9C98-B69E6329D154", description: "MasterCard Non-3D Secure Declined"),
        AdumoTestCard(id: "amex_success", name: "Joe Soap", cardNumber: "370000200000000", cardType: "AMEX", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Successful", applicationID: "904A34AF-0CE9-42B1-9C98-B69E6329D154", description: "American Express Successful"),
        AdumoTestCard(id: "amex_declined", name: "Joe Soap", cardNumber: "374200000000004", cardType: "AMEX", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Declined", applicationID: "904A34AF-0CE9-42B1-9C98-B69E6329D154", description: "American Express Declined"),
        AdumoTestCard(id: "diners_success", name: "Joe Soap", cardNumber: "36135005437019", cardType: "Diners", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Successful", applicationID: "904A34AF-0CE9-42B1-9C98-B69E6329D154", description: "Diners Club Successful"),
        AdumoTestCard(id: "diners_declined", name: "Joe Soap", cardNumber: "36135182434011", cardType: "Diners", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Declined", applicationID: "904A34AF-0CE9-42B1-9C98-B69E6329D154", description: "Diners Club Declined"),
        AdumoTestCard(id: "maestro_success", name: "Joe Soap", cardNumber: "5641821111166669", cardType: "Maestro", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Successful", applicationID: "904A34AF-0CE9-42B1-9C98-B69E6329D154", description: "Maestro Successful"),
        AdumoTestCard(id: "maestro_declined", name: "Joe Soap", cardNumber: "6759411100000008", cardType: "Maestro", expiryDate: "Any future date", cvv: "any cvv", expectedResult: "Declined", applicationID: "904A34AF-0CE9-42B1-9C98-B69E6329D154", description: "Maestro Declined")
    ]
}
