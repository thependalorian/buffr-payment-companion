//
//  RefundService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Handles refund requests, processing, and management
//

import Foundation
import Combine

class RefundService: ObservableObject {
    static let shared = RefundService()
    
    @Published var refunds: [Refund] = []
    @Published var refundPolicy: RefundPolicy?
    @Published var statistics: RefundStatistics?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        loadRefunds()
        loadRefundPolicy()
        loadStatistics()
    }
    
    // MARK: - Refund Management
    
    func loadRefunds() {
        isLoading = true
        
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.refunds = self.generateSampleRefunds()
            self.isLoading = false
        }
    }
    
    func requestRefund(_ refund: Refund) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        // Validate refund request
        guard validateRefundRequest(refund) else {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Invalid refund request"
            }
            return false
        }
        
        // Process refund request
        do {
            let processedRefund = try await processRefundRequest(refund)
            
            await MainActor.run {
                self.refunds.insert(processedRefund, at: 0)
                self.isLoading = false
            }
            
            return true
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    private func validateRefundRequest(_ refund: Refund) -> Bool {
        guard refund.amount > 0 else { return false }
        guard !refund.description.isEmpty else { return false }
        guard refund.reason != nil else { return false }
        
        // Check if refund is within time limit
        if let policy = refundPolicy {
            let timeLimit = TimeInterval(policy.timeLimit * 24 * 60 * 60) // Convert days to seconds
            let timeSinceTransaction = Date().timeIntervalSince(refund.requestedAt)
            guard timeSinceTransaction <= timeLimit else { return false }
        }
        
        return true
    }
    
    private func processRefundRequest(_ refund: Refund) async throws -> Refund {
        // Simulate API call delay
        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        // Simulate refund request processing
        let success = Bool.random() ? true : false
        
        if !success {
            throw RefundError.requestFailed
        }
        
        return refund
    }
    
    func updateRefundStatus(_ refundId: String, status: RefundStatus, processedBy: String? = nil) async -> Bool {
        guard let refundIndex = refunds.firstIndex(where: { $0.id == refundId }) else {
            return false
        }
        
        var refund = refunds[refundIndex]
        refund.status = status
        
        if status == .completed || status == .rejected {
            refund.processedAt = Date()
            refund.processedBy = processedBy
        }
        
        refunds[refundIndex] = refund
        
        // Send notification
        sendRefundStatusNotification(refund)
        
        return true
    }
    
    private func sendRefundStatusNotification(_ refund: Refund) {
        let title = "Refund Update"
        let body = "Your refund request for N$\(String(format: "%.2f", refund.amount)) has been \(refund.status.rawValue.lowercased())"
        
        NotificationService.shared.scheduleSecurityNotification(
            title: title,
            body: body
        )
    }
    
    // MARK: - Refund Policy
    
    func loadRefundPolicy() {
        refundPolicy = RefundPolicy(
            title: "Buffr Refund Policy",
            description: "Our comprehensive refund policy ensures fair and transparent refund processing for all transactions.",
            timeLimit: 30, // 30 days
            conditions: [
                "Refund requests must be submitted within 30 days of the original transaction",
                "All refund requests are subject to review and approval",
                "Refunds will be processed to the original payment method when possible",
                "Processing fees may apply to certain refund types",
                "Fraudulent or suspicious transactions may be subject to additional verification"
            ],
            exceptions: [
                "Digital goods and services are generally non-refundable",
                "Refunds for cash transactions may take longer to process",
                "International transactions may have different refund terms",
                "Refunds for transactions older than 30 days require special approval"
            ]
        )
    }
    
    func getRefundEligibility(for transactionId: String) -> RefundEligibility {
        // Check if transaction exists and is eligible for refund
        let timeLimit = TimeInterval((refundPolicy?.timeLimit ?? 30) * 24 * 60 * 60)
        let cutoffDate = Date().addingTimeInterval(-timeLimit)
        
        // Simulate transaction lookup
        let transactionDate = Calendar.current.date(byAdding: .day, value: -15, to: Date()) ?? Date()
        
        if transactionDate < cutoffDate {
            return .expired
        }
        
        // Check if refund already exists
        let existingRefund = refunds.first { $0.transactionId == transactionId }
        if existingRefund != nil {
            return .alreadyRequested
        }
        
        return .eligible
    }
    
    // MARK: - Refund Statistics
    
    func loadStatistics() {
        statistics = RefundStatistics(
            totalRefunds: refunds.count,
            totalAmount: refunds.reduce(0) { $0 + $1.amount },
            averageProcessingTime: 24.0, // 24 hours
            successRate: 85.0, // 85%
            topReasons: generateTopReasons(),
            monthlyTrend: generateMonthlyTrend()
        )
    }
    
    private func generateTopReasons() -> [RefundReasonCount] {
        let reasonCounts = Dictionary(grouping: refunds, by: { $0.reason })
            .mapValues { $0.count }
        
        return reasonCounts.map { reason, count in
            let percentage = Double(count) / Double(refunds.count) * 100
            return RefundReasonCount(reason: reason, count: count, percentage: percentage)
        }.sorted { $0.count > $1.count }
    }
    
    private func generateMonthlyTrend() -> [MonthlyRefundData] {
        let calendar = Calendar.current
        let now = Date()
        
        return (0..<12).compactMap { monthOffset in
            guard let date = calendar.date(byAdding: .month, value: -monthOffset, to: now) else {
                return nil
            }
            
            let monthName = DateFormatter().monthSymbols[calendar.component(.month, from: date) - 1]
            let year = calendar.component(.year, from: date)
            
            // Simulate monthly data
            let count = Int.random(in: 5...25)
            let amount = Double.random(in: 1000...10000)
            
            return MonthlyRefundData(month: monthName, year: year, count: count, amount: amount)
        }.reversed()
    }
    
    // MARK: - Refund Filtering
    
    func getRefundsByStatus(_ status: RefundStatus) -> [Refund] {
        return refunds.filter { $0.status == status }
    }
    
    func getRefundsByReason(_ reason: RefundReason) -> [Refund] {
        return refunds.filter { $0.reason == reason }
    }
    
    func getRefundsInDateRange(_ dateRange: DateInterval) -> [Refund] {
        return refunds.filter { refund in
            dateRange.contains(refund.requestedAt)
        }
    }
    
    func searchRefunds(query: String) -> [Refund] {
        return refunds.filter { refund in
            refund.description.localizedCaseInsensitiveContains(query) ||
            refund.transactionId.localizedCaseInsensitiveContains(query) ||
            refund.referenceNumber?.localizedCaseInsensitiveContains(query) == true
        }
    }
    
    // MARK: - Refund Processing
    
    func processRefund(_ refundId: String, amount: Double, method: RefundMethod) async -> Bool {
        guard let refundIndex = refunds.firstIndex(where: { $0.id == refundId }) else {
            return false
        }
        
        var refund = refunds[refundIndex]
        refund.status = .processing
        refund.refundMethod = method
        refunds[refundIndex] = refund
        
        // Simulate processing delay
        try? await Task.sleep(nanoseconds: 3_000_000_000) // 3 seconds
        
        // Update status to completed
        refund.status = .completed
        refund.processedAt = Date()
        refund.refundMethod = method
        refunds[refundIndex] = refund
        
        return true
    }
    
    func rejectRefund(_ refundId: String, reason: String) async -> Bool {
        guard let refundIndex = refunds.firstIndex(where: { $0.id == refundId }) else {
            return false
        }
        
        var refund = refunds[refundIndex]
        refund.status = .rejected
        refund.rejectionReason = reason
        refund.processedAt = Date()
        refunds[refundIndex] = refund
        
        return true
    }
    
    // MARK: - Attachments
    
    func addAttachment(to refundId: String, attachment: RefundAttachment) async -> Bool {
        guard let refundIndex = refunds.firstIndex(where: { $0.id == refundId }) else {
            return false
        }
        
        refunds[refundIndex].attachments.append(attachment)
        return true
    }
    
    func removeAttachment(from refundId: String, attachmentId: String) async -> Bool {
        guard let refundIndex = refunds.firstIndex(where: { $0.id == refundId }) else {
            return false
        }
        
        refunds[refundIndex].attachments.removeAll { $0.id == attachmentId }
        return true
    }
    
    // MARK: - Sample Data
    
    private func generateSampleRefunds() -> [Refund] {
        return [
            Refund(
                transactionId: "TXN1234567890",
                userId: "user1",
                amount: 150.0,
                reason: .duplicatePayment,
                description: "Payment was charged twice for the same transaction",
                status: .pending,
                requestedAt: Calendar.current.date(byAdding: .day, value: -5, to: Date()) ?? Date()
            ),
            Refund(
                transactionId: "TXN1234567891",
                userId: "user2",
                amount: 299.0,
                reason: .serviceNotProvided,
                description: "Internet service was not activated as promised",
                status: .underReview,
                requestedAt: Calendar.current.date(byAdding: .day, value: -10, to: Date()) ?? Date()
            ),
            Refund(
                transactionId: "TXN1234567892",
                userId: "user3",
                amount: 89.0,
                reason: .unauthorizedTransaction,
                description: "Transaction was not authorized by me",
                status: .completed,
                requestedAt: Calendar.current.date(byAdding: .day, value: -15, to: Date()) ?? Date(),
                processedAt: Calendar.current.date(byAdding: .day, value: -12, to: Date()) ?? Date(),
                processedBy: "admin1",
                refundMethod: .originalMethod,
                referenceNumber: "REF1234567890"
            )
        ]
    }
}

// MARK: - Refund Eligibility

enum RefundEligibility {
    case eligible
    case expired
    case alreadyRequested
    case notEligible
    
    var message: String {
        switch self {
        case .eligible:
            return "This transaction is eligible for a refund"
        case .expired:
            return "Refund request period has expired"
        case .alreadyRequested:
            return "A refund has already been requested for this transaction"
        case .notEligible:
            return "This transaction is not eligible for a refund"
        }
    }
}

// MARK: - Refund Errors

enum RefundError: LocalizedError {
    case requestFailed
    case invalidTransaction
    case processingFailed
    case attachmentFailed
    
    var errorDescription: String? {
        switch self {
        case .requestFailed:
            return "Failed to submit refund request. Please try again."
        case .invalidTransaction:
            return "Invalid transaction ID provided."
        case .processingFailed:
            return "Failed to process refund. Please contact support."
        case .attachmentFailed:
            return "Failed to upload attachment. Please try again."
        }
    }
}
