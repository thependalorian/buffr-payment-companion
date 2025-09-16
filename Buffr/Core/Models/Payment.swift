import Foundation

/// Payment model for transaction processing and management
struct Payment: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    let amount: Double
    let currency: String
    let type: PaymentType
    let status: PaymentStatus
    let method: PaymentMethod
    let recipient: PaymentRecipient
    let description: String
    let reference: String
    let fees: PaymentFees
    let metadata: [String: AnyCodable]
    let createdAt: Date
    let processedAt: Date?
    let completedAt: Date?
    let failedAt: Date?
    let failureReason: String?
    
    enum CodingKeys: String, CodingKey {
        case id, userId, amount, currency, type, status, method, recipient, description, reference, fees, metadata
        case createdAt = "created_at"
        case processedAt = "processed_at"
        case completedAt = "completed_at"
        case failedAt = "failed_at"
        case failureReason = "failure_reason"
    }
    
    var isCompleted: Bool {
        return status == .completed
    }
    
    var isFailed: Bool {
        return status == .failed
    }
    
    var isPending: Bool {
        return status == .pending
    }
    
    var totalAmount: Double {
        return amount + fees.total
    }
}

/// Types of payments
enum PaymentType: String, Codable, CaseIterable {
    case p2p = "p2p"
    case merchant = "merchant"
    case bill = "bill"
    case transfer = "transfer"
    case withdrawal = "withdrawal"
    case deposit = "deposit"
    case loan = "loan"
    case savings = "savings"
    case international = "international"
    case qr = "qr"
    case ussd = "ussd"
    
    var displayName: String {
        switch self {
        case .p2p: return "Peer to Peer"
        case .merchant: return "Merchant Payment"
        case .bill: return "Bill Payment"
        case .transfer: return "Transfer"
        case .withdrawal: return "Withdrawal"
        case .deposit: return "Deposit"
        case .loan: return "Loan Payment"
        case .savings: return "Savings"
        case .international: return "International Transfer"
        case .qr: return "QR Payment"
        case .ussd: return "USSD Payment"
        }
    }
    
    var icon: String {
        switch self {
        case .p2p: return "person.2"
        case .merchant: return "storefront"
        case .bill: return "doc.text"
        case .transfer: return "arrow.left.arrow.right"
        case .withdrawal: return "arrow.down"
        case .deposit: return "arrow.up"
        case .loan: return "banknote"
        case .savings: return "piggybank"
        case .international: return "globe"
        case .qr: return "qrcode"
        case .ussd: return "phone"
        }
    }
}

/// Payment status
enum PaymentStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
    case refunded = "refunded"
    case disputed = "disputed"
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .processing: return "Processing"
        case .completed: return "Completed"
        case .failed: return "Failed"
        case .cancelled: return "Cancelled"
        case .refunded: return "Refunded"
        case .disputed: return "Disputed"
        }
    }
    
    var color: String {
        switch self {
        case .pending: return "orange"
        case .processing: return "blue"
        case .completed: return "green"
        case .failed: return "red"
        case .cancelled: return "gray"
        case .refunded: return "purple"
        case .disputed: return "yellow"
        }
    }
}

/// Payment methods
enum PaymentMethod: String, Codable, CaseIterable {
    case wallet = "wallet"
    case bank = "bank"
    case card = "card"
    case mobile = "mobile"
    case cash = "cash"
    case crypto = "crypto"
    case voucher = "voucher"
    
    var displayName: String {
        switch self {
        case .wallet: return "Buffr Wallet"
        case .bank: return "Bank Transfer"
        case .card: return "Card"
        case .mobile: return "Mobile Money"
        case .cash: return "Cash"
        case .crypto: return "Cryptocurrency"
        case .voucher: return "Voucher"
        }
    }
    
    var icon: String {
        switch self {
        case .wallet: return "wallet.pass"
        case .bank: return "building.columns"
        case .card: return "creditcard"
        case .mobile: return "phone"
        case .cash: return "banknote"
        case .crypto: return "bitcoinsign"
        case .voucher: return "gift"
        }
    }
}

/// Payment recipient information
struct PaymentRecipient: Codable {
    let id: String?
    let name: String
    let phone: String?
    let email: String?
    let accountNumber: String?
    let bankCode: String?
    let type: RecipientType
    let isVerified: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, name, phone, email
        case accountNumber = "account_number"
        case bankCode = "bank_code"
        case type
        case isVerified = "is_verified"
    }
}

