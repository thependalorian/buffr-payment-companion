//
//  WalletService.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import CoreData
import Combine

// MARK: - Wallet Service
class WalletService: ObservableObject {
    @Published var wallets: [Wallet] = []
    @Published var recentTransactions: [Transaction] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let context: NSManagedObjectContext
    private let apiClient = APIClient()
    private var cancellables = Set<AnyCancellable>()
    
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
    }
    
    // MARK: - Wallet Management
    
    /// Load all wallets for the current user
    func loadWallets() {
        isLoading = true
        
        let request: NSFetchRequest<Wallet> = Wallet.fetchRequest()
        request.predicate = NSPredicate(format: "isActive == YES")
        request.sortDescriptors = [
            NSSortDescriptor(key: "isDefault", ascending: false),
            NSSortDescriptor(key: "createdAt", ascending: true)
        ]
        
        do {
            wallets = try context.fetch(request)
            loadRecentTransactions()
        } catch {
            errorMessage = "Failed to load wallets: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    /// Create a new wallet
    func createWallet(name: String, currency: String, isDefault: Bool = false) async throws -> Wallet {
        let wallet = Wallet(context: context)
        wallet.id = UUID()
        wallet.name = name
        wallet.currency = currency
        wallet.balance = 0.0
        wallet.isDefault = isDefault
        wallet.isActive = true
        wallet.createdAt = Date()
        wallet.updatedAt = Date()
        
        // If this is set as default, unset other default wallets
        if isDefault {
            try await setDefaultWallet(wallet)
        }
        
        try context.save()
        
        // Sync with backend
        try await syncWalletWithBackend(wallet)
        
        await MainActor.run {
            loadWallets()
        }
        
        return wallet
    }
    
    /// Update wallet information
    func updateWallet(_ wallet: Wallet, name: String? = nil, isDefault: Bool? = nil) async throws {
        if let name = name {
            wallet.name = name
        }
        
        if let isDefault = isDefault, isDefault {
            try await setDefaultWallet(wallet)
        }
        
        wallet.updatedAt = Date()
        try context.save()
        
        // Sync with backend
        try await syncWalletWithBackend(wallet)
        
        await MainActor.run {
            loadWallets()
        }
    }
    
    /// Delete a wallet
    func deleteWallet(_ wallet: Wallet) async throws {
        guard wallet.balance == 0 else {
            throw WalletError.cannotDeleteWalletWithBalance
        }
        
        wallet.isActive = false
        wallet.updatedAt = Date()
        
        try context.save()
        
        // Sync with backend
        try await syncWalletWithBackend(wallet)
        
        await MainActor.run {
            loadWallets()
        }
    }
    
    /// Set a wallet as default
    private func setDefaultWallet(_ wallet: Wallet) async throws {
        // Unset all other default wallets
        let request: NSFetchRequest<Wallet> = Wallet.fetchRequest()
        request.predicate = NSPredicate(format: "isDefault == YES")
        
        let defaultWallets = try context.fetch(request)
        for defaultWallet in defaultWallets {
            defaultWallet.isDefault = false
        }
        
        // Set the new default wallet
        wallet.isDefault = true
    }
    
    // MARK: - Transaction Management
    
    /// Load recent transactions
    func loadRecentTransactions() {
        let request: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        request.predicate = NSPredicate(format: "status == %@", "completed")
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        request.fetchLimit = 20
        
        do {
            recentTransactions = try context.fetch(request)
        } catch {
            errorMessage = "Failed to load transactions: \(error.localizedDescription)"
        }
    }
    
    /// Send money to another user
    func sendMoney(from wallet: Wallet, to recipient: String, amount: Decimal, description: String?) async throws -> Transaction {
        guard wallet.balance >= amount else {
            throw WalletError.insufficientFunds
        }
        
        // Create transaction
        let transaction = Transaction(context: context)
        transaction.id = UUID()
        transaction.amount = amount
        transaction.currency = wallet.currency
        transaction.type = "send"
        transaction.status = "pending"
        transaction.description = description
        transaction.recipientName = recipient
        transaction.createdAt = Date()
        transaction.updatedAt = Date()
        transaction.wallet = wallet
        
        try context.save()
        
        // Process transaction with backend
        try await processTransaction(transaction)
        
        await MainActor.run {
            loadWallets()
            loadRecentTransactions()
        }
        
        return transaction
    }
    
    /// Receive money from another user
    func receiveMoney(to wallet: Wallet, from sender: String, amount: Decimal, description: String?) async throws -> Transaction {
        // Create transaction
        let transaction = Transaction(context: context)
        transaction.id = UUID()
        transaction.amount = amount
        transaction.currency = wallet.currency
        transaction.type = "receive"
        transaction.status = "pending"
        transaction.description = description
        transaction.recipientName = sender
        transaction.createdAt = Date()
        transaction.updatedAt = Date()
        transaction.wallet = wallet
        
        try context.save()
        
        // Process transaction with backend
        try await processTransaction(transaction)
        
        await MainActor.run {
            loadWallets()
            loadRecentTransactions()
        }
        
        return transaction
    }
    
    /// Process a transaction with the backend
    private func processTransaction(_ transaction: Transaction) async throws {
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
                if transaction.type == "send" {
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
    
    // MARK: - Backend Synchronization
    
    /// Sync wallet with backend
    private func syncWalletWithBackend(_ wallet: Wallet) async throws {
        let request = WalletRequest(
            name: wallet.name ?? "Wallet",
            currency: wallet.currency ?? "NAD",
            isDefault: wallet.isDefault
        )
        
        do {
            let response = try await apiClient.syncWallet(request)
            
            // Update wallet with backend response
            wallet.fineractAccountId = response.fineractAccountId
            wallet.updatedAt = Date()
            
            try context.save()
            
        } catch {
            // Handle sync error
            print("Failed to sync wallet with backend: \(error)")
        }
    }
    
    /// Sync all wallets with backend
    func syncWalletsWithBackend() async throws {
        for wallet in wallets {
            try await syncWalletWithBackend(wallet)
        }
    }
    
    // MARK: - Utility Methods
    
    /// Get wallet by ID
    func getWallet(by id: UUID) -> Wallet? {
        return wallets.first { $0.id == id }
    }
    
    /// Get default wallet
    func getDefaultWallet() -> Wallet? {
        return wallets.first { $0.isDefault }
    }
    
    /// Get total balance across all wallets
    func getTotalBalance() -> Decimal {
        return wallets.reduce(0) { $0 + ($1.balance ?? 0) }
    }
    
    /// Get total balance for a specific currency
    func getTotalBalance(for currency: String) -> Decimal {
        return wallets
            .filter { $0.currency == currency }
            .reduce(0) { $0 + ($1.balance ?? 0) }
    }
    
    /// Check if user has sufficient funds
    func hasSufficientFunds(amount: Decimal, currency: String) -> Bool {
        return getTotalBalance(for: currency) >= amount
    }
}

// MARK: - Wallet Models
struct WalletRequest: Codable {
    let name: String
    let currency: String
    let isDefault: Bool
}

struct WalletResponse: Codable {
    let id: String
    let fineractAccountId: Int64
    let name: String
    let currency: String
    let balance: Decimal
    let isDefault: Bool
}

struct TransactionRequest: Codable {
    let amount: Decimal
    let currency: String
    let type: String
    let description: String?
    let recipientName: String?
}

struct TransactionResponse: Codable {
    let id: String
    let status: String
    let reference: String
    let fineractTransactionId: Int64
    let processedAt: Date
}

// MARK: - Wallet Errors
enum WalletError: LocalizedError {
    case insufficientFunds
    case cannotDeleteWalletWithBalance
    case walletNotFound
    case invalidCurrency
    case transactionFailed
    
    var errorDescription: String? {
        switch self {
        case .insufficientFunds:
            return "Insufficient funds in wallet"
        case .cannotDeleteWalletWithBalance:
            return "Cannot delete wallet with remaining balance"
        case .walletNotFound:
            return "Wallet not found"
        case .invalidCurrency:
            return "Invalid currency"
        case .transactionFailed:
            return "Transaction failed to process"
        }
    }
}

// MARK: - APIClient Extensions
extension APIClient {
    
    /// Sync wallet with backend
    func syncWallet(_ request: WalletRequest) async throws -> WalletResponse {
        let endpoint = APIEndpoint.syncWallet
        return try await performRequest(endpoint: endpoint, method: .POST, body: request, responseType: WalletResponse.self)
    }
    
    /// Process transaction
    func processTransaction(_ request: TransactionRequest) async throws -> TransactionResponse {
        let endpoint = APIEndpoint.processTransaction
        return try await performRequest(endpoint: endpoint, method: .POST, body: request, responseType: TransactionResponse.self)
    }
}

// MARK: - API Endpoints
extension APIEndpoint {
    static let syncWallet = APIEndpoint(path: "/wallets/sync")
    static let processTransaction = APIEndpoint(path: "/transactions/process")
}
