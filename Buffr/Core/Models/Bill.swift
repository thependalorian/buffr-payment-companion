//
//  Bill.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Data model for bill management and payment tracking
//

import Foundation

struct Bill: Identifiable, Codable, Hashable {
    let id: String
    let type: BillType
    let provider: String
    let accountNumber: String
    var amount: Double
    let dueDate: Date
    var status: BillStatus
    var autoPayEnabled: Bool
    var autoPayMethod: PaymentMethod?
    var lastPaymentDate: Date?
    
    init(
        id: String = UUID().uuidString,
        type: BillType,
        provider: String,
        accountNumber: String,
        amount: Double,
        dueDate: Date,
        status: BillStatus = .pending,
        autoPayEnabled: Bool = false,
        autoPayMethod: PaymentMethod? = nil,
        lastPaymentDate: Date? = nil
    ) {
        self.id = id
        self.type = type
        self.provider = provider
        self.accountNumber = accountNumber
        self.amount = amount
        self.dueDate = dueDate
        self.status = status
        self.autoPayEnabled = autoPayEnabled
        self.autoPayMethod = autoPayMethod
        self.lastPaymentDate = lastPaymentDate
    }
}

enum BillType: String, CaseIterable, Codable {
    case electricity = "Electricity"
    case water = "Water"
    case internet = "Internet"
    case mobile = "Mobile"
    case insurance = "Insurance"
    case tv = "TV"
    case gas = "Gas"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .electricity:
            return "bolt.fill"
        case .water:
            return "drop.fill"
        case .internet:
            return "wifi"
        case .mobile:
            return "phone.fill"
        case .insurance:
            return "shield.fill"
        case .tv:
            return "tv.fill"
        case .gas:
            return "flame.fill"
        case .other:
            return "doc.fill"
        }
    }
    
    var color: String {
        switch self {
        case .electricity:
            return "yellow"
        case .water:
            return "blue"
        case .internet:
            return "purple"
        case .mobile:
            return "green"
        case .insurance:
            return "red"
        case .tv:
            return "orange"
        case .gas:
            return "pink"
        case .other:
            return "gray"
        }
    }
}

enum BillStatus: String, CaseIterable, Codable {
    case pending = "Pending"
    case paid = "Paid"
    case overdue = "Overdue"
    case cancelled = "Cancelled"
    
    var color: String {
        switch self {
        case .pending:
            return "orange"
        case .paid:
            return "green"
        case .overdue:
            return "red"
        case .cancelled:
            return "gray"
        }
    }
}

struct BillPayment: Identifiable, Codable, Hashable {
    let id: String
    let billId: String
    let billType: BillType
    let amount: Double
    let paymentMethod: PaymentMethod
    let status: PaymentStatus
    let timestamp: Date
    let referenceNumber: String
    let fees: Double
    
    init(
        id: String = UUID().uuidString,
        billId: String,
        billType: BillType,
        amount: Double,
        paymentMethod: PaymentMethod,
        status: PaymentStatus,
        timestamp: Date = Date(),
        referenceNumber: String,
        fees: Double = 0.0
    ) {
        self.id = id
        self.billId = billId
        self.billType = billType
        self.amount = amount
        self.paymentMethod = paymentMethod
        self.status = status
        self.timestamp = timestamp
        self.referenceNumber = referenceNumber
        self.fees = fees
    }
}

enum PaymentMethod: String, CaseIterable, Codable {
    case bankAccount = "Bank Account"
    case creditCard = "Credit Card"
    case debitCard = "Debit Card"
    case wallet = "Wallet"
    case cash = "Cash"
    
    var icon: String {
        switch self {
        case .bankAccount:
            return "building.columns.fill"
        case .creditCard:
            return "creditcard.fill"
        case .debitCard:
            return "creditcard"
        case .wallet:
            return "wallet.pass.fill"
        case .cash:
            return "banknote.fill"
        }
    }
}

enum PaymentStatus: String, CaseIterable, Codable {
    case pending = "Pending"
    case processing = "Processing"
    case completed = "Completed"
    case failed = "Failed"
    case cancelled = "Cancelled"
    
    var color: String {
        switch self {
        case .pending:
            return "orange"
        case .processing:
            return "blue"
        case .completed:
            return "green"
        case .failed:
            return "red"
        case .cancelled:
            return "gray"
        }
    }
}
