//
//  BuffrBankAccountService.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import SwiftUI

// MARK: - Buffr Bank Account Service
class BuffrBankAccountService: ObservableObject {
    @Published var bankAccount: BuffrBankAccount
    @Published var isAccountVerified: Bool = false
    @Published var accountBalance: Double = 0.0
    @Published var recentTransactions: [BankTransaction] = []
    
    init() {
        self.bankAccount = BuffrBankAccount.defaultAccount
        loadAccountDetails()
    }
    
    // MARK: - Account Management
    
    func loadAccountDetails() {
        // Load from secure storage or API
        bankAccount = BuffrBankAccount.defaultAccount
        isAccountVerified = true
        accountBalance = 1250000.0 // N$1.25M example balance
        loadRecentTransactions()
    }
    
    func verifyAccount() async throws {
        // Verify account with Bank Windhoek
        try await Task.sleep(nanoseconds: 1_000_000_000) // Simulate API call
        isAccountVerified = true
    }
    
    func updateAccountBalance() async throws {
        // Fetch latest balance from Bank Windhoek API
        try await Task.sleep(nanoseconds: 500_000_000) // Simulate API call
        accountBalance = Double.random(in: 1000000...2000000) // Mock balance update
    }
    
    private func loadRecentTransactions() {
        recentTransactions = [
            BankTransaction(
                id: UUID(),
                date: Date().addingTimeInterval(-86400),
                description: "Adumo Payment Processing",
                amount: 45000.0,
                type: .credit,
                reference: "ADU-2025-001"
            ),
            BankTransaction(
                id: UUID(),
                date: Date().addingTimeInterval(-172800),
                description: "RealPay Loan Settlement",
                amount: 125000.0,
                type: .credit,
                reference: "RP-2025-002"
            ),
            BankTransaction(
                id: UUID(),
                date: Date().addingTimeInterval(-259200),
                description: "Operating Expenses",
                amount: -25000.0,
                type: .debit,
                reference: "OPEX-2025-003"
            )
        ]
    }
    
    // MARK: - Transaction Processing
    
    func processIncomingPayment(amount: Double, reference: String, description: String) async throws {
        let transaction = BankTransaction(
            id: UUID(),
            date: Date(),
            description: description,
            amount: amount,
            type: .credit,
            reference: reference
        )
        
        accountBalance += amount
        recentTransactions.insert(transaction, at: 0)
        
        // Keep only last 50 transactions
        if recentTransactions.count > 50 {
            recentTransactions = Array(recentTransactions.prefix(50))
        }
    }
    
    func processOutgoingPayment(amount: Double, reference: String, description: String) async throws {
        guard accountBalance >= amount else {
            throw BankAccountError.insufficientFunds
        }
        
        let transaction = BankTransaction(
            id: UUID(),
            date: Date(),
            description: description,
            amount: -amount,
            type: .debit,
            reference: reference
        )
        
        accountBalance -= amount
        recentTransactions.insert(transaction, at: 0)
        
        // Keep only last 50 transactions
        if recentTransactions.count > 50 {
            recentTransactions = Array(recentTransactions.prefix(50))
        }
    }
    
    // MARK: - Account Information
    
    func getAccountSummary() -> AccountSummary {
        return AccountSummary(
            accountNumber: bankAccount.accountNumber,
            accountName: bankAccount.accountName,
            bankName: bankAccount.bankName,
            branchCode: bankAccount.branchCode,
            swiftCode: bankAccount.swiftCode,
            balance: accountBalance,
            isVerified: isAccountVerified
        )
    }
    
    func getAccountForDisplay() -> String {
        return "\(bankAccount.accountNumber) - \(bankAccount.accountName)"
    }
    
    func getFormattedBalance() -> String {
        return String(format: "N$ %.2f", accountBalance)
    }
}

// MARK: - Buffr Bank Account Model
struct BuffrBankAccount: Codable {
    let accountNumber: String
    let accountName: String
    let bankName: String
    let branchCode: String
    let swiftCode: String
    let accountType: String
    let branchName: String
    let branchAddress: String
    
    static let defaultAccount = BuffrBankAccount(
        accountNumber: "8050377860",
        accountName: "BUFFR FINANCIAL SERVICES CC",
        bankName: "Bank Windhoek",
        branchCode: "485-673",
        swiftCode: "BWLINANX",
        accountType: "CHK",
        branchName: "Ongwediva",
        branchAddress: "Ongwediva, Namibia"
    )
}

// MARK: - Bank Transaction Model
struct BankTransaction: Identifiable, Codable {
    let id: UUID
    let date: Date
    let description: String
    let amount: Double
    let type: TransactionType
    let reference: String
    
    enum TransactionType: String, Codable, CaseIterable {
        case credit = "credit"
        case debit = "debit"
    }
    
    var formattedAmount: String {
        let sign = type == .credit ? "+" : "-"
        return "\(sign)N$ \(abs(amount), specifier: "%.2f")"
    }
    
    var isCredit: Bool {
        return type == .credit
    }
}

// MARK: - Account Summary Model
struct AccountSummary {
    let accountNumber: String
    let accountName: String
    let bankName: String
    let branchCode: String
    let swiftCode: String
    let balance: Double
    let isVerified: Bool
    
    var formattedBalance: String {
        return String(format: "N$ %.2f", balance)
    }
}

