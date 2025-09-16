//
//  TaxInfo.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import CoreData

// MARK: - TaxInfo Model Extensions
extension TaxInfo {
    
    // MARK: - Computed Properties
    
    /// Formatted income display
    var formattedIncome: String {
        return formatCurrency(income)
    }
    
    /// Formatted taxable income display
    var formattedTaxableIncome: String {
        return formatCurrency(taxableIncome)
    }
    
    /// Formatted tax owed display
    var formattedTaxOwed: String {
        return formatCurrency(taxOwed)
    }
    
    /// Formatted tax paid display
    var formattedTaxPaid: String {
        return formatCurrency(taxPaid)
    }
    
    /// Formatted refund display
    var formattedRefund: String {
        return formatCurrency(refund)
    }
    
    /// Tax status display
    var statusDisplay: String {
        switch status {
        case "draft":
            return "Draft"
        case "submitted":
            return "Submitted"
        case "under_review":
            return "Under Review"
        case "approved":
            return "Approved"
        case "rejected":
            return "Rejected"
        default:
            return "Unknown"
        }
    }
    
    /// Business type display
    var businessTypeDisplay: String {
        switch businessType {
        case "individual":
            return "Individual"
        case "sole_proprietor":
            return "Sole Proprietor"
        case "partnership":
            return "Partnership"
        case "company":
            return "Company"
        case "sez":
            return "Special Economic Zone"
        default:
            return "Unknown"
        }
    }
    
    // MARK: - Tax Calculations
    
    /// Calculate individual tax based on 2025/26 Namibia tax brackets
    func calculateIndividualTax() -> Decimal {
        guard !isBusiness else { return 0 }
        
        let taxableIncome = self.taxableIncome
        var tax: Decimal = 0
        
        // 2025/26 Namibia Individual Tax Brackets (postponed adjustment)
        if taxableIncome <= 50000 {
            tax = 0
        } else if taxableIncome <= 100000 {
            tax = (taxableIncome - 50000) * 0.18
        } else if taxableIncome <= 300000 {
            tax = 9000 + (taxableIncome - 100000) * 0.25
        } else if taxableIncome <= 500000 {
            tax = 59000 + (taxableIncome - 300000) * 0.28
        } else if taxableIncome <= 1000000 {
            tax = 115000 + (taxableIncome - 500000) * 0.30
        } else {
            tax = 265000 + (taxableIncome - 1000000) * 0.32
        }
        
        return tax
    }
    
    /// Calculate corporate tax based on 2025/26 Namibia tax rates
    func calculateCorporateTax() -> Decimal {
        guard isBusiness else { return 0 }
        
        let taxableIncome = self.taxableIncome
        
        if sezQualified {
            // SEZ companies get 20% tax rate
            return taxableIncome * 0.20
        } else {
            // Non-mining companies: 30% (reduced from 32%)
            return taxableIncome * 0.30
        }
    }
    
    /// Calculate total tax owed
    func calculateTotalTax() -> Decimal {
        if isBusiness {
            return calculateCorporateTax()
        } else {
            return calculateIndividualTax()
        }
    }
    
    /// Calculate refund or amount due
    func calculateRefundOrDue() -> Decimal {
        let totalTax = calculateTotalTax()
        return totalTax - taxPaid
    }
    
    /// Check if user qualifies for SEZ benefits
    func checkSEZQualification() -> Bool {
        guard isBusiness else { return false }
        
        // SEZ qualification criteria (simplified)
        // In reality, this would involve more complex business analysis
        let turnoverThreshold: Decimal = 1000000 // N$1M annual turnover
        let isManufacturing = businessType == "company"
        let hasExportPotential = true // Would be determined by business analysis
        
        return isManufacturing && hasExportPotential && income >= turnoverThreshold
    }
    
    // MARK: - Helper Methods
    
    private func formatCurrency(_ amount: Decimal?) -> String {
        guard let amount = amount else { return "N$0.00" }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "NAD"
        formatter.locale = Locale(identifier: "en_NA")
        
        return formatter.string(from: amount as NSDecimalNumber) ?? "N$0.00"
    }
    
    // MARK: - Factory Methods
    
    /// Create a new TaxInfo record for a user
    static func createForUser(taxYear: Int, income: Decimal, isBusiness: Bool = false, in context: NSManagedObjectContext) -> TaxInfo {
        let taxInfo = TaxInfo(context: context)
        taxInfo.id = UUID()
        taxInfo.taxYear = taxYear
        taxInfo.income = income
        taxInfo.taxableIncome = income // Will be calculated based on deductions
        taxInfo.isBusiness = isBusiness
        taxInfo.status = "draft"
        taxInfo.createdAt = Date()
        taxInfo.updatedAt = Date()
        
        // Calculate initial tax
        taxInfo.taxOwed = taxInfo.calculateTotalTax()
        
        return taxInfo
    }
    
    // MARK: - Fetch Requests
    
