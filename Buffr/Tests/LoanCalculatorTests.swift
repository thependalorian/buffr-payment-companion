/**
 * Loan Calculator Tests - Comprehensive Test Suite
 * Tests all loan calculation and responsible lending features
 */

import XCTest
@testable import Buffr

class LoanCalculatorTests: XCTestCase {
    
    var loanCalculator: LoanCalculatorService!
    
    override func setUp() {
        super.setUp()
        loanCalculator = LoanCalculatorService()
    }
    
    override func tearDown() {
        loanCalculator = nil
        super.tearDown()
    }
    
    // MARK: - Basic Loan Calculation Tests
    
    func testBasicLoanCalculation() throws {
        let calculation = try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 5000,
            termMonths: 3,
            monthlySalary: 15000
        )
        
        XCTAssertEqual(calculation.loanAmount, 5000)
        XCTAssertEqual(calculation.loanTermMonths, 3)
        XCTAssertEqual(calculation.buffrFeeRate, 15.0)
        XCTAssertEqual(calculation.buffrFeeAmount, 750) // 15% of 5000
        XCTAssertEqual(calculation.userTotalFees, 97.5) // NAMFISA + stamp duty + fees
        XCTAssertEqual(calculation.totalPayable, 5847.5)
        XCTAssertEqual(calculation.monthlyPayment, 1949.17, accuracy: 0.01)
    }
    
    func testLoanCalculationWithDifferentAmounts() throws {
        let testCases: [(amount: Double, expectedFee: Double)] = [
            (1000, 150),   // 15% of 1000
            (5000, 750),   // 15% of 5000
            (10000, 1500)  // 15% of 10000
        ]
        
        for testCase in testCases {
            let calculation = try LoanCalculatorService.calculateLoanDetails(
                loanAmount: testCase.amount,
                termMonths: 3,
                monthlySalary: 15000
            )
            
            XCTAssertEqual(calculation.buffrFeeAmount, testCase.expectedFee, 
                          "Buffr fee should be 15% of loan amount")
        }
    }
    
    func testLoanCalculationWithDifferentTerms() throws {
        let calculation = try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 6000,
            termMonths: 5,
            monthlySalary: 15000
        )
        
        XCTAssertEqual(calculation.loanTermMonths, 5)
        XCTAssertEqual(calculation.monthlyPayment, 1319.5, accuracy: 0.01)
    }
    
    // MARK: - Affordability Assessment Tests
    
    func testAffordableLoan() {
        let assessment = LoanCalculatorService.assessAffordability(
            loanAmount: 3000,
            monthlySalary: 15000,
            existingDebts: 0
        )
        
        XCTAssertTrue(assessment.isEligible)
        XCTAssertEqual(assessment.maxLoanAmount, 4950) // 1/3 of 15000
        XCTAssertEqual(assessment.riskLevel, .low)
        XCTAssertTrue(assessment.warnings.isEmpty)
    }
    
    func testUnaffordableLoan() {
        let assessment = LoanCalculatorService.assessAffordability(
            loanAmount: 8000,
            monthlySalary: 15000,
            existingDebts: 0
        )
        
        XCTAssertFalse(assessment.isEligible)
        XCTAssertEqual(assessment.maxLoanAmount, 4950) // 1/3 of 15000
        XCTAssertEqual(assessment.riskLevel, .high)
        XCTAssertFalse(assessment.warnings.isEmpty)
        XCTAssertTrue(assessment.warnings.contains { $0.contains("exceeds 1/3") })
    }
    
    func testLoanWithExistingDebts() {
        let assessment = LoanCalculatorService.assessAffordability(
            loanAmount: 3000,
            monthlySalary: 15000,
            existingDebts: 2000
        )
        
        XCTAssertFalse(assessment.isEligible)
        XCTAssertEqual(assessment.maxLoanAmount, 2950) // 1/3 of (15000 - 2000)
        XCTAssertEqual(assessment.riskLevel, .high)
    }
    
    func testMinimumSalaryRequirement() {
        let assessment = LoanCalculatorService.assessAffordability(
            loanAmount: 1000,
            monthlySalary: 2000, // Below minimum
            existingDebts: 0
        )
        
        XCTAssertFalse(assessment.isEligible)
        XCTAssertEqual(assessment.maxLoanAmount, 0)
        XCTAssertEqual(assessment.riskLevel, .high)
        XCTAssertTrue(assessment.warnings.contains { $0.contains("Minimum salary requirement") })
    }
    
    // MARK: - Compliance Tests
    
    func testCompliantLoan() throws {
        let calculation = try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 3000,
            termMonths: 3,
            monthlySalary: 15000
        )
        
        XCTAssertEqual(calculation.complianceStatus, .compliant)
        XCTAssertTrue(calculation.complianceMessage.contains("meets all responsible lending criteria"))
    }
    
    func testNonCompliantLoan() throws {
        let calculation = try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 8000,
            termMonths: 3,
            monthlySalary: 15000
        )
        
        XCTAssertEqual(calculation.complianceStatus, .nonCompliant)
        XCTAssertTrue(calculation.complianceMessage.contains("exceeds 1/3"))
    }
    
    func testWarningLoan() throws {
        let calculation = try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 5000,
            termMonths: 1, // Very short term = high monthly payment
            monthlySalary: 15000
        )
        
        XCTAssertEqual(calculation.complianceStatus, .warning)
        XCTAssertTrue(calculation.complianceMessage.contains("High monthly payment ratio"))
    }
    
    // MARK: - Validation Tests
    
    func testInvalidLoanAmount() {
        XCTAssertThrowsError(try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 100, // Below minimum
            termMonths: 3,
            monthlySalary: 15000
        )) { error in
            XCTAssertTrue(error is LoanCalculatorError)
            if let loanError = error as? LoanCalculatorError {
                XCTAssertEqual(loanError, .loanAmountOutOfRange)
            }
        }
    }
    
    func testInvalidLoanTerm() {
        XCTAssertThrowsError(try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 5000,
            termMonths: 0, // Invalid term
            monthlySalary: 15000
        )) { error in
            XCTAssertTrue(error is LoanCalculatorError)
            if let loanError = error as? LoanCalculatorError {
                XCTAssertEqual(loanError, .invalidLoanTerm)
            }
        }
    }
    
    func testInvalidSalary() {
        XCTAssertThrowsError(try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 5000,
            termMonths: 3,
            monthlySalary: -1000 // Negative salary
        )) { error in
            XCTAssertTrue(error is LoanCalculatorError)
            if let loanError = error as? LoanCalculatorError {
                XCTAssertEqual(loanError, .invalidMonthlySalary)
            }
        }
    }
    
    // MARK: - Currency Formatting Tests
    
    func testCurrencyFormatting() {
        let testCases: [(amount: Double, expected: String)] = [
            (0, "N$0"),
            (100, "N$100"),
            (1000, "N$1,000"),
            (15000, "N$15,000"),
            (15000.50, "N$15,000.50"),
            (15000.99, "N$15,000.99")
        ]
        
        for testCase in testCases {
            let formatted = LoanCalculatorService.formatCurrency(testCase.amount)
            XCTAssertEqual(formatted, testCase.expected, 
                          "Amount \(testCase.amount) should format to \(testCase.expected)")
        }
    }
    
    func testCurrencyFormattingWithSpecialValues() {
        XCTAssertEqual(LoanCalculatorService.formatCurrency(Double.nan), "N$0")
        XCTAssertEqual(LoanCalculatorService.formatCurrency(Double.infinity), "N$0")
        XCTAssertEqual(LoanCalculatorService.formatCurrency(-Double.infinity), "N$0")
    }
    
    // MARK: - Eligibility Status Tests
    
    func testEligibleStatus() {
        let assessment = LoanCalculatorService.assessAffordability(
            loanAmount: 3000,
            monthlySalary: 15000,
            existingDebts: 0
        )
        
        let eligibility = LoanCalculatorService.getEligibilityStatus(assessment)
        
        XCTAssertEqual(eligibility.status, .eligible)
        XCTAssertEqual(eligibility.color, .green)
        XCTAssertTrue(eligibility.message.contains("eligible"))
    }
    
    func testIneligibleStatus() {
        let assessment = LoanCalculatorService.assessAffordability(
            loanAmount: 8000,
            monthlySalary: 15000,
            existingDebts: 0
        )
        
        let eligibility = LoanCalculatorService.getEligibilityStatus(assessment)
        
        XCTAssertEqual(eligibility.status, .ineligible)
        XCTAssertEqual(eligibility.color, .red)
        XCTAssertTrue(eligibility.message.contains("not eligible"))
    }
    
    func testConditionalStatus() {
        let assessment = LoanCalculatorService.assessAffordability(
            loanAmount: 4000,
            monthlySalary: 15000,
            existingDebts: 1000
        )
        
        let eligibility = LoanCalculatorService.getEligibilityStatus(assessment)
        
        XCTAssertEqual(eligibility.status, .conditional)
        XCTAssertEqual(eligibility.color, .yellow)
        XCTAssertTrue(eligibility.message.contains("conditions"))
    }
    
    // MARK: - Recommendations Tests
    
    func testEligibleRecommendations() {
        let assessment = LoanCalculatorService.assessAffordability(
            loanAmount: 3000,
            monthlySalary: 15000,
            existingDebts: 0
        )
        
        let recommendations = LoanCalculatorService.generateRecommendations(assessment)
        
        XCTAssertEqual(recommendations.primary, "Proceed with loan application")
        XCTAssertTrue(recommendations.secondary.contains("Ensure you have emergency savings"))
        XCTAssertTrue(recommendations.alternative.contains("smaller loan amount"))
    }
    
    func testIneligibleRecommendations() {
        let assessment = LoanCalculatorService.assessAffordability(
            loanAmount: 8000,
            monthlySalary: 15000,
            existingDebts: 0
        )
        
        let recommendations = LoanCalculatorService.generateRecommendations(assessment)
        
        XCTAssertEqual(recommendations.primary, "Reduce loan amount or increase income")
        XCTAssertTrue(recommendations.secondary.contains("Consider debt consolidation"))
        XCTAssertTrue(recommendations.alternative.contains("alternative financing"))
    }
    
    // MARK: - Edge Cases Tests
    
    func testMaximumLoanAmount() throws {
        let calculation = try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 10000, // Maximum
            termMonths: 5,
            monthlySalary: 50000
        )
        
        XCTAssertEqual(calculation.loanAmount, 10000)
        XCTAssertEqual(calculation.buffrFeeAmount, 1500) // 15% of 10000
    }
    
    func testMinimumLoanAmount() throws {
        let calculation = try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 500, // Minimum
            termMonths: 1,
            monthlySalary: 5000
        )
        
        XCTAssertEqual(calculation.loanAmount, 500)
        XCTAssertEqual(calculation.buffrFeeAmount, 75) // 15% of 500
    }
    
    func testMaximumLoanTerm() throws {
        let calculation = try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 5000,
            termMonths: 5, // Maximum
            monthlySalary: 15000
        )
        
        XCTAssertEqual(calculation.loanTermMonths, 5)
        XCTAssertEqual(calculation.monthlyPayment, 1169.5, accuracy: 0.01)
    }
    
    func testMinimumLoanTerm() throws {
        let calculation = try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 5000,
            termMonths: 1, // Minimum
            monthlySalary: 15000
        )
        
        XCTAssertEqual(calculation.loanTermMonths, 1)
        XCTAssertEqual(calculation.monthlyPayment, 5847.5, accuracy: 0.01)
    }
    
    // MARK: - Performance Tests
    
    func testCalculationPerformance() {
        measure {
            for _ in 0..<1000 {
                _ = try? LoanCalculatorService.calculateLoanDetails(
                    loanAmount: 5000,
                    termMonths: 3,
                    monthlySalary: 15000
                )
            }
        }
    }
    
    func testAffordabilityAssessmentPerformance() {
        measure {
            for _ in 0..<1000 {
                _ = LoanCalculatorService.assessAffordability(
                    loanAmount: 5000,
                    monthlySalary: 15000,
                    existingDebts: 1000
                )
            }
        }
    }
    
    // MARK: - Integration Tests
    
    func testCompleteLoanWorkflow() throws {
        // Step 1: Calculate loan details
        let calculation = try LoanCalculatorService.calculateLoanDetails(
            loanAmount: 5000,
            termMonths: 3,
            monthlySalary: 15000
        )
        
        // Step 2: Assess affordability
        let assessment = LoanCalculatorService.assessAffordability(
            loanAmount: 5000,
            monthlySalary: 15000,
            existingDebts: 0
        )
        
        // Step 3: Get eligibility status
        let eligibility = LoanCalculatorService.getEligibilityStatus(assessment)
        
        // Step 4: Generate recommendations
        let recommendations = LoanCalculatorService.generateRecommendations(assessment)
        
        // Verify the complete workflow
        XCTAssertNotNil(calculation)
        XCTAssertNotNil(assessment)
        XCTAssertNotNil(eligibility)
        XCTAssertNotNil(recommendations)
        
        // Verify consistency
        XCTAssertEqual(calculation.loanAmount, assessment.maxLoanAmount > 5000 ? 5000 : assessment.maxLoanAmount)
        XCTAssertTrue(assessment.isEligible == (eligibility.status == .eligible))
    }
    
    func testNamibianCompliance() throws {
        // Test with typical Namibian salary ranges
        let namibianSalaries: [Double] = [5000, 8000, 12000, 20000, 35000]
        
        for salary in namibianSalaries {
            let calculation = try LoanCalculatorService.calculateLoanDetails(
                loanAmount: salary * 0.2, // 20% of salary
                termMonths: 3,
                monthlySalary: salary
            )
            
            // Should be compliant for reasonable loan amounts
            if salary >= 3000 {
                XCTAssertTrue(calculation.complianceStatus == .compliant || 
                             calculation.complianceStatus == .warning)
            }
        }
    }
}

// MARK: - Mock Data for Testing
extension LoanCalculatorTests {
    
    func createMockUserProfile(monthlyIncome: Double = 15000) -> UserProfile {
        return UserProfile(
            userId: "test_user",
            name: "Test User",
            email: "test@buffr.com",
            phone: "+264811234567",
            employmentStatus: .employed,
            monthlyIncome: monthlyIncome,
            taxResident: true,
            informalTrader: false,
            age: 30,
            riskTolerance: .medium
        )
    }
    
    func createMockTransaction(amount: Double, category: String = "groceries") -> Transaction {
        return Transaction(
            id: UUID().uuidString,
            userId: "test_user",
            amount: amount,
            description: "Test transaction",
            category: category,
            date: ISO8601DateFormatter().string(from: Date()),
            merchant: "Test Merchant",
            location: "Windhoek",
            type: amount < 0 ? .debit : .credit
        )
    }
}
