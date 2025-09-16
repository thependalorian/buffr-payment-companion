//
//  Refund.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Data model for refund requests and processing
//

import Foundation

struct Refund: Identifiable, Codable, Hashable {
    let id: String
    let transactionId: String
    let userId: String
    let amount: Double
    let reason: RefundReason
    let description: String
    let status: RefundStatus
    let requestedAt: Date
    var processedAt: Date?
    var processedBy: String?
    var rejectionReason: String?
    var refundMethod: RefundMethod
    var referenceNumber: String?
    var attachments: [RefundAttachment]
    
    init(
        id: String = UUID().uuidString,
        transactionId: String,
        userId: String,
        amount: Double,
        reason: RefundReason,
        description: String,
        status: RefundStatus = .pending,
        requestedAt: Date = Date(),
        processedAt: Date? = nil,
        processedBy: String? = nil,
        rejectionReason: String? = nil,
        refundMethod: RefundMethod = .originalMethod,
        referenceNumber: String? = nil,
        attachments: [RefundAttachment] = []
    ) {
        self.id = id
        self.transactionId = transactionId
        self.userId = userId
        self.amount = amount
        self.reason = reason
        self.description = description
        self.status = status
        self.requestedAt = requestedAt
        self.processedAt = processedAt
        self.processedBy = processedBy
        self.rejectionReason = rejectionReason
        self.refundMethod = refundMethod
        self.referenceNumber = referenceNumber
        self.attachments = attachments
    }
}

enum RefundReason: String, CaseIterable, Codable {
    case duplicatePayment = "Duplicate Payment"
    case unauthorizedTransaction = "Unauthorized Transaction"
    case serviceNotProvided = "Service Not Provided"
    case technicalError = "Technical Error"
    case merchantError = "Merchant Error"
    case userError = "User Error"
    case fraud = "Fraud"
    case other = "Other"
    
    var description: String {
        switch self {
        case .duplicatePayment:
            return "Payment was charged twice for the same transaction"
        case .unauthorizedTransaction:
            return "Transaction was not authorized by the account holder"
        case .serviceNotProvided:
            return "Service or product was not delivered as promised"
        case .technicalError:
            return "Technical error occurred during payment processing"
        case .merchantError:
            return "Error on the merchant's side"
        case .userError:
            return "User made an error in the transaction"
        case .fraud:
            return "Suspected fraudulent activity"
        case .other:
            return "Other reason not listed"
        }
    }
    
    var icon: String {
        switch self {
        case .duplicatePayment:
            return "arrow.clockwise"
        case .unauthorizedTransaction:
            return "exclamationmark.shield.fill"
        case .serviceNotProvided:
            return "xmark.circle.fill"
        case .technicalError:
            return "wrench.and.screwdriver.fill"
        case .merchantError:
            return "building.2.fill"
        case .userError:
            return "person.fill.questionmark"
        case .fraud:
            return "shield.slash.fill"
        case .other:
            return "questionmark.circle.fill"
        }
    }
}

enum RefundStatus: String, CaseIterable, Codable {
    case pending = "Pending"
    case underReview = "Under Review"
    case approved = "Approved"
    case processing = "Processing"
    case completed = "Completed"
    case rejected = "Rejected"
    case cancelled = "Cancelled"
    
    var color: String {
        switch self {
        case .pending:
            return "orange"
        case .underReview:
            return "blue"
        case .approved:
            return "green"
        case .processing:
            return "purple"
        case .completed:
            return "green"
        case .rejected:
            return "red"
        case .cancelled:
            return "gray"
        }
    }
    
    var description: String {
        switch self {
        case .pending:
            return "Refund request has been submitted and is waiting for review"
        case .underReview:
            return "Refund request is being reviewed by our team"
        case .approved:
            return "Refund request has been approved and will be processed"
        case .processing:
            return "Refund is being processed and will be completed soon"
        case .completed:
            return "Refund has been successfully processed"
        case .rejected:
            return "Refund request has been rejected"
        case .cancelled:
            return "Refund request has been cancelled"
        }
    }
}

enum RefundMethod: String, CaseIterable, Codable {
    case originalMethod = "Original Payment Method"
    case bankAccount = "Bank Account"
    case wallet = "Wallet"
    case cash = "Cash"
    
    var icon: String {
        switch self {
        case .originalMethod:
            return "arrow.uturn.backward"
        case .bankAccount:
            return "building.columns.fill"
        case .wallet:
            return "wallet.pass.fill"
        case .cash:
            return "banknote.fill"
        }
    }
}

struct RefundAttachment: Identifiable, Codable, Hashable {
    let id: String
    let refundId: String
    let fileName: String
    let fileType: String
    let fileSize: Int
    let uploadedAt: Date
    let url: String
    
    init(
        id: String = UUID().uuidString,
        refundId: String,
        fileName: String,
        fileType: String,
        fileSize: Int,
        uploadedAt: Date = Date(),
        url: String
    ) {
        self.id = id
        self.refundId = refundId
        self.fileName = fileName
        self.fileType = fileType
        self.fileSize = fileSize
        self.uploadedAt = uploadedAt
        self.url = url
    }
}

struct RefundPolicy: Codable {
    let id: String
    let title: String
    let description: String
    let timeLimit: Int // in days
    let conditions: [String]
    let exceptions: [String]
    let lastUpdated: Date
    
    init(
        id: String = UUID().uuidString,
        title: String,
        description: String,
        timeLimit: Int,
        conditions: [String],
        exceptions: [String],
        lastUpdated: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.timeLimit = timeLimit
        self.conditions = conditions
        self.exceptions = exceptions
        self.lastUpdated = lastUpdated
    }
}

// MARK: - Refund Statistics

struct RefundStatistics: Codable {
    let totalRefunds: Int
    let totalAmount: Double
    let averageProcessingTime: Double // in hours
    let successRate: Double // percentage
    let topReasons: [RefundReasonCount]
    let monthlyTrend: [MonthlyRefundData]
    
    init(
        totalRefunds: Int,
        totalAmount: Double,
        averageProcessingTime: Double,
        successRate: Double,
        topReasons: [RefundReasonCount],
        monthlyTrend: [MonthlyRefundData]
    ) {
        self.totalRefunds = totalRefunds
        self.totalAmount = totalAmount
        self.averageProcessingTime = averageProcessingTime
        self.successRate = successRate
        self.topReasons = topReasons
        self.monthlyTrend = monthlyTrend
    }
}

struct RefundReasonCount: Codable {
    let reason: RefundReason
    let count: Int
    let percentage: Double
    
    init(reason: RefundReason, count: Int, percentage: Double) {
        self.reason = reason
        self.count = count
        self.percentage = percentage
    }
}

struct MonthlyRefundData: Codable {
    let month: String
    let year: Int
    let count: Int
    let amount: Double
    
    init(month: String, year: Int, count: Int, amount: Double) {
        self.month = month
        self.year = year
        self.count = count
        self.amount = amount
    }
}
