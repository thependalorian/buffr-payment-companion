/**
 * Loan Calculator Service for Buffr Payment Companion
 * Implements responsible lending with Namibian compliance
 * Based on BuffrLend starter implementation
 * Converted from TypeScript to Swift for iOS integration
 */

import Foundation

// MARK: - Constants

struct LoanConstants {
    static let interestRate: Double = 15.0 // 15% once-off interest rate
    static let namfisaLevyRate: Double = 0.4 // 0.4% NAMFISA levy
    static let stampDuty: Double = 15.0 // N$15 stamp duty
    static let disbursementFee: Double = 57.50 // N$57.50 disbursement fee
    static let bankProcessingFee: Double = 25.00 // N$25.00 bank processing fee
    static let minLoanAmount: Double = 500.0 // N$500 minimum loan amount
    static let maxLoanAmount: Double = 10000.0 // N$10,000 maximum loan amount
    static let minLoanTerm: Int = 1 // 1 month minimum term
    static let maxLoanTerm: Int = 5 // 5 months maximum term
    
    // Responsible lending constants
    static let maxSalaryRatio: Double = 0.33 // Maximum 1/3 of monthly salary
    static let minSalary: Double = 3000.0 // Minimum monthly salary for loan eligibility
}

// MARK: - Data Models

struct LoanCalculation: Codable {
    let loanAmount: Double
    let loanTermMonths: Int
    let buffrFeeRate: Double
    let buffrFeeAmount: Double
    let userTotalFees: Double
    let totalPayable: Double
    let monthlyPayment: Double
    let affordabilityScore: Double
    let complianceStatus: ComplianceStatus
    let complianceMessage: String
    
    enum CodingKeys: String, CodingKey {
        case loanAmount = "loan_amount"
        case loanTermMonths = "loan_term_months"
        case buffrFeeRate = "buffr_fee_rate"
        case buffrFeeAmount = "buffr_fee_amount"
        case userTotalFees = "user_total_fees"
        case totalPayable = "total_payable"
        case monthlyPayment = "monthly_payment"
        case affordabilityScore = "affordability_score"
        case complianceStatus = "compliance_status"
        case complianceMessage = "compliance_message"
    }
}

enum ComplianceStatus: String, Codable, CaseIterable {
    case compliant = "compliant"
    case nonCompliant = "non_compliant"
    case warning = "warning"
}

struct AffordabilityAssessment: Codable {
    let isEligible: Bool
    let maxLoanAmount: Double
    let compliancePercentage: Double
    let monthlySalary: Double
    let recommendedLoanAmount: Double
    let riskLevel: RiskLevel
    let warnings: [String]
    let recommendations: [String]
    
    enum CodingKeys: String, CodingKey {
        case isEligible = "is_eligible"
        case maxLoanAmount = "max_loan_amount"
        case compliancePercentage = "compliance_percentage"
        case monthlySalary = "monthly_salary"
        case recommendedLoanAmount = "recommended_loan_amount"
        case riskLevel = "risk_level"
        case warnings
        case recommendations
    }
}

enum RiskLevel: String, Codable, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
}

// MARK: - Loan Calculator Service

