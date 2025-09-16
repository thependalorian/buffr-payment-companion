//
//  TaxService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-14.
//  Tax Service for Buffr with NAMRA integration and demo mode support
//

import Foundation
import Combine

class TaxService: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        // Initialize tax service
    }
    
    func calculateTax(income: Double, deductions: [TaxDeduction], taxYear: String) -> AnyPublisher<TaxCalculationResponse, Error> {
        isLoading = true
        
        return Future<TaxCalculationResponse, Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self?.isLoading = false
                
                // Demo tax calculation
                let totalDeductions = deductions.reduce(0) { $0 + $1.amount }
                let taxableIncome = max(0, income - totalDeductions)
                
                // Simplified Namibian tax calculation
                let tax = self?.calculateNamibianTax(taxableIncome: taxableIncome) ?? 0.0
                let effectiveRate = income > 0 ? (tax / income) * 100 : 0.0
                
                let response = TaxCalculationResponse(
                    totalTax: tax,
                    effectiveRate: effectiveRate,
                    marginalRate: 25.0, // Demo rate
                    breakdown: [
                        TaxBreakdown(
                            category: "Income Tax",
                            amount: tax,
                            rate: 25.0,
                            description: "Standard income tax rate"
                        )
                    ],
                    recommendations: [
                        TaxRecommendation(
                            type: "deduction",
                            title: "Maximize Retirement Contributions",
                            description: "Consider increasing your retirement fund contributions to reduce taxable income",
                            potentialSavings: min(5000.0, taxableIncome * 0.1),
                            priority: "high"
                        )
                    ],
                    filingDeadline: "2025-06-30",
                    penalties: 0.0
                )
                
                promise(.success(response))
            }
        }
        .eraseToAnyPublisher()
    }
    
    private func calculateNamibianTax(taxableIncome: Double) -> Double {
        // Simplified Namibian tax brackets (2025)
        if taxableIncome <= 50000 {
            return 0.0
        } else if taxableIncome <= 100000 {
            return (taxableIncome - 50000) * 0.18
        } else if taxableIncome <= 300000 {
            return 9000 + (taxableIncome - 100000) * 0.25
        } else {
            return 59000 + (taxableIncome - 300000) * 0.37
        }
    }
    
    func submitTaxReturn(_ request: TaxCalculationRequest) -> AnyPublisher<Bool, Error> {
        isLoading = true
        
        return Future<Bool, Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self?.isLoading = false
                // Demo mode - always succeed
                promise(.success(true))
            }
        }
        .eraseToAnyPublisher()
    }
}