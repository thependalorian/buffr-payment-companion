import Foundation
import CoreData

@objc(Wallet)
public class Wallet: NSManagedObject {
    
}

extension Wallet {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Wallet> {
        return NSFetchRequest<Wallet>(entityName: "Wallet")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var currency: String
    @NSManaged public var balance: NSDecimalNumber
    @NSManaged public var isDefault: Bool
    @NSManaged public var isActive: Bool
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
    @NSManaged public var fineractAccountId: Int64
    @NSManaged public var user: User?
    @NSManaged public var transactions: NSSet?
}

// MARK: Generated accessors for transactions
extension Wallet {
    @objc(addTransactionsObject:)
    @NSManaged public func addToTransactions(_ value: Transaction)
    
    @objc(removeTransactionsObject:)
    @NSManaged public func removeFromTransactions(_ value: Transaction)
    
    @objc(addTransactions:)
    @NSManaged public func addToTransactions(_ values: NSSet)
    
    @objc(removeTransactions:)
    @NSManaged public func removeFromTransactions(_ values: NSSet)
}

extension Wallet: Identifiable {
    
}

// MARK: - Wallet DTO for API communication
struct WalletDTO: Codable {
    let id: UUID
    let name: String
    let currency: String
    let balance: String
    let isDefault: Bool
    let isActive: Bool
    let createdAt: Date
    let updatedAt: Date
    let fineractAccountId: Int64
    
    enum CodingKeys: String, CodingKey {
        case id, name, currency, balance, isDefault, isActive, createdAt, updatedAt
        case fineractAccountId = "fineract_account_id"
    }
}

// MARK: - Wallet Creation Request
struct WalletCreationRequest: Codable {
    let name: String
    let currency: String
    let isDefault: Bool
    
    enum CodingKeys: String, CodingKey {
        case name, currency, isDefault
    }
}

// MARK: - Currency Model
struct Currency: Codable, Identifiable {
    let id = UUID()
    let code: String
    let name: String
    let symbol: String
    let exchangeRate: Decimal
    let isActive: Bool
    
    enum CodingKeys: String, CodingKey {
        case code, name, symbol, exchangeRate, isActive
    }
}

// MARK: - Exchange Rate Response
struct ExchangeRateResponse: Codable {
    let baseCurrency: String
    let rates: [String: Decimal]
    let timestamp: Date
    
    enum CodingKeys: String, CodingKey {
        case baseCurrency = "base_currency"
        case rates, timestamp
    }
}

// MARK: - Wallet Balance Update
struct WalletBalanceUpdate: Codable {
    let walletId: UUID
    let newBalance: String
    let transactionId: UUID
    let timestamp: Date
    
    enum CodingKeys: String, CodingKey {
        case walletId = "wallet_id"
        case newBalance = "new_balance"
        case transactionId = "transaction_id"
        case timestamp
    }
}

