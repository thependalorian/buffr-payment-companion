/**
 * Digital Receipt Core Data Model
 * Represents a digital receipt for transactions
 */

import Foundation
import CoreData

@objc(DigitalReceipt)
public class DigitalReceipt: NSManagedObject {
    
}

extension DigitalReceipt {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<DigitalReceipt> {
        return NSFetchRequest<DigitalReceipt>(entityName: "DigitalReceipt")
    }
    
    // MARK: - Core Properties
    @NSManaged public var id: UUID
    @NSManaged public var receiptNumber: String
    @NSManaged public var transactionId: UUID?
    @NSManaged public var userId: String
    @NSManaged public var merchantName: String
    @NSManaged public var merchantAddress: String?
    @NSManaged public var merchantPhone: String?
    @NSManaged public var merchantEmail: String?
    @NSManaged public var merchantVATNumber: String?
    @NSManaged public var transactionDate: Date
    @NSManaged public var totalAmount: Double
    @NSManaged public var currency: String
    @NSManaged public var paymentMethod: String
    @NSManaged public var referenceNumber: String?
    @NSManaged public var status: String // "completed", "pending", "failed", "refunded"
    
    // MARK: - Receipt Items
    @NSManaged public var items: NSSet?
    
    // MARK: - Tax Information
    @NSManaged public var subtotal: Double
    @NSManaged public var taxAmount: Double
    @NSManaged public var taxRate: Double
    @NSManaged public var discountAmount: Double
    @NSManaged public var serviceCharge: Double
    
    // MARK: - Digital Receipt Specific
    @NSManaged public var receiptType: String // "purchase", "refund", "exchange", "void"
    @NSManaged public var originalReceiptId: UUID? // For refunds/exchanges
    @NSManaged public var qrCodeData: String?
    @NSManaged public var barcodeData: String?
    @NSManaged public var digitalSignature: String?
    @NSManaged public var verificationHash: String?
    
    // MARK: - Customer Information
    @NSManaged public var customerName: String?
    @NSManaged public var customerEmail: String?
    @NSManaged public var customerPhone: String?
    @NSManaged public var customerAddress: String?
    
    // MARK: - Additional Information
    @NSManaged public var notes: String?
    @NSManaged public var termsAndConditions: String?
    @NSManaged public var returnPolicy: String?
    @NSManaged public var warrantyInfo: String?
    
    // MARK: - Timestamps
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
    @NSManaged public var expiresAt: Date?
    
    // MARK: - Sharing and Access
    @NSManaged public var isShared: Bool
    @NSManaged public var shareCount: Int32
    @NSManaged public var lastSharedAt: Date?
    @NSManaged public var accessCount: Int32
    @NSManaged public var lastAccessedAt: Date?
    
    // MARK: - Attachments
    @NSManaged public var attachments: NSSet?
    
    // MARK: - Relationships
    @NSManaged public var user: User?
    @NSManaged public var transaction: Transaction?
    @NSManaged public var relatedReceipts: NSSet?
}

// MARK: - Generated accessors for items
extension DigitalReceipt {
    
    @objc(addItemsObject:)
    @NSManaged public func addToItems(_ value: ReceiptItem)
    
    @objc(removeItemsObject:)
    @NSManaged public func removeFromItems(_ value: ReceiptItem)
    
    @objc(addItems:)
    @NSManaged public func addToItems(_ values: NSSet)
    
    @objc(removeItems:)
    @NSManaged public func removeFromItems(_ values: NSSet)
}

// MARK: - Generated accessors for attachments
extension DigitalReceipt {
    
    @objc(addAttachmentsObject:)
    @NSManaged public func addToAttachments(_ value: ReceiptAttachment)
    
    @objc(removeAttachmentsObject:)
    @NSManaged public func removeFromAttachments(_ value: ReceiptAttachment)
    
    @objc(addAttachments:)
    @NSManaged public func addToAttachments(_ values: NSSet)
    
    @objc(removeAttachments:)
    @NSManaged public func removeFromAttachments(_ values: NSSet)
}

// MARK: - Generated accessors for relatedReceipts
extension DigitalReceipt {
    
    @objc(addRelatedReceiptsObject:)
    @NSManaged public func addToRelatedReceipts(_ value: DigitalReceipt)
    
    @objc(removeRelatedReceiptsObject:)
    @NSManaged public func removeFromRelatedReceipts(_ value: DigitalReceipt)
    
    @objc(addRelatedReceipts:)
    @NSManaged public func addToRelatedReceipts(_ values: NSSet)
    
    @objc(removeRelatedReceipts:)
    @NSManaged public func removeFromRelatedReceipts(_ values: NSSet)
}

// MARK: - Convenience Methods
extension DigitalReceipt {
    
    /// Returns the receipt items as an array
    public var receiptItems: [ReceiptItem] {
        return items?.allObjects as? [ReceiptItem] ?? []
    }
    
    /// Returns the receipt attachments as an array
    public var receiptAttachments: [ReceiptAttachment] {
        return attachments?.allObjects as? [ReceiptAttachment] ?? []
    }
    
