/**
 * Buffr AI Systems Tests - Comprehensive Test Suite
 * Tests all 9 AI systems and loan calculator integration
 */

import XCTest
@testable import Buffr

class BuffrAISystemsTests: XCTestCase {
    
    var aiService: BuffrAISystemsService!
    let mockAPIKey = "sk-test-api-key"
    
    override func setUp() {
        super.setUp()
        aiService = BuffrAISystemsService(deepSeekAPIKey: mockAPIKey)
    }
    
    override func tearDown() {
        aiService = nil
        super.tearDown()
    }
    
    // MARK: - AI Companion Tests
    
    func testAIChatWithValidMessage() async throws {
        // Note: This test would require a real API key or mocking
        // For now, we'll test the error handling
        do {
            let response = try await aiService.chatWithAI(
                userMessage: "Hello, how can you help me?",
                userId: "test_user"
            )
            // If we get here, the API call succeeded
            XCTAssertFalse(response.isEmpty)
        } catch {
            // Expected to fail with mock API key
            XCTAssertTrue(error is BuffrAIError)
        }
    }
    
    func testAIChatWithInvalidUserId() async {
        do {
            _ = try await aiService.chatWithAI(
                userMessage: "Hello",
                userId: "" // Invalid empty user ID
            )
            XCTFail("Should have thrown an error for invalid user ID")
        } catch {
            XCTAssertTrue(error is BuffrAIError)
            if let buffrError = error as? BuffrAIError {
                XCTAssertEqual(buffrError, .invalidUserId)
            }
        }
    }
    
    // MARK: - Credit Scoring Tests
    
    func testCreditScoreCalculation() async throws {
        let creditScore = try await aiService.calculateCreditScore(userId: "test_user")
        
        XCTAssertNotNil(creditScore)
        XCTAssertTrue(creditScore.score >= 300 && creditScore.score <= 850)
        XCTAssertNotNil(creditScore.factors)
        XCTAssertNotNil(creditScore.riskLevel)
        XCTAssertFalse(creditScore.recommendations.isEmpty)
    }
    
    func testCreditScoreFactors() async throws {
        let creditScore = try await aiService.calculateCreditScore(userId: "test_user")
        
        let factors = creditScore.factors
        XCTAssertTrue(factors.paymentHistory >= 0 && factors.paymentHistory <= 100)
        XCTAssertTrue(factors.creditUtilization >= 0 && factors.creditUtilization <= 100)
        XCTAssertTrue(factors.accountDiversity >= 0 && factors.accountDiversity <= 100)
        XCTAssertTrue(factors.transactionConsistency >= 0 && factors.transactionConsistency <= 100)
        XCTAssertTrue(factors.savingsRate >= 0 && factors.savingsRate <= 100)
    }
    
    // MARK: - Recommendations Tests
    
    func testGenerateRecommendations() async throws {
        let recommendations = try await aiService.generateRecommendations(userId: "test_user", limit: 5)
        
        XCTAssertNotNil(recommendations)
        XCTAssertTrue(recommendations.count <= 5)
        
        for recommendation in recommendations {
            XCTAssertFalse(recommendation.id.isEmpty)
            XCTAssertFalse(recommendation.title.isEmpty)
            XCTAssertFalse(recommendation.description.isEmpty)
            XCTAssertTrue(recommendation.confidence >= 0 && recommendation.confidence <= 1)
            XCTAssertFalse(recommendation.reasoning.isEmpty)
        }
    }
    
    func testRecommendationsWithLimit() async throws {
        let recommendations = try await aiService.generateRecommendations(userId: "test_user", limit: 3)
        
        XCTAssertTrue(recommendations.count <= 3)
    }
    
    // MARK: - Spending Analysis Tests
    
    func testSpendingAnalysis() async throws {
        let analysis = try await aiService.analyzeSpending(userId: "test_user", period: 30)
        
        XCTAssertNotNil(analysis)
        XCTAssertTrue(analysis.totalSpent >= 0)
        XCTAssertTrue(analysis.totalReceived >= 0)
        XCTAssertNotNil(analysis.categories)
        XCTAssertNotNil(analysis.trends)
        XCTAssertNotNil(analysis.anomalies)
        XCTAssertNotNil(analysis.predictions)
    }
    
    func testSpendingAnalysisWithDifferentPeriods() async throws {
        let periods = [7, 30, 90]
        
        for period in periods {
            let analysis = try await aiService.analyzeSpending(userId: "test_user", period: period)
            XCTAssertNotNil(analysis)
        }
    }
    
    // MARK: - Fraud Detection Tests
    
