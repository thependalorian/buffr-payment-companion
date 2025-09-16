//
//  PaymentService.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import CoreData
import Combine
import AVFoundation

// MARK: - Payment Service
class PaymentService: ObservableObject {
    @Published var isProcessing = false
    @Published var errorMessage: String?
    @Published var qrCodeData: String?
    @Published var scannedQRData: String?
    
    private let context: NSManagedObjectContext
    private let apiClient = APIClient()
    private var cancellables = Set<AnyCancellable>()
    
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
    }
    
    // MARK: - QR Code Generation
    
    /// Generate QR code for receiving money
    func generateReceiveQRCode(for wallet: Wallet, amount: Decimal? = nil, description: String? = nil) async throws -> String {
        let qrData = ReceiveQRData(
            walletId: wallet.id?.uuidString ?? "",
            currency: wallet.currency ?? "NAD",
            amount: amount,
            description: description,
            timestamp: Date()
        )
        
        let jsonData = try JSONEncoder().encode(qrData)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? ""
        
        // Generate QR code image data (this would typically use a QR code library)
        qrCodeData = jsonString
        
        return jsonString
    }
    
    /// Generate QR code for payment request
    func generatePaymentRequestQRCode(amount: Decimal, currency: String, description: String?) async throws -> String {
        let qrData = PaymentRequestQRData(
            amount: amount,
            currency: currency,
            description: description,
            timestamp: Date()
        )
        
        let jsonData = try JSONEncoder().encode(qrData)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? ""
        
        qrCodeData = jsonString
        
        return jsonString
    }
    
    // MARK: - QR Code Scanning
    
    /// Process scanned QR code
    func processScannedQRCode(_ qrData: String) async throws -> QRCodeResult {
        guard let data = qrData.data(using: .utf8) else {
            throw PaymentError.invalidQRCode
        }
        
        // Try to decode as receive QR data
        if let receiveData = try? JSONDecoder().decode(ReceiveQRData.self, from: data) {
            return .receive(receiveData)
        }
        
        // Try to decode as payment request QR data
        if let paymentRequestData = try? JSONDecoder().decode(PaymentRequestQRData.self, from: data) {
            return .paymentRequest(paymentRequestData)
        }
        
        // Try to decode as generic payment QR data
        if let paymentData = try? JSONDecoder().decode(PaymentQRData.self, from: data) {
            return .payment(paymentData)
        }
        
        throw PaymentError.invalidQRCode
    }
    
    // MARK: - Payment Processing
    
    /// Process payment from QR code
    func processQRPayment(from wallet: Wallet, qrData: String) async throws -> Transaction {
        let qrResult = try await processScannedQRCode(qrData)
        
        switch qrResult {
        case .receive(let receiveData):
            // This is a receive QR code, not a payment
            throw PaymentError.invalidQRCodeType
            
        case .paymentRequest(let paymentRequestData):
            return try await processPaymentRequest(
                from: wallet,
                amount: paymentRequestData.amount,
                currency: paymentRequestData.currency,
                description: paymentRequestData.description
            )
            
        case .payment(let paymentData):
            return try await processPayment(
                from: wallet,
                to: paymentData.recipientId,
                amount: paymentData.amount,
                currency: paymentData.currency,
                description: paymentData.description
            )
        }
    }
    
    /// Process payment request
    private func processPaymentRequest(from wallet: Wallet, amount: Decimal, currency: String, description: String?) async throws -> Transaction {
        guard wallet.balance >= amount else {
            throw PaymentError.insufficientFunds
        }
        
        // Create transaction
        let transaction = Transaction(context: context)
        transaction.id = UUID()
        transaction.amount = amount
        transaction.currency = currency
        transaction.type = "payment"
        transaction.status = "pending"
        transaction.description = description
        transaction.createdAt = Date()
        transaction.updatedAt = Date()
        transaction.wallet = wallet
        
        try context.save()
        
        // Process with backend
        try await processTransactionWithBackend(transaction)
        
        return transaction
    }
    
    /// Process payment to specific recipient
    private func processPayment(from wallet: Wallet, to recipientId: String, amount: Decimal, currency: String, description: String?) async throws -> Transaction {
        guard wallet.balance >= amount else {
            throw PaymentError.insufficientFunds
        }
        
        // Create transaction
        let transaction = Transaction(context: context)
        transaction.id = UUID()
        transaction.amount = amount
        transaction.currency = currency
        transaction.type = "send"
        transaction.status = "pending"
        transaction.description = description
        transaction.recipientName = recipientId
        transaction.createdAt = Date()
        transaction.updatedAt = Date()
        transaction.wallet = wallet
        
        try context.save()
        
        // Process with backend
        try await processTransactionWithBackend(transaction)
        
        return transaction
    }
    
    /// Process transaction with backend
    private func processTransactionWithBackend(_ transaction: Transaction) async throws {
        let request = TransactionRequest(
            amount: transaction.amount,
            currency: transaction.currency ?? "NAD",
            type: transaction.type ?? "send",
            description: transaction.description,
            recipientName: transaction.recipientName
        )
        
        do {
            let response = try await apiClient.processTransaction(request)
            
            // Update transaction with backend response
            transaction.status = response.status
            transaction.reference = response.reference
            transaction.fineractTransactionId = response.fineractTransactionId
            transaction.processedAt = Date()
            transaction.updatedAt = Date()
            
            // Update wallet balance
            if let wallet = transaction.wallet {
                if transaction.type == "send" || transaction.type == "payment" {
                    wallet.balance -= transaction.amount
                } else if transaction.type == "receive" {
                    wallet.balance += transaction.amount
                }
                wallet.updatedAt = Date()
            }
            
            try context.save()
            
        } catch {
            // Mark transaction as failed
            transaction.status = "failed"
            transaction.updatedAt = Date()
            try context.save()
            throw error
        }
    }
    
    // MARK: - USSD Integration
    
    /// Generate USSD code for payment
    func generateUSSDCode(for transaction: Transaction) -> String {
        let amount = transaction.amount
        let reference = transaction.reference ?? transaction.id?.uuidString ?? ""
        
        // USSD format: *123*amount*reference#
        return "*123*\(amount)*\(reference)#"
    }
    
    /// Process USSD payment
    func processUSSDPayment(ussdCode: String) async throws -> Transaction {
        // Parse USSD code
        let components = ussdCode.replacingOccurrences(of: "*", with: "").replacingOccurrences(of: "#", with: "").components(separatedBy: "*")
        
        guard components.count >= 3,
              let amount = Decimal(string: components[1]),
              let reference = components.last else {
            throw PaymentError.invalidUSSDCode
        }
        
        // Find transaction by reference
        let request: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        request.predicate = NSPredicate(format: "reference == %@ OR id == %@", reference, reference)
        request.fetchLimit = 1
        
        guard let transaction = try context.fetch(request).first else {
            throw PaymentError.transactionNotFound
        }
        
        // Process USSD payment
        try await processUSSDTransaction(transaction, ussdCode: ussdCode)
        
        return transaction
    }
    
    /// Process USSD transaction
    private func processUSSDTransaction(_ transaction: Transaction, ussdCode: String) async throws {
        let request = USSDTransactionRequest(
            transactionId: transaction.id?.uuidString ?? "",
            ussdCode: ussdCode
        )
        
        do {
            let response = try await apiClient.processUSSDTransaction(request)
            
            // Update transaction
            transaction.status = response.status
            transaction.processedAt = Date()
            transaction.updatedAt = Date()
            
            // Update wallet balance
            if let wallet = transaction.wallet {
                if transaction.type == "send" || transaction.type == "payment" {
                    wallet.balance -= transaction.amount
                } else if transaction.type == "receive" {
                    wallet.balance += transaction.amount
                }
                wallet.updatedAt = Date()
            }
            
            try context.save()
            
        } catch {
            transaction.status = "failed"
            transaction.updatedAt = Date()
            try context.save()
            throw error
        }
    }
    
    // MARK: - Utility Methods
    
    /// Validate payment amount
    func validatePaymentAmount(_ amount: Decimal, for wallet: Wallet) -> Bool {
        return amount > 0 && wallet.balance >= amount
    }
    
    /// Calculate transaction fee
    func calculateTransactionFee(amount: Decimal, type: String) -> Decimal {
        // Free transactions for now
        return 0
    }
    
    /// Get payment methods
    func getAvailablePaymentMethods() -> [PaymentMethod] {
        return [
            PaymentMethod(id: "qr", name: "QR Code", icon: "qrcode", isAvailable: true),
            PaymentMethod(id: "ussd", name: "USSD", icon: "phone", isAvailable: true),
            PaymentMethod(id: "bank_transfer", name: "Bank Transfer", icon: "building.columns", isAvailable: true),
            PaymentMethod(id: "card", name: "Card Payment", icon: "creditcard", isAvailable: false)
        ]
    }
}