    /// Returns related receipts as an array
    public var relatedReceiptsArray: [DigitalReceipt] {
        return relatedReceipts?.allObjects as? [DigitalReceipt] ?? []
    }
    
    /// Calculates the total number of items
    public var totalItems: Int {
        return receiptItems.reduce(0) { $0 + Int($1.quantity) }
    }
    
    /// Returns formatted total amount
    public var formattedTotalAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: totalAmount)) ?? "N$\(String(format: "%.2f", totalAmount))"
    }
    
    /// Returns formatted subtotal
    public var formattedSubtotal: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: subtotal)) ?? "N$\(String(format: "%.2f", subtotal))"
    }
    
    /// Returns formatted tax amount
    public var formattedTaxAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: taxAmount)) ?? "N$\(String(format: "%.2f", taxAmount))"
    }
    
    /// Returns formatted discount amount
    public var formattedDiscountAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: discountAmount)) ?? "N$\(String(format: "%.2f", discountAmount))"
    }
    
    /// Returns formatted transaction date
    public var formattedTransactionDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: transactionDate)
    }
    
    /// Returns formatted transaction date (date only)
    public var formattedTransactionDateOnly: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        return formatter.string(from: transactionDate)
    }
    
    /// Returns formatted transaction time
    public var formattedTransactionTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: transactionDate)
    }
    
    /// Checks if the receipt is expired
    public var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }
    
    /// Checks if the receipt can be shared
    public var canBeShared: Bool {
        return status == "completed" && !isExpired
    }
    
    /// Returns the receipt status as an enum
    public var receiptStatus: ReceiptStatus {
        return ReceiptStatus(rawValue: status) ?? .completed
    }
    
    /// Returns the receipt type as an enum
    public var receiptTypeEnum: ReceiptType {
        return ReceiptType(rawValue: receiptType) ?? .purchase
    }
    
    /// Returns the payment method as an enum
    public var paymentMethodEnum: PaymentMethod {
        return PaymentMethod(rawValue: paymentMethod) ?? .buffrWallet
    }
}

// MARK: - Supporting Enums
public enum ReceiptStatus: String, CaseIterable, Codable {
    case completed = "completed"
    case pending = "pending"
    case failed = "failed"
    case refunded = "refunded"
    case cancelled = "cancelled"
    case void = "void"
    
    public var displayName: String {
        switch self {
        case .completed:
            return "Completed"
        case .pending:
            return "Pending"
        case .failed:
            return "Failed"
        case .refunded:
            return "Refunded"
        case .cancelled:
            return "Cancelled"
        case .void:
            return "Void"
        }
    }
    
    public var color: String {
        switch self {
        case .completed:
            return "green"
        case .pending:
            return "orange"
        case .failed:
            return "red"
        case .refunded:
            return "blue"
        case .cancelled:
            return "gray"
        case .void:
            return "black"
        }
    }
}

public enum ReceiptType: String, CaseIterable, Codable {
    case purchase = "purchase"
    case refund = "refund"
    case exchange = "exchange"
    case void = "void"
    case partialRefund = "partial_refund"
    
    public var displayName: String {
        switch self {
        case .purchase:
            return "Purchase"
        case .refund:
            return "Refund"
        case .exchange:
            return "Exchange"
        case .void:
            return "Void"
        case .partialRefund:
            return "Partial Refund"
        }
    }
    
    public var icon: String {
        switch self {
        case .purchase:
            return "cart.fill"
        case .refund:
            return "arrow.uturn.backward.circle.fill"
        case .exchange:
            return "arrow.triangle.2.circlepath.circle.fill"
        case .void:
            return "xmark.circle.fill"
        case .partialRefund:
            return "arrow.uturn.backward.circle"
        }
    }
}

public enum PaymentMethod: String, CaseIterable, Codable {
    case buffrWallet = "buffr_wallet"
    case bankTransfer = "bank_transfer"
    case mobileMoney = "mobile_money"
    case cash = "cash"
    case card = "card"
    case qrCode = "qr_code"
    case namPay = "nampay"
    case namSwitch = "namswitch"
    
    public var displayName: String {
        switch self {
        case .buffrWallet:
            return "Buffr Wallet"
        case .bankTransfer:
            return "Bank Transfer"
        case .mobileMoney:
            return "Mobile Money"
        case .cash:
            return "Cash"
        case .card:
            return "Card"
        case .qrCode:
            return "QR Code"
        case .namPay:
            return "NamPay"
        case .namSwitch:
            return "NamSwitch"
        }
    }
    
    public var icon: String {
        switch self {
        case .buffrWallet:
            return "wallet.pass.fill"
        case .bankTransfer:
            return "building.columns.fill"
        case .mobileMoney:
            return "phone.fill"
        case .cash:
            return "banknote.fill"
        case .card:
            return "creditcard.fill"
        case .qrCode:
            return "qrcode"
        case .namPay:
            return "network"
        case .namSwitch:
            return "network"
        }
    }
}
