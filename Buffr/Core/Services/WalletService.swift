//
//  WalletService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-14.
//  Wallet Service for Buffr with demo mode support
//

import Foundation
import Combine

class WalletService: ObservableObject {
    @Published var wallets: [Wallet] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadDemoWallets()
    }
    
    // MARK: - Demo Data
    private func loadDemoWallets() {
        // Create demo wallets with sample data
        let demoWallet = Wallet()
        demoWallet.id = UUID()
        demoWallet.name = "Main Wallet"
        demoWallet.currency = "NAD"
        demoWallet.balance = 2450.00
        demoWallet.isActive = true
        demoWallet.isDefault = true
        demoWallet.accountNumber = "1234567890"
        demoWallet.bankCode = "BUFFR"
        demoWallet.createdAt = Date()
        demoWallet.updatedAt = Date()
        
        wallets = [demoWallet]
    }
    
    // MARK: - Wallet Operations
    func getWallets() -> AnyPublisher<[Wallet], Error> {
        isLoading = true
        
        return Future<[Wallet], Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self?.isLoading = false
                promise(.success(self?.wallets ?? []))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func createWallet(name: String, currency: String) -> AnyPublisher<Wallet, Error> {
        isLoading = true
        
        return Future<Wallet, Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self?.isLoading = false
                
                let newWallet = Wallet()
                newWallet.id = UUID()
                newWallet.name = name
                newWallet.currency = currency
                newWallet.balance = 0.0
                newWallet.isActive = true
                newWallet.isDefault = false
                newWallet.accountNumber = self?.generateAccountNumber() ?? "0000000000"
                newWallet.bankCode = "BUFFR"
                newWallet.createdAt = Date()
                newWallet.updatedAt = Date()
                
                self?.wallets.append(newWallet)
                promise(.success(newWallet))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func getWalletBalance(walletId: UUID) -> AnyPublisher<Double, Error> {
        return Future<Double, Error> { [weak self] promise in
            if let wallet = self?.wallets.first(where: { $0.id == walletId }) {
                promise(.success(wallet.balance))
            } else {
                promise(.failure(WalletError.walletNotFound))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func updateWalletBalance(walletId: UUID, newBalance: Double) -> AnyPublisher<Bool, Error> {
        return Future<Bool, Error> { [weak self] promise in
            if let index = self?.wallets.firstIndex(where: { $0.id == walletId }) {
                self?.wallets[index].balance = newBalance
                self?.wallets[index].updatedAt = Date()
                promise(.success(true))
            } else {
                promise(.failure(WalletError.walletNotFound))
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Helper Methods
    private func generateAccountNumber() -> String {
        return String(Int.random(in: 1000000000...9999999999))
    }
}

// MARK: - Wallet Error
enum WalletError: Error, LocalizedError {
    case walletNotFound
    case insufficientFunds
    case invalidAmount
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .walletNotFound:
            return "Wallet not found"
        case .insufficientFunds:
            return "Insufficient funds"
        case .invalidAmount:
            return "Invalid amount"
        case .networkError:
            return "Network error occurred"
        }
    }
}
