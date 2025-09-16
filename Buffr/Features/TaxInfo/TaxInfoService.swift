//
//  TaxInfoService.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import CoreData

// MARK: - Tax Calculation Result
struct TaxCalculationResult {
    let taxOwed: Decimal
    let refundOrDue: Decimal
    let effectiveRate: Double
    let isRefund: Bool
    let breakdown: TaxBreakdown
}

struct TaxBreakdown {
    let grossIncome: Decimal
    let deductions: Decimal
    let taxableIncome: Decimal
    let taxBrackets: [TaxBracket]
    let totalTax: Decimal
}

struct TaxBracket {
    let minIncome: Decimal
    let maxIncome: Decimal
    let rate: Double
    let taxAmount: Decimal
}

// MARK: - Tax Info Service
class TaxInfoService: ObservableObject {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
    }
    
    // MARK: - Tax Calculation Methods
    func calculateTax(year: Int, income: Decimal, isBusiness: Bool, sezQualified: Bool) -> TaxCalculationResult {
        if isBusiness {
            return calculateBusinessTax(year: year, income: income, sezQualified: sezQualified)
        } else {
            return calculateIndividualTax(year: year, income: income)
        }
    }
    
    // MARK: - Individual Tax Calculation
    private func calculateIndividualTax(year: Int, income: Decimal) -> TaxCalculationResult {
        // 2025/26 Individual Tax Brackets (Namibia)
        let taxBrackets: [(min: Decimal, max: Decimal?, rate: Double)] = [
            (0, 50000, 0.0),      // 0% up to N$50,000
            (50000, 100000, 0.18), // 18% from N$50,001 to N$100,000
            (100000, 200000, 0.25), // 25% from N$100,001 to N$200,000
            (200000, 300000, 0.28), // 28% from N$200,001 to N$300,000
            (300000, 500000, 0.30), // 30% from N$300,001 to N$500,000
            (500000, nil, 0.32)    // 32% above N$500,000
        ]
        
        var totalTax: Decimal = 0
        var calculatedBrackets: [TaxBracket] = []
        
        for bracket in taxBrackets {
            let minIncome = bracket.min
            let maxIncome = bracket.max ?? Decimal.greatestFiniteMagnitude
            let rate = bracket.rate
            
            if income > minIncome {
                let taxableInThisBracket = min(income, maxIncome) - minIncome
                let taxInThisBracket = taxableInThisBracket * Decimal(rate)
                
                totalTax += taxInThisBracket
                
                calculatedBrackets.append(TaxBracket(
                    minIncome: minIncome,
                    maxIncome: maxIncome,
                    rate: rate,
                    taxAmount: taxInThisBracket
                ))
            }
        }
        
        let effectiveRate = income > 0 ? Double(truncating: (totalTax / income) as NSDecimalNumber) * 100 : 0
        
        return TaxCalculationResult(
            taxOwed: totalTax,
            refundOrDue: totalTax, // Assuming no tax paid yet
            effectiveRate: effectiveRate,
            isRefund: false,
            breakdown: TaxBreakdown(
                grossIncome: income,
                deductions: 0, // Simplified - no deductions calculated
                taxableIncome: income,
                taxBrackets: calculatedBrackets,
                totalTax: totalTax
            )
        )
    }
    
    // MARK: - Business Tax Calculation
    private func calculateBusinessTax(year: Int, income: Decimal, sezQualified: Bool) -> TaxCalculationResult {
        // 2025/26 Corporate Tax Rates (Namibia)
        let corporateRate: Double = sezQualified ? 0.20 : 0.30 // 20% for SEZ, 30% for standard
        
        let totalTax = income * Decimal(corporateRate)
        let effectiveRate = corporateRate * 100
        
        // Create a single tax bracket for corporate tax
        let taxBracket = TaxBracket(
            minIncome: 0,
            maxIncome: Decimal.greatestFiniteMagnitude,
            rate: corporateRate,
            taxAmount: totalTax
        )
        
        return TaxCalculationResult(
            taxOwed: totalTax,
            refundOrDue: totalTax, // Assuming no tax paid yet
            effectiveRate: effectiveRate,
            isRefund: false,
            breakdown: TaxBreakdown(
                grossIncome: income,
                deductions: 0, // Simplified - no deductions calculated
                taxableIncome: income,
                taxBrackets: [taxBracket],
                totalTax: totalTax
            )
        )
    }
    
    // MARK: - Tax Information Methods
    func getTaxBrackets(for year: Int, isBusiness: Bool) -> [(min: Decimal, max: Decimal?, rate: Double, description: String)] {
        if isBusiness {
            return [
                (0, nil, 0.30, "Standard Corporate Tax Rate"),
                (0, nil, 0.20, "SEZ Corporate Tax Rate (if qualified)")
            ]
        } else {
            return [
                (0, 50000, 0.0, "0% up to N$50,000"),
                (50000, 100000, 0.18, "18% from N$50,001 to N$100,000"),
                (100000, 200000, 0.25, "25% from N$100,001 to N$200,000"),
                (200000, 300000, 0.28, "28% from N$200,001 to N$300,000"),
                (300000, 500000, 0.30, "30% from N$300,001 to N$500,000"),
                (500000, nil, 0.32, "32% above N$500,000")
            ]
        }
    }
    
    func getTaxYearInfo(for year: Int) -> TaxYearInfo {
        return TaxYearInfo(
            year: year,
            individualBrackets: getTaxBrackets(for: year, isBusiness: false),
            corporateRate: 0.30,
            sezRate: 0.20,
            dividendTaxRate: 0.10,
            vatRate: 0.15,
            keyChanges: getKeyChanges(for: year)
        )
    }
    
    private func getKeyChanges(for year: Int) -> [String] {
        if year >= 2025 {
            return [
                "Corporate tax rate reduced to 30% (from 32%)",
                "SEZ corporate tax rate set at 20%",
                "10% dividend tax effective January 2026",
                "Interest deduction limit changed to 30% (from 3:1 ratio)",
                "Loss carry-forward capped at 5 years (10 years for natural resources)",
                "Retirement commutation threshold increased to N$375,000",
                "Housing benefit cap introduced at N$400,000 annually"
            ]
        }
        return []
    }
    
    // MARK: - Core Data Methods
    func saveTaxCalculation(_ result: TaxCalculationResult, year: Int, income: Decimal, isBusiness: Bool, sezQualified: Bool) throws {
        let taxInfo = TaxInfo(context: context)
        taxInfo.taxYear = Int16(year)
        taxInfo.income = income as NSDecimalNumber
        taxInfo.taxableIncome = result.breakdown.taxableIncome as NSDecimalNumber
        taxInfo.taxOwed = result.taxOwed as NSDecimalNumber
        taxInfo.taxPaid = 0 // Assuming no tax paid yet
        taxInfo.refund = result.isRefund ? result.refundOrDue as NSDecimalNumber : 0
        taxInfo.isBusiness = isBusiness
        taxInfo.businessType = isBusiness ? (sezQualified ? "SEZ" : "Standard") : nil
        taxInfo.sezQualified = sezQualified
        taxInfo.status = "calculated"
        taxInfo.createdAt = Date()
        taxInfo.updatedAt = Date()
        
        try context.save()
    }
    
    func fetchTaxCalculations() -> [TaxInfo] {
        let request: NSFetchRequest<TaxInfo> = TaxInfo.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \TaxInfo.createdAt, ascending: false)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching tax calculations: \(error)")
            return []
        }
    }
    
    func deleteTaxCalculation(_ taxInfo: TaxInfo) throws {
        context.delete(taxInfo)
        try context.save()
    }
}

// MARK: - Tax Year Info
struct TaxYearInfo {
    let year: Int
    let individualBrackets: [(min: Decimal, max: Decimal?, rate: Double, description: String)]
    let corporateRate: Double
    let sezRate: Double
    let dividendTaxRate: Double
    let vatRate: Double
    let keyChanges: [String]
}