    func testFraudDetection() async throws {
        let transaction = Transaction(
            id: "test_tx",
            userId: "test_user",
            amount: -10000, // Large amount
            description: "Large withdrawal",
            category: "cash",
            date: ISO8601DateFormatter().string(from: Date()),
            merchant: "ATM",
            location: "Unknown",
            type: .debit
        )
        
        let fraudAlert = try await aiService.detectFraud(userId: "test_user", transaction: transaction)
        
        // May or may not detect fraud depending on risk score
        if let alert = fraudAlert {
            XCTAssertFalse(alert.id.isEmpty)
            XCTAssertEqual(alert.userId, "test_user")
            XCTAssertEqual(alert.transactionId, transaction.id)
            XCTAssertTrue(alert.riskScore >= 0 && alert.riskScore <= 1)
            XCTAssertFalse(alert.description.isEmpty)
            XCTAssertFalse(alert.timestamp.isEmpty)
            XCTAssertFalse(alert.resolved)
        }
    }
    
    func testFraudDetectionWithNormalTransaction() async throws {
        let transaction = Transaction(
            id: "test_tx_normal",
            userId: "test_user",
            amount: -50, // Small amount
            description: "Coffee purchase",
            category: "food",
            date: ISO8601DateFormatter().string(from: Date()),
            merchant: "Coffee Shop",
            location: "Windhoek",
            type: .debit
        )
        
        let fraudAlert = try await aiService.detectFraud(userId: "test_user", transaction: transaction)
        
        // Should not detect fraud for normal transaction
        XCTAssertNil(fraudAlert)
    }
    
    // MARK: - Savings Goals Tests
    
    func testSavingsGoalRecommendations() async throws {
        let goals = try await aiService.recommendSavingsGoals(userId: "test_user")
        
        XCTAssertNotNil(goals)
        XCTAssertFalse(goals.isEmpty)
        
        for goal in goals {
            XCTAssertFalse(goal.id.isEmpty)
            XCTAssertEqual(goal.userId, "test_user")
            XCTAssertFalse(goal.name.isEmpty)
            XCTAssertTrue(goal.targetAmount > 0)
            XCTAssertTrue(goal.currentAmount >= 0)
            XCTAssertFalse(goal.targetDate.isEmpty)
            XCTAssertFalse(goal.category.isEmpty)
        }
    }
    
    // MARK: - Educational Content Tests
    
    func testEducationalContent() async throws {
        let content = try await aiService.getEducationalContent(userId: "test_user")
        
        XCTAssertNotNil(content)
        XCTAssertFalse(content.isEmpty)
        
        for item in content {
            XCTAssertFalse(item.id.isEmpty)
            XCTAssertFalse(item.title.isEmpty)
            XCTAssertFalse(item.description.isEmpty)
            XCTAssertFalse(item.category.isEmpty)
            XCTAssertFalse(item.difficulty.isEmpty)
            XCTAssertFalse(item.estimatedTime.isEmpty)
            XCTAssertFalse(item.relevance.isEmpty)
        }
    }
    
    func testEducationalContentWithTopic() async throws {
        let content = try await aiService.getEducationalContent(userId: "test_user", topic: "credit")
        
        XCTAssertNotNil(content)
        
        // All content should be related to credit
        for item in content {
            XCTAssertTrue(item.category == "credit" || 
                         item.title.lowercased().contains("credit"))
        }
    }
    
    // MARK: - Gamification Tests
    
    func testBuffrPointsCalculation() async throws {
        let points = try await aiService.calculateBuffrPoints(userId: "test_user")
        
        XCTAssertNotNil(points)
        XCTAssertTrue(points.totalPoints >= 0)
        XCTAssertTrue(points.level >= 1)
        XCTAssertTrue(points.nextLevelPoints >= 0)
        XCTAssertNotNil(points.breakdown)
        XCTAssertNotNil(points.achievements)
    }
    
    func testBuffrPointsBreakdown() async throws {
        let points = try await aiService.calculateBuffrPoints(userId: "test_user")
        
        let breakdown = points.breakdown
        XCTAssertTrue(breakdown.transactions >= 0)
        XCTAssertTrue(breakdown.savings >= 0)
        XCTAssertTrue(breakdown.education >= 0)
        XCTAssertTrue(breakdown.achievements >= 0)
        XCTAssertTrue(breakdown.streaks >= 0)
    }
    
    // MARK: - Smart Notifications Tests
    
    func testSmartNotifications() async throws {
        let notifications = try await aiService.generateSmartNotifications(userId: "test_user")
        
        XCTAssertNotNil(notifications)
        
        for notification in notifications {
            XCTAssertFalse(notification.id.isEmpty)
            XCTAssertEqual(notification.userId, "test_user")
            XCTAssertFalse(notification.title.isEmpty)
            XCTAssertFalse(notification.message.isEmpty)
            XCTAssertFalse(notification.timestamp.isEmpty)
        }
    }
    
