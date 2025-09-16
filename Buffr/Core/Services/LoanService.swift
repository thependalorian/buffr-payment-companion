//
//  LoanService.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import Combine

// MARK: - Loan Service
class LoanService: ObservableObject {
    @Published var loans: [Loan] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiClient: APIClient
    private let logger: BuffrLogger
    
    init(apiClient: APIClient, logger: BuffrLogger) {
        self.apiClient = apiClient
        self.logger = logger
    }
    
    // MARK: - Loan Management
    
    func fetchLoans() async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedLoans = try await apiClient.fetchLoans()
            await MainActor.run {
                self.loans = fetchedLoans
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    func applyForLoan(_ loanApplication: LoanApplication) async throws -> Loan {
        isLoading = true
        errorMessage = nil
        
        do {
            let newLoan = try await apiClient.submitLoanApplication(loanApplication)
            await MainActor.run {
                self.loans.append(newLoan)
                self.isLoading = false
            }
            return newLoan
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    func makePayment(loanId: String, amount: Double) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            try await apiClient.makeLoanPayment(loanId: loanId, amount: amount)
            // Refresh loans after payment
            try await fetchLoans()
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            throw error
        }
    }
    
    // MARK: - Loan Calculations
    
    func calculateLoanPayment(principal: Double, interestRate: Double, termMonths: Int) -> LoanCalculation {
        let monthlyRate = interestRate / 100 / 12
        let monthlyPayment = principal * (monthlyRate * pow(1 + monthlyRate, Double(termMonths))) / (pow(1 + monthlyRate, Double(termMonths)) - 1)
        let totalPayment = monthlyPayment * Double(termMonths)
        let totalInterest = totalPayment - principal
        
        return LoanCalculation(
            principal: principal,
            monthlyPayment: monthlyPayment,
            totalPayment: totalPayment,
            totalInterest: totalInterest,
            termMonths: termMonths,
            interestRate: interestRate
        )
    }
}

// MARK: - Models

struct LoanApplication: Codable {
    let amount: Double
    let purpose: String
    let termMonths: Int
    let monthlyIncome: Double
    let employmentStatus: String
    let collateral: String?
}

struct LoanCalculation: Codable {
    let principal: Double
    let monthlyPayment: Double
    let totalPayment: Double
    let totalInterest: Double
    let termMonths: Int
    let interestRate: Double
}

// MARK: - API Client Protocol

protocol APIClient {
    func fetchLoans() async throws -> [Loan]
    func submitLoanApplication(_ application: LoanApplication) async throws -> Loan
    func makeLoanPayment(loanId: String, amount: Double) async throws
}