class LoanCalculatorService: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    /**
     * Calculate complete loan details with responsible lending compliance
     */
    func calculateLoanDetails(
        loanAmount: Double,
        loanTermMonths: Int,
        monthlySalary: Double,
        existingDebt: Double = 0.0
    ) async throws -> LoanCalculation {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Validate input parameters
            try validateLoanParameters(loanAmount: loanAmount, loanTermMonths: loanTermMonths, monthlySalary: monthlySalary)
            
            // Calculate Buffr fee (15% of loan amount)
            let buffrFeeRate = LoanConstants.interestRate
            let buffrFeeAmount = loanAmount * (buffrFeeRate / 100.0)
            
            // Calculate NAMFISA levy (0.4% of loan amount)
            let namfisaLevy = loanAmount * (LoanConstants.namfisaLevyRate / 100.0)
            
            // Calculate total fees
            let userTotalFees = buffrFeeAmount + namfisaLevy + LoanConstants.stampDuty + 
                               LoanConstants.disbursementFee + LoanConstants.bankProcessingFee
            
            // Calculate total payable
            let totalPayable = loanAmount + userTotalFees
            
            // Calculate monthly payment
            let monthlyPayment = totalPayable / Double(loanTermMonths)
            
            // Calculate affordability score
            let affordabilityScore = calculateAffordabilityScore(
                monthlyPayment: monthlyPayment,
                monthlySalary: monthlySalary,
                existingDebt: existingDebt
            )
            
            // Determine compliance status
            let (complianceStatus, complianceMessage) = determineComplianceStatus(
                loanAmount: loanAmount,
                monthlyPayment: monthlyPayment,
                monthlySalary: monthlySalary,
                affordabilityScore: affordabilityScore
            )
            
            return LoanCalculation(
                loanAmount: loanAmount,
                loanTermMonths: loanTermMonths,
                buffrFeeRate: buffrFeeRate,
                buffrFeeAmount: buffrFeeAmount,
                userTotalFees: userTotalFees,
                totalPayable: totalPayable,
                monthlyPayment: monthlyPayment,
                affordabilityScore: affordabilityScore,
                complianceStatus: complianceStatus,
                complianceMessage: complianceMessage
            )
        } catch {
            errorMessage = "Failed to calculate loan details: \(error.localizedDescription)"
            throw error
        }
    }
    
    /**
     * Assess affordability and provide recommendations
     */
    func assessAffordability(
        monthlySalary: Double,
        existingDebt: Double = 0.0,
        loanTermMonths: Int = 3
    ) async throws -> AffordabilityAssessment {
        isLoading = true
        defer { isLoading = false }
        
        do {
            // Check basic eligibility
            let isEligible = monthlySalary >= LoanConstants.minSalary
            
            // Calculate maximum loan amount based on salary ratio
            let maxLoanAmount = (monthlySalary * LoanConstants.maxSalaryRatio) - existingDebt
            
            // Calculate compliance percentage
            let compliancePercentage = (monthlySalary / LoanConstants.minSalary) * 100.0
            
            // Calculate recommended loan amount (80% of max to be conservative)
            let recommendedLoanAmount = maxLoanAmount * 0.8
            
            // Determine risk level
            let riskLevel = determineRiskLevel(
                monthlySalary: monthlySalary,
                existingDebt: existingDebt,
                compliancePercentage: compliancePercentage
            )
            
            // Generate warnings and recommendations
            let (warnings, recommendations) = generateWarningsAndRecommendations(
                monthlySalary: monthlySalary,
                existingDebt: existingDebt,
                maxLoanAmount: maxLoanAmount,
                riskLevel: riskLevel
            )
            
            return AffordabilityAssessment(
                isEligible: isEligible,
                maxLoanAmount: maxLoanAmount,
                compliancePercentage: compliancePercentage,
                monthlySalary: monthlySalary,
                recommendedLoanAmount: recommendedLoanAmount,
                riskLevel: riskLevel,
                warnings: warnings,
                recommendations: recommendations
            )
        } catch {
            errorMessage = "Failed to assess affordability: \(error.localizedDescription)"
            throw error
        }
    }
    
    /**
     * Calculate loan comparison for different terms
     */
    func calculateLoanComparison(
        loanAmount: Double,
        monthlySalary: Double,
        existingDebt: Double = 0.0
    ) async throws -> [LoanCalculation] {
        var calculations: [LoanCalculation] = []
        
        for term in LoanConstants.minLoanTerm...LoanConstants.maxLoanTerm {
            let calculation = try await calculateLoanDetails(
                loanAmount: loanAmount,
                loanTermMonths: term,
                monthlySalary: monthlySalary,
                existingDebt: existingDebt
            )
            calculations.append(calculation)
        }
        
        return calculations
    }
    
    // MARK: - Private Helper Methods
    
    private func validateLoanParameters(loanAmount: Double, loanTermMonths: Int, monthlySalary: Double) throws {
        if loanAmount < LoanConstants.minLoanAmount {
            throw LoanCalculatorError.loanAmountTooLow
        }
        
        if loanAmount > LoanConstants.maxLoanAmount {
            throw LoanCalculatorError.loanAmountTooHigh
        }
        
        if loanTermMonths < LoanConstants.minLoanTerm {
            throw LoanCalculatorError.loanTermTooShort
        }
        
        if loanTermMonths > LoanConstants.maxLoanTerm {
            throw LoanCalculatorError.loanTermTooLong
        }
        
        if monthlySalary < LoanConstants.minSalary {
            throw LoanCalculatorError.salaryTooLow
        }
    }
    
    private func calculateAffordabilityScore(
        monthlyPayment: Double,
        monthlySalary: Double,
        existingDebt: Double
    ) -> Double {
        let totalMonthlyObligations = monthlyPayment + existingDebt
        let debtToIncomeRatio = totalMonthlyObligations / monthlySalary
        
        // Score based on debt-to-income ratio (lower is better)
        if debtToIncomeRatio <= 0.2 {
            return 0.9 // Excellent
        } else if debtToIncomeRatio <= 0.3 {
            return 0.7 // Good
        } else if debtToIncomeRatio <= 0.4 {
            return 0.5 // Fair
        } else {
            return 0.3 // Poor
        }
    }
    
    private func determineComplianceStatus(
        loanAmount: Double,
        monthlyPayment: Double,
        monthlySalary: Double,
        affordabilityScore: Double
    ) -> (ComplianceStatus, String) {
        let debtToIncomeRatio = monthlyPayment / monthlySalary
        
        if debtToIncomeRatio > LoanConstants.maxSalaryRatio {
            return (.nonCompliant, "Loan payment exceeds 33% of monthly salary")
        } else if affordabilityScore < 0.5 {
            return (.warning, "High debt-to-income ratio may cause financial stress")
        } else if loanAmount > monthlySalary * 2 {
            return (.warning, "Large loan amount relative to income")
        } else {
            return (.compliant, "Loan meets responsible lending criteria")
        }
    }
    
    private func determineRiskLevel(
        monthlySalary: Double,
        existingDebt: Double,
        compliancePercentage: Double
    ) -> RiskLevel {
        let debtToIncomeRatio = existingDebt / monthlySalary
        
        if compliancePercentage >= 150 && debtToIncomeRatio <= 0.2 {
            return .low
        } else if compliancePercentage >= 100 && debtToIncomeRatio <= 0.3 {
            return .medium
        } else {
            return .high
        }
    }
    
    private func generateWarningsAndRecommendations(
        monthlySalary: Double,
        existingDebt: Double,
        maxLoanAmount: Double,
        riskLevel: RiskLevel
    ) -> ([String], [String]) {
        var warnings: [String] = []
        var recommendations: [String] = []
        
        // Salary-based warnings
        if monthlySalary < LoanConstants.minSalary * 1.2 {
            warnings.append("Salary is close to minimum requirement")
            recommendations.append("Consider increasing income before taking a loan")
        }
        
        // Debt-based warnings
        let debtToIncomeRatio = existingDebt / monthlySalary
        if debtToIncomeRatio > 0.3 {
            warnings.append("High existing debt relative to income")
            recommendations.append("Consider paying down existing debt first")
        }
        
        // Risk-based recommendations
        switch riskLevel {
        case .high:
            recommendations.append("Consider a smaller loan amount or longer term")
            recommendations.append("Build emergency savings before taking a loan")
        case .medium:
            recommendations.append("Monitor your budget carefully")
            recommendations.append("Consider setting up automatic payments")
        case .low:
            recommendations.append("You're in a good position for a loan")
            recommendations.append("Consider building an emergency fund")
        }
        
        // General recommendations
        recommendations.append("Always read the loan terms carefully")
        recommendations.append("Ensure you can make payments even if income changes")
        
        return (warnings, recommendations)
    }
}

// MARK: - Error Types

enum LoanCalculatorError: LocalizedError {
    case loanAmountTooLow
    case loanAmountTooHigh
    case loanTermTooShort
    case loanTermTooLong
    case salaryTooLow
    case calculationFailed
    
    var errorDescription: String? {
        switch self {
        case .loanAmountTooLow:
            return "Loan amount must be at least N$\(Int(LoanConstants.minLoanAmount))"
        case .loanAmountTooHigh:
            return "Loan amount cannot exceed N$\(Int(LoanConstants.maxLoanAmount))"
        case .loanTermTooShort:
            return "Loan term must be at least \(LoanConstants.minLoanTerm) month"
        case .loanTermTooLong:
            return "Loan term cannot exceed \(LoanConstants.maxLoanTerm) months"
        case .salaryTooLow:
            return "Monthly salary must be at least N$\(Int(LoanConstants.minSalary))"
        case .calculationFailed:
            return "Failed to calculate loan details"
        }
    }
}