    /// Fetch TaxInfo for a specific year
    static func fetchForYear(_ year: Int, in context: NSManagedObjectContext) -> TaxInfo? {
        let request: NSFetchRequest<TaxInfo> = TaxInfo.fetchRequest()
        request.predicate = NSPredicate(format: "taxYear == %d", year)
        request.fetchLimit = 1
        
        return try? context.fetch(request).first
    }
    
    /// Fetch all TaxInfo records
    static func fetchAll(in context: NSManagedObjectContext) -> [TaxInfo] {
        let request: NSFetchRequest<TaxInfo> = TaxInfo.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "taxYear", ascending: false)]
        
        return (try? context.fetch(request)) ?? []
    }
}

// MARK: - TaxInfo Service
class TaxInfoService: ObservableObject {
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    /// Create or update tax information for a year
    func createOrUpdateTaxInfo(year: Int, income: Decimal, isBusiness: Bool = false) -> TaxInfo {
        if let existing = TaxInfo.fetchForYear(year, in: context) {
            existing.income = income
            existing.taxableIncome = income
            existing.isBusiness = isBusiness
            existing.updatedAt = Date()
            existing.taxOwed = existing.calculateTotalTax()
            return existing
        } else {
            return TaxInfo.createForUser(taxYear: year, income: income, isBusiness: isBusiness, in: context)
        }
    }
    
    /// Calculate tax for given parameters
    func calculateTax(year: Int, income: Decimal, isBusiness: Bool, sezQualified: Bool = false) -> TaxCalculationResult {
        let taxInfo = TaxInfo(context: context)
        taxInfo.taxYear = year
        taxInfo.income = income
        taxInfo.taxableIncome = income
        taxInfo.isBusiness = isBusiness
        taxInfo.sezQualified = sezQualified
        
        let taxOwed = taxInfo.calculateTotalTax()
        let refundOrDue = taxInfo.calculateRefundOrDue()
        
        return TaxCalculationResult(
            taxOwed: taxOwed,
            refundOrDue: refundOrDue,
            isRefund: refundOrDue < 0,
            effectiveRate: income > 0 ? (taxOwed / income) * 100 : 0
        )
    }
    
    /// Get tax summary for a year
    func getTaxSummary(year: Int) -> TaxSummary? {
        guard let taxInfo = TaxInfo.fetchForYear(year, in: context) else {
            return nil
        }
        
        return TaxSummary(
            year: year,
            income: taxInfo.income,
            taxableIncome: taxInfo.taxableIncome,
            taxOwed: taxInfo.taxOwed,
            taxPaid: taxInfo.taxPaid,
            refund: taxInfo.refund,
            status: taxInfo.status,
            isBusiness: taxInfo.isBusiness,
            sezQualified: taxInfo.sezQualified
        )
    }
    
    /// Submit tax return
    func submitTaxReturn(year: Int) -> Bool {
        guard let taxInfo = TaxInfo.fetchForYear(year, in: context) else {
            return false
        }
        
        taxInfo.status = "submitted"
        taxInfo.submittedAt = Date()
        taxInfo.updatedAt = Date()
        
        do {
            try context.save()
            return true
        } catch {
            print("Error submitting tax return: \(error)")
            return false
        }
    }
}

// MARK: - Supporting Types

struct TaxCalculationResult {
    let taxOwed: Decimal
    let refundOrDue: Decimal
    let isRefund: Bool
    let effectiveRate: Decimal
}

struct TaxSummary {
    let year: Int
    let income: Decimal
    let taxableIncome: Decimal
    let taxOwed: Decimal
    let taxPaid: Decimal
    let refund: Decimal
    let status: String
    let isBusiness: Bool
    let sezQualified: Bool
}

// MARK: - Tax Constants
struct TaxConstants {
    
    // 2025/26 Namibia Tax Rates
    struct IndividualTax {
        static let brackets: [(max: Decimal, rate: Decimal)] = [
            (50000, 0.00),      // 0% up to N$50,000
            (100000, 0.18),     // 18% from N$50,001 to N$100,000
            (300000, 0.25),     // 25% from N$100,001 to N$300,000
            (500000, 0.28),     // 28% from N$300,001 to N$500,000
            (1000000, 0.30),    // 30% from N$500,001 to N$1,000,000
            (Decimal.greatestFiniteMagnitude, 0.32) // 32% above N$1,000,000
        ]
    }
    
    struct CorporateTax {
        static let nonMiningRate: Decimal = 0.30      // 30% for non-mining companies
        static let sezRate: Decimal = 0.20            // 20% for SEZ companies
        static let miningRate: Decimal = 0.37         // 37% for mining companies
    }
    
    struct DividendTax {
        static let rate: Decimal = 0.10               // 10% dividend tax
    }
    
    struct InterestDeduction {
        static let limit: Decimal = 0.30              // 30% limit on interest deductions
    }
    
    struct LossCarryForward {
        static let normalCompanies: Int = 5           // 5 years for normal companies
        static let naturalResources: Int = 10         // 10 years for natural resources
    }
    
    struct RetirementFunds {
        static let commutationThreshold: Decimal = 375000 // N$375,000 threshold
    }
    
    struct HousingBenefits {
        static let annualCap: Decimal = 400000        // N$400,000 annual cap
    }
}