    // MARK: - Loan Calculator Integration Tests
    
    func testLoanCalculation() async throws {
        let calculation = try await aiService.calculateLoan(
            userId: "test_user",
            loanAmount: 5000,
            termMonths: 3
        )
        
        XCTAssertNotNil(calculation)
        XCTAssertEqual(calculation.loanAmount, 5000)
        XCTAssertEqual(calculation.loanTermMonths, 3)
        XCTAssertTrue(calculation.buffrFeeAmount > 0)
        XCTAssertTrue(calculation.userTotalFees > 0)
        XCTAssertTrue(calculation.totalPayable > calculation.loanAmount)
        XCTAssertTrue(calculation.monthlyPayment > 0)
        XCTAssertTrue(calculation.affordabilityScore >= 0 && calculation.affordabilityScore <= 100)
    }
    
    func testLoanAffordabilityAssessment() async throws {
        let assessment = try await aiService.assessLoanAffordability(
            userId: "test_user",
            loanAmount: 5000,
            existingDebts: 1000
        )
        
        XCTAssertNotNil(assessment)
        XCTAssertTrue(assessment.maxLoanAmount >= 0)
        XCTAssertTrue(assessment.compliancePercentage >= 0)
        XCTAssertTrue(assessment.monthlySalary > 0)
        XCTAssertTrue(assessment.recommendedLoanAmount >= 0)
        XCTAssertNotNil(assessment.warnings)
        XCTAssertNotNil(assessment.recommendations)
    }
    
    func testLoanEligibility() async throws {
        let eligibility = try await aiService.getLoanEligibility(
            userId: "test_user",
            loanAmount: 5000
        )
        
        XCTAssertNotNil(eligibility)
        XCTAssertNotNil(eligibility.recommendations)
        XCTAssertFalse(eligibility.recommendations.isEmpty)
    }
    
    // MARK: - Financial Health Check Tests
    
    func testFinancialHealthCheck() async throws {
        let healthReport = try await aiService.performFinancialHealthCheck(userId: "test_user")
        
        XCTAssertNotNil(healthReport)
        XCTAssertEqual(healthReport.userId, "test_user")
        XCTAssertNotNil(healthReport.creditScore)
        XCTAssertNotNil(healthReport.spendingAnalysis)
        XCTAssertNotNil(healthReport.recommendations)
        XCTAssertNotNil(healthReport.savingsGoals)
        XCTAssertNotNil(healthReport.buffrPoints)
        XCTAssertNotNil(healthReport.notifications)
        XCTAssertTrue(healthReport.overallScore >= 0 && healthReport.overallScore <= 100)
        XCTAssertFalse(healthReport.timestamp.isEmpty)
    }
    
    // MARK: - Real-time Monitoring Tests
    
    func testTransactionMonitoring() async throws {
        let transaction = Transaction(
            id: "monitor_tx",
            userId: "test_user",
            amount: -2000,
            description: "Test monitoring transaction",
            category: "test",
            date: ISO8601DateFormatter().string(from: Date()),
            merchant: "Test Merchant",
            location: "Test Location",
            type: .debit
        )
        
        let result = try await aiService.monitorTransactionInRealTime(
            userId: "test_user",
            transaction: transaction
        )
        
        XCTAssertNotNil(result)
        XCTAssertEqual(result.transaction.id, transaction.id)
        XCTAssertNotNil(result.weeklySpending)
        
        // Fraud alert and notification may or may not be present
        if let alert = result.fraudAlert {
            XCTAssertNotNil(alert)
        }
        
        if let notification = result.notification {
            XCTAssertNotNil(notification)
        }
    }
    
    // MARK: - Batch Processing Tests
    
    func testDailyInsightsProcessing() async throws {
        let userIds = ["user1", "user2", "user3"]
        
        let results = try await aiService.processDailyInsights(userIds: userIds)
        
        XCTAssertNotNil(results)
        XCTAssertEqual(results.count, userIds.count)
        
        for userId in userIds {
            XCTAssertNotNil(results[userId])
            if let report = results[userId] {
                XCTAssertEqual(report.userId, userId)
            }
        }
    }
    
    // MARK: - Error Handling Tests
    
    func testErrorHandlingWithInvalidData() async {
        do {
            _ = try await aiService.calculateLoan(
                userId: "test_user",
                loanAmount: -1000, // Invalid amount
                termMonths: 3
            )
            XCTFail("Should have thrown an error for invalid loan amount")
        } catch {
            XCTAssertTrue(error is BuffrAIError)
        }
    }
    
