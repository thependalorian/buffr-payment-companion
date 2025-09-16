import Foundation
import CoreData

@objc(User)
public class User: NSManagedObject {
    
}

extension User {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<User> {
        return NSFetchRequest<User>(entityName: "User")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var email: String
    @NSManaged public var firstName: String
    @NSManaged public var lastName: String
    @NSManaged public var phoneNumber: String?
    @NSManaged public var dateOfBirth: Date?
    @NSManaged public var isVerified: Bool
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
    @NSManaged public var fineractClientId: Int64
    @NSManaged public var biometricEnabled: Bool
    @NSManaged public var wallets: NSSet?
    @NSManaged public var transactions: NSSet?
    @NSManaged public var loans: NSSet?
    @NSManaged public var savings: NSSet?
}

// MARK: Generated accessors for wallets
extension User {
    @objc(addWalletsObject:)
    @NSManaged public func addToWallets(_ value: Wallet)
    
    @objc(removeWalletsObject:)
    @NSManaged public func removeFromWallets(_ value: Wallet)
    
    @objc(addWallets:)
    @NSManaged public func addToWallets(_ values: NSSet)
    
    @objc(removeWallets:)
    @NSManaged public func removeFromWallets(_ values: NSSet)
}

// MARK: Generated accessors for transactions
extension User {
    @objc(addTransactionsObject:)
    @NSManaged public func addToTransactions(_ value: Transaction)
    
    @objc(removeTransactionsObject:)
    @NSManaged public func removeFromTransactions(_ value: Transaction)
    
    @objc(addTransactions:)
    @NSManaged public func addToTransactions(_ values: NSSet)
    
    @objc(removeTransactions:)
    @NSManaged public func removeFromTransactions(_ values: NSSet)
}

// MARK: Generated accessors for loans
extension User {
    @objc(addLoansObject:)
    @NSManaged public func addToLoans(_ value: Loan)
    
    @objc(removeLoansObject:)
    @NSManaged public func removeFromLoans(_ value: Loan)
    
    @objc(addLoans:)
    @NSManaged public func addToLoans(_ values: NSSet)
    
    @objc(removeLoans:)
    @NSManaged public func removeFromLoans(_ values: NSSet)
}

// MARK: Generated accessors for savings
extension User {
    @objc(addSavingsObject:)
    @NSManaged public func addToSavings(_ value: Savings)
    
    @objc(removeSavingsObject:)
    @NSManaged public func removeFromSavings(_ value: Savings)
    
    @objc(addSavings:)
    @NSManaged public func addToSavings(_ values: NSSet)
    
    @objc(removeSavings:)
    @NSManaged public func removeFromSavings(_ values: NSSet)
}

extension User: Identifiable {
    
}

// MARK: - User DTO for API communication
struct UserDTO: Codable {
    let id: UUID
    let email: String
    let firstName: String
    let lastName: String
    let phoneNumber: String?
    let dateOfBirth: Date?
    let isVerified: Bool
    let createdAt: Date
    let updatedAt: Date
    let fineractClientId: Int64
    let biometricEnabled: Bool
    
    enum CodingKeys: String, CodingKey {
        case id, email, firstName, lastName, phoneNumber, dateOfBirth, isVerified, createdAt, updatedAt
        case fineractClientId = "fineract_client_id"
        case biometricEnabled = "biometric_enabled"
    }
}

// MARK: - User Registration Request
struct UserRegistrationRequest: Codable {
    let email: String
    let password: String
    let firstName: String
    let lastName: String
    let phoneNumber: String
    let dateOfBirth: Date
    let country: String
    let preferredLanguage: String
    
    enum CodingKeys: String, CodingKey {
        case email, password, firstName, lastName, phoneNumber, dateOfBirth, country
        case preferredLanguage = "preferred_language"
    }
}

// MARK: - User Login Request
struct UserLoginRequest: Codable {
    let email: String
    let password: String
    let biometricToken: String?
    
    enum CodingKeys: String, CodingKey {
        case email, password
        case biometricToken = "biometric_token"
    }
}

// MARK: - Authentication Response
struct AuthenticationResponse: Codable {
    let user: UserDTO
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int
    
    enum CodingKeys: String, CodingKey {
        case user
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
    }
}