// MARK: - Bank Account Error
enum BankAccountError: LocalizedError {
    case insufficientFunds
    case accountNotVerified
    case invalidAccount
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .insufficientFunds:
            return "Insufficient funds in account"
        case .accountNotVerified:
            return "Account not verified"
        case .invalidAccount:
            return "Invalid account details"
        case .networkError:
            return "Network error occurred"
        }
    }
}

// MARK: - Bank Account View
struct BuffrBankAccountView: View {
    @StateObject private var bankService = BuffrBankAccountService()
    @State private var showingTransactionDetails = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: .buffrSpacingL) {
                    // Account Header
                    accountHeaderSection
                    
                    // Balance Card
                    balanceCard
                    
                    // Account Details
                    accountDetailsSection
                    
                    // Recent Transactions
                    recentTransactionsSection
                }
                .padding(.buffrSpacingM)
            }
            .background(Color.buffrBackground)
            .navigationTitle("Buffr Bank Account")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                Task {
                    try? await bankService.updateAccountBalance()
                }
            }
        }
    }
    
    private var accountHeaderSection: some View {
        VStack(spacing: .buffrSpacingM) {
            HStack {
                Image(systemName: "building.columns.fill")
                    .font(.title)
                    .foregroundColor(.buffrPrimary)
                
                VStack(alignment: .leading, spacing: .buffrSpacingXS) {
                    Text("Buffr Financial Services CC")
                        .font(.buffrHeadline)
                        .foregroundColor(.buffrText)
                    
                    Text("Bank Windhoek")
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextSecondary)
                }
                
                Spacer()
                
                if bankService.isAccountVerified {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.buffrSuccess)
                        .font(.title2)
                }
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
    
    private var balanceCard: some View {
        VStack(spacing: .buffrSpacingM) {
            Text("Account Balance")
                .font(.buffrSubheadline)
                .foregroundColor(.buffrTextSecondary)
            
            Text(bankService.getFormattedBalance())
                .font(.buffrLargeTitle)
                .foregroundColor(.buffrText)
                .fontWeight(.bold)
            
            HStack {
                Image(systemName: "arrow.up.right")
                    .foregroundColor(.buffrSuccess)
                Text("Active")
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrSuccess)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.buffrSpacingL)
        .background(
            LinearGradient(
                colors: [Color.buffrPrimary.opacity(0.1), Color.buffrSecondary.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.buffrPrimary.opacity(0.2), lineWidth: 1)
        )
    }
    
    private var accountDetailsSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            Text("Account Details")
                .font(.buffrHeadline)
                .foregroundColor(.buffrText)
            
            VStack(spacing: .buffrSpacingS) {
                DetailRow(title: "Account Number", value: bankService.bankAccount.accountNumber)
                DetailRow(title: "Account Name", value: bankService.bankAccount.accountName)
                DetailRow(title: "Bank", value: bankService.bankAccount.bankName)
                DetailRow(title: "Branch Code", value: bankService.bankAccount.branchCode)
                DetailRow(title: "SWIFT Code", value: bankService.bankAccount.swiftCode)
                DetailRow(title: "Branch", value: bankService.bankAccount.branchName)
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
    }
    
    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingM) {
            HStack {
                Text("Recent Transactions")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                
                Spacer()
                
                Button("View All") {
                    showingTransactionDetails = true
                }
                .font(.buffrCaption1)
                .foregroundColor(.buffrPrimary)
            }
            
            VStack(spacing: .buffrSpacingS) {
                ForEach(bankService.recentTransactions.prefix(5)) { transaction in
                    TransactionRow(transaction: transaction)
                }
            }
        }
        .padding(.buffrSpacingL)
        .background(Color.buffrSurface)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 2)
        .sheet(isPresented: $showingTransactionDetails) {
            TransactionDetailsView(transactions: bankService.recentTransactions)
        }
    }
}

// MARK: - Supporting Views
struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.buffrBody)
                .foregroundColor(.buffrTextSecondary)
            
            Spacer()
            
            Text(value)
                .font(.buffrBody)
                .foregroundColor(.buffrText)
                .fontWeight(.medium)
        }
    }
}

struct TransactionRow: View {
    let transaction: BankTransaction
    
    var body: some View {
        HStack(spacing: .buffrSpacingM) {
            Image(systemName: transaction.isCredit ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                .foregroundColor(transaction.isCredit ? .buffrSuccess : .buffrError)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.description)
                    .font(.buffrBody)
                    .foregroundColor(.buffrText)
                
                Text(transaction.date, style: .date)
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrTextSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(transaction.formattedAmount)
                    .font(.buffrBody)
                    .foregroundColor(transaction.isCredit ? .buffrSuccess : .buffrError)
                    .fontWeight(.medium)
                
                Text(transaction.reference)
                    .font(.buffrCaption1)
                    .foregroundColor(.buffrTextSecondary)
            }
        }
        .padding(.buffrSpacingS)
        .background(Color.buffrBackground)
        .cornerRadius(8)
    }
}

struct TransactionDetailsView: View {
    let transactions: [BankTransaction]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List(transactions) { transaction in
                TransactionRow(transaction: transaction)
            }
            .navigationTitle("All Transactions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Preview
struct BuffrBankAccountView_Previews: PreviewProvider {
    static var previews: some View {
        BuffrBankAccountView()
    }
}
