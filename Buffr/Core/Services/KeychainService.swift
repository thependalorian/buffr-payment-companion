import Foundation
import Security
import UIKit

// MARK: - Keychain Service Protocol
protocol KeychainServiceProtocol {
    func store(data: Data, for key: String) -> Bool
    func retrieve(for key: String) -> Data?
    func delete(for key: String) -> Bool
    func storeString(_ string: String, for key: String) -> Bool
    func retrieveString(for key: String) -> String?
    func storeToken(_ token: String, for key: String) -> Bool
    func retrieveToken(for key: String) -> String?
    func deleteAllTokens() -> Bool
}

// MARK: - Keychain Service Implementation
class KeychainService: KeychainServiceProtocol {
    private let service = "com.buffr.paymentcompanion"
    
    // MARK: - Data Storage
    func store(data: Data, for key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        // Delete any existing item first
        _ = delete(for: key)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    func retrieve(for key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess else {
            return nil
        }
        
        return result as? Data
    }
    
    func delete(for key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
    
    // MARK: - String Storage Convenience Methods
    func storeString(_ string: String, for key: String) -> Bool {
        guard let data = string.data(using: .utf8) else {
            return false
        }
        return store(data: data, for: key)
    }
    
    func retrieveString(for key: String) -> String? {
        guard let data = retrieve(for: key) else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }
    
    // MARK: - Token Management
    func storeToken(_ token: String, for key: String) -> Bool {
        return storeString(token, for: key)
    }
    
    func retrieveToken(for key: String) -> String? {
        return retrieveString(for: key)
    }
    
    func deleteAllTokens() -> Bool {
        let tokenKeys = [
            KeychainKeys.accessToken,
            KeychainKeys.refreshToken,
            KeychainKeys.fineractToken,
            KeychainKeys.biometricToken,
            KeychainKeys.pinHash
        ]
        
        return tokenKeys.allSatisfy { delete(for: $0) }
    }
}

// MARK: - Keychain Keys Constants
struct KeychainKeys {
    static let accessToken = "access_token"
    static let refreshToken = "refresh_token"
    static let fineractToken = "fineract_token"
    static let biometricToken = "biometric_token"
    static let pinHash = "pin_hash"
    static let encryptionKey = "encryption_key"
    static let userCredentials = "user_credentials"
    static let deepSeekAPIKey = "deepseek_api_key"
}

// MARK: - Secure Token Manager
class SecureTokenManager {
    private let keychainService: KeychainServiceProtocol
    
    init(keychainService: KeychainServiceProtocol) {
        self.keychainService = keychainService
    }
    
    // MARK: - Access Token Management
    func storeAccessToken(_ token: String) -> Bool {
        return keychainService.storeToken(token, for: KeychainKeys.accessToken)
    }
    
    func getAccessToken() -> String? {
        return keychainService.retrieveToken(for: KeychainKeys.accessToken)
    }
    
    func clearAccessToken() -> Bool {
        return keychainService.delete(for: KeychainKeys.accessToken)
    }
    
    // MARK: - Refresh Token Management
    func storeRefreshToken(_ token: String) -> Bool {
        return keychainService.storeToken(token, for: KeychainKeys.refreshToken)
    }
    
    func getRefreshToken() -> String? {
        return keychainService.retrieveToken(for: KeychainKeys.refreshToken)
    }
    
    func clearRefreshToken() -> Bool {
        return keychainService.delete(for: KeychainKeys.refreshToken)
    }
    
    // MARK: - Fineract Token Management
    func storeFineractToken(_ token: String) -> Bool {
        return keychainService.storeToken(token, for: KeychainKeys.fineractToken)
    }
    
    func getFineractToken() -> String? {
        return keychainService.retrieveToken(for: KeychainKeys.fineractToken)
    }
    
    func clearFineractToken() -> Bool {
        return keychainService.delete(for: KeychainKeys.fineractToken)
    }
    
    // MARK: - Biometric Token Management
    func storeBiometricToken(_ token: String) -> Bool {
        return keychainService.storeToken(token, for: KeychainKeys.biometricToken)
    }
    
    func getBiometricToken() -> String? {
        return keychainService.retrieveToken(for: KeychainKeys.biometricToken)
    }
    
    func clearBiometricToken() -> Bool {
        return keychainService.delete(for: KeychainKeys.biometricToken)
    }
    
    // MARK: - PIN Management
    func storePINHash(_ hash: String) -> Bool {
        return keychainService.storeToken(hash, for: KeychainKeys.pinHash)
    }
    
    func getPINHash() -> String? {
        return keychainService.retrieveToken(for: KeychainKeys.pinHash)
    }
    
    func clearPINHash() -> Bool {
        return keychainService.delete(for: KeychainKeys.pinHash)
    }
    
    // MARK: - User Credentials Management
    func storeUserCredentials(_ credentials: UserCredentials) -> Bool {
        do {
            let data = try JSONEncoder().encode(credentials)
            return keychainService.store(data: data, for: KeychainKeys.userCredentials)
        } catch {
            return false
        }
    }
    
    func getUserCredentials() -> UserCredentials? {
        guard let data = keychainService.retrieve(for: KeychainKeys.userCredentials) else {
            return nil
        }
        
        do {
            return try JSONDecoder().decode(UserCredentials.self, from: data)
        } catch {
            return nil
        }
    }
    
    func clearUserCredentials() -> Bool {
        return keychainService.delete(for: KeychainKeys.userCredentials)
    }
    
    // MARK: - DeepSeek API Key Management
    func storeDeepSeekAPIKey(_ apiKey: String) -> Bool {
        return keychainService.storeToken(apiKey, for: KeychainKeys.deepSeekAPIKey)
    }
    
    func getDeepSeekAPIKey() -> String? {
        return keychainService.retrieveToken(for: KeychainKeys.deepSeekAPIKey)
    }
    
    func clearDeepSeekAPIKey() -> Bool {
        return keychainService.delete(for: KeychainKeys.deepSeekAPIKey)
    }
    
    // MARK: - Clear All Data
    func clearAllSecureData() -> Bool {
        return keychainService.deleteAllTokens() &&
               clearUserCredentials() &&
               clearDeepSeekAPIKey()
    }
    
    // MARK: - Token Validation
    func isAccessTokenValid() -> Bool {
        guard let token = getAccessToken() else {
            return false
        }
        
        // Basic token validation - could be enhanced with JWT parsing
        return !token.isEmpty && token.count > 10
    }
    
    func areTokensExpired() -> Bool {
        // This would typically involve JWT token parsing to check expiration
        // For now, we'll implement a basic check
        guard getAccessToken() != nil else {
            return true
        }
        
        // Implement JWT expiration check here
        return false
    }
}

// MARK: - User Credentials Model
struct UserCredentials: Codable {
    let email: String
    let userId: String
    let fineractClientId: Int64?
    let lastLoginDate: Date
    let deviceId: String
    
    init(email: String, userId: String, fineractClientId: Int64? = nil) {
        self.email = email
        self.userId = userId
        self.fineractClientId = fineractClientId
        self.lastLoginDate = Date()
        self.deviceId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
    }
}

// MARK: - Keychain Error Handling
enum KeychainError: LocalizedError {
    case itemNotFound
    case duplicateItem
    case invalidData
    case unexpectedError(OSStatus)
    
    var errorDescription: String? {
        switch self {
        case .itemNotFound:
            return "The requested item was not found in the keychain"
        case .duplicateItem:
            return "An item with the same key already exists in the keychain"
        case .invalidData:
            return "The data provided is invalid"
        case .unexpectedError(let status):
            return "An unexpected keychain error occurred: \(status)"
        }
    }
}

// MARK: - Advanced Keychain Service with Error Handling
class AdvancedKeychainService: KeychainServiceProtocol {
    private let service = "com.buffr.paymentcompanion"
    
    func store(data: Data, for key: String) -> Bool {
        do {
            try storeWithError(data: data, for: key)
            return true
        } catch {
            print("Keychain store error: \(error)")
            return false
        }
    }
    
    func retrieve(for key: String) -> Data? {
        do {
            return try retrieveWithError(for: key)
        } catch {
            print("Keychain retrieve error: \(error)")
            return nil
        }
    }
    
    func delete(for key: String) -> Bool {
        do {
            try deleteWithError(for: key)
            return true
        } catch {
            print("Keychain delete error: \(error)")
            return false
        }
    }
    
    func storeString(_ string: String, for key: String) -> Bool {
        guard let data = string.data(using: .utf8) else {
            return false
        }
        return store(data: data, for: key)
    }
    
    func retrieveString(for key: String) -> String? {
        guard let data = retrieve(for: key) else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }
    
    func storeToken(_ token: String, for key: String) -> Bool {
        return storeString(token, for: key)
    }
    
    func retrieveToken(for key: String) -> String? {
        return retrieveString(for: key)
    }
    
    func deleteAllTokens() -> Bool {
        let tokenKeys = [
            KeychainKeys.accessToken,
            KeychainKeys.refreshToken,
            KeychainKeys.fineractToken,
            KeychainKeys.biometricToken,
            KeychainKeys.pinHash
        ]
        
        return tokenKeys.allSatisfy { delete(for: $0) }
    }
    
    // MARK: - Methods with Error Handling
    private func storeWithError(data: Data, for key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        // Delete any existing item first
        try? deleteWithError(for: key)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        
        switch status {
        case errSecSuccess:
            return
        case errSecDuplicateItem:
            throw KeychainError.duplicateItem
        default:
            throw KeychainError.unexpectedError(status)
        }
    }
    
    private func retrieveWithError(for key: String) throws -> Data {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        switch status {
        case errSecSuccess:
            guard let data = result as? Data else {
                throw KeychainError.invalidData
            }
            return data
        case errSecItemNotFound:
            throw KeychainError.itemNotFound
        default:
            throw KeychainError.unexpectedError(status)
        }
    }
    
    private func deleteWithError(for key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        switch status {
        case errSecSuccess, errSecItemNotFound:
            return
        default:
            throw KeychainError.unexpectedError(status)
        }
    }
}