/// Types of recipients
enum RecipientType: String, Codable, CaseIterable {
    case user = "user"
    case merchant = "merchant"
    case bank = "bank"
    case biller = "biller"
    case international = "international"
    
    var displayName: String {
        switch self {
        case .user: return "User"
        case .merchant: return "Merchant"
        case .bank: return "Bank"
        case .biller: return "Biller"
        case .international: return "International"
        }
    }
}

/// Payment fees structure
struct PaymentFees: Codable {
    let processing: Double
    let network: Double
    let currency: Double
    let total: Double
    let currencyCode: String
    
    enum CodingKeys: String, CodingKey {
        case processing, network, currency, total
        case currencyCode = "currency_code"
    }
}

/// Payment request for initiating payments
struct PaymentRequest: Codable {
    let amount: Double
    let currency: String
    let type: PaymentType
    let method: PaymentMethod
    let recipient: PaymentRecipient
    let description: String
    let reference: String?
    let metadata: [String: AnyCodable]?
    let callbackUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case amount, currency, type, method, recipient, description, reference, metadata
        case callbackUrl = "callback_url"
    }
}

/// Payment response from processing
struct PaymentResponse: Codable {
    let paymentId: UUID
    let status: PaymentStatus
    let reference: String
    let fees: PaymentFees
    let totalAmount: Double
    let estimatedCompletion: Date?
    let trackingUrl: String?
    let message: String?
    
    enum CodingKeys: String, CodingKey {
        case paymentId = "payment_id"
        case status, reference, fees
        case totalAmount = "total_amount"
        case estimatedCompletion = "estimated_completion"
        case trackingUrl = "tracking_url"
        case message
    }
}

/// QR code payment data
struct QRPaymentData: Codable {
    let merchantId: String
    let merchantName: String
    let amount: Double?
    let currency: String
    let description: String
    let reference: String?
    let qrCode: String
    let expiresAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case merchantId = "merchant_id"
        case merchantName = "merchant_name"
        case amount, currency, description, reference
        case qrCode = "qr_code"
        case expiresAt = "expires_at"
    }
}

/// Bill payment information
struct BillPayment: Codable, Identifiable {
    let id: UUID
    let billerId: String
    let billerName: String
    let accountNumber: String
    let amount: Double
    let currency: String
    let dueDate: Date
    let description: String
    let reference: String
    let status: BillStatus
    let paidAt: Date?
    let paymentId: UUID?
    
    enum CodingKeys: String, CodingKey {
        case id, billerId = "biller_id"
        case billerName = "biller_name"
        case accountNumber = "account_number"
        case amount, currency
        case dueDate = "due_date"
        case description, reference, status
        case paidAt = "paid_at"
        case paymentId = "payment_id"
    }
}

/// Bill status
enum BillStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case paid = "paid"
    case overdue = "overdue"
    case cancelled = "cancelled"
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .paid: return "Paid"
        case .overdue: return "Overdue"
        case .cancelled: return "Cancelled"
        }
    }
}

/// Payment analytics
struct PaymentAnalytics: Codable {
    let totalPayments: Int
    let totalVolume: Double
    let averageAmount: Double
    let successRate: Double
    let paymentsByType: [PaymentType: Int]
    let paymentsByMethod: [PaymentMethod: Int]
    let monthlyTrend: [MonthlyPaymentData]
    let topRecipients: [RecipientAnalytics]
    
    enum CodingKeys: String, CodingKey {
        case totalPayments = "total_payments"
        case totalVolume = "total_volume"
        case averageAmount = "average_amount"
        case successRate = "success_rate"
        case paymentsByType = "payments_by_type"
        case paymentsByMethod = "payments_by_method"
        case monthlyTrend = "monthly_trend"
        case topRecipients = "top_recipients"
    }
}

/// Monthly payment data
struct MonthlyPaymentData: Codable {
    let month: String
    let year: Int
    let count: Int
    let volume: Double
    let averageAmount: Double
    
    enum CodingKeys: String, CodingKey {
        case month, year, count, volume
        case averageAmount = "average_amount"
    }
}

/// Recipient analytics
struct RecipientAnalytics: Codable {
    let recipient: PaymentRecipient
    let paymentCount: Int
    let totalAmount: Double
    let lastPayment: Date
    
    enum CodingKeys: String, CodingKey {
        case recipient
        case paymentCount = "payment_count"
        case totalAmount = "total_amount"
        case lastPayment = "last_payment"
    }
}