// MARK: - QR Code Data Models
struct ReceiveQRData: Codable {
    let walletId: String
    let currency: String
    let amount: Decimal?
    let description: String?
    let timestamp: Date
}

struct PaymentRequestQRData: Codable {
    let amount: Decimal
    let currency: String
    let description: String?
    let timestamp: Date
}

struct PaymentQRData: Codable {
    let recipientId: String
    let amount: Decimal
    let currency: String
    let description: String?
    let timestamp: Date
}

// MARK: - QR Code Result
enum QRCodeResult {
    case receive(ReceiveQRData)
    case paymentRequest(PaymentRequestQRData)
    case payment(PaymentQRData)
}

// MARK: - Payment Method
struct PaymentMethod {
    let id: String
    let name: String
    let icon: String
    let isAvailable: Bool
}

// MARK: - USSD Models
struct USSDTransactionRequest: Codable {
    let transactionId: String
    let ussdCode: String
}

struct USSDTransactionResponse: Codable {
    let status: String
    let reference: String
    let processedAt: Date
}

// MARK: - Payment Errors
enum PaymentError: LocalizedError {
    case insufficientFunds
    case invalidQRCode
    case invalidQRCodeType
    case invalidUSSDCode
    case transactionNotFound
    case processingFailed
    
    var errorDescription: String? {
        switch self {
        case .insufficientFunds:
            return "Insufficient funds in wallet"
        case .invalidQRCode:
            return "Invalid QR code format"
        case .invalidQRCodeType:
            return "Invalid QR code type for this operation"
        case .invalidUSSDCode:
            return "Invalid USSD code format"
        case .transactionNotFound:
            return "Transaction not found"
        case .processingFailed:
            return "Payment processing failed"
        }
    }
}

// MARK: - APIClient Extensions
extension APIClient {
    
    /// Process USSD transaction
    func processUSSDTransaction(_ request: USSDTransactionRequest) async throws -> USSDTransactionResponse {
        let endpoint = APIEndpoint.processUSSDTransaction
        return try await performRequest(endpoint: endpoint, method: .POST, body: request, responseType: USSDTransactionResponse.self)
    }
}

// MARK: - API Endpoints
extension APIEndpoint {
    static let processUSSDTransaction = APIEndpoint(path: "/payments/ussd")
}