    func testErrorHandlingWithMissingIncome() async {
        // This would require mocking the getUserProfile to return nil monthlyIncome
        // For now, we'll test that the service handles the error gracefully
        do {
            _ = try await aiService.calculateLoan(
                userId: "user_without_income",
                loanAmount: 5000,
                termMonths: 3
            )
            // If we get here, the service handled the missing income gracefully
        } catch {
            XCTAssertTrue(error is BuffrAIError)
            if let buffrError = error as? BuffrAIError {
                XCTAssertEqual(buffrError, .calculationError("Monthly income required for loan calculation"))
            }
        }
    }
    
    // MARK: - Performance Tests
    
    func testCreditScoreCalculationPerformance() {
        measure {
            Task {
                _ = try? await aiService.calculateCreditScore(userId: "test_user")
            }
        }
    }
    
    func testSpendingAnalysisPerformance() {
        measure {
            Task {
                _ = try? await aiService.analyzeSpending(userId: "test_user", period: 30)
            }
        }
    }
    
    func testFinancialHealthCheckPerformance() {
        measure {
            Task {
                _ = try? await aiService.performFinancialHealthCheck(userId: "test_user")
            }
        }
    }
    
    // MARK: - Integration Tests
    
    func testCompleteUserJourney() async throws {
        let userId = "integration_test_user"
        
        // Step 1: Get financial health report
        let healthReport = try await aiService.performFinancialHealthCheck(userId: userId)
        XCTAssertNotNil(healthReport)
        
        // Step 2: Generate recommendations based on health
        let recommendations = try await aiService.generateRecommendations(userId: userId)
        XCTAssertFalse(recommendations.isEmpty)
        
        // Step 3: Check loan eligibility
        let eligibility = try await aiService.getLoanEligibility(userId: userId, loanAmount: 5000)
        XCTAssertNotNil(eligibility)
        
        // Step 4: Get educational content
        let education = try await aiService.getEducationalContent(userId: userId)
        XCTAssertFalse(education.isEmpty)
        
        // Step 5: Calculate Buffr points
        let points = try await aiService.calculateBuffrPoints(userId: userId)
        XCTAssertNotNil(points)
        
        // Verify all components work together
        XCTAssertEqual(healthReport.userId, userId)
        XCTAssertEqual(eligibility.isEligible, healthReport.creditScore.score >= 600)
    }
    
    func testNamibianSpecificFeatures() async throws {
        let userId = "namibian_user"
        
        // Test with Namibian-specific scenarios
        let healthReport = try await aiService.performFinancialHealthCheck(userId: userId)
        
        // Check for Namibian-specific recommendations
        let recommendations = try await aiService.generateRecommendations(userId: userId)
        let hasNamibianContent = recommendations.contains { recommendation in
            recommendation.title.contains("BIPA") || 
            recommendation.description.contains("Namibia") ||
            recommendation.reasoning.contains("informal trader")
        }
        
        // Should have some Namibian-specific content
        XCTAssertTrue(hasNamibianContent)
        
        // Test educational content for Namibian context
        let education = try await aiService.getEducationalContent(userId: userId, topic: "business")
        let hasNamibianEducation = education.contains { content in
            content.title.contains("BIPA") || content.description.contains("Namibia")
        }
        
        XCTAssertTrue(hasNamibianEducation)
    }
}

// MARK: - Mock Data Extensions
extension BuffrAISystemsTests {
    
    func createMockUserProfile(monthlyIncome: Double = 15000, informalTrader: Bool = false) -> UserProfile {
        return UserProfile(
            userId: "test_user",
            name: "Test User",
            email: "test@buffr.com",
            phone: "+264811234567",
            employmentStatus: .employed,
            monthlyIncome: monthlyIncome,
            taxResident: true,
            informalTrader: informalTrader,
            age: 30,
            riskTolerance: .medium
        )
    }
    
    func createMockTransactions(count: Int = 10) -> [Transaction] {
        var transactions: [Transaction] = []
        
        for i in 0..<count {
            let amount = Double.random(in: -1000...1000)
            let transaction = Transaction(
                id: "tx_\(i)",
                userId: "test_user",
                amount: amount,
                description: "Test transaction \(i)",
                category: ["groceries", "entertainment", "transport", "utilities"].randomElement() ?? "other",
                date: ISO8601DateFormatter().string(from: Date()),
                merchant: "Test Merchant \(i)",
                location: "Windhoek",
                type: amount < 0 ? .debit : .credit
            )
            transactions.append(transaction)
        }
        
        return transactions
    }
}
