//
//  KeychainHelper.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-14.
//  Simple helper for AI chat API key management
//

import Foundation

class KeychainHelper {
    static let shared = KeychainHelper()
    private let keychainService: KeychainService
    private let tokenManager: SecureTokenManager
    
    private init() {
        self.keychainService = KeychainService()
        self.tokenManager = SecureTokenManager(keychainService: keychainService)
    }
    
    // MARK: - DeepSeek API Key Management
    func saveAPIKey(_ apiKey: String) -> Bool {
        return tokenManager.storeDeepSeekAPIKey(apiKey)
    }
    
    func getAPIKey() -> String? {
        return tokenManager.getDeepSeekAPIKey()
    }
    
    func clearAPIKey() -> Bool {
        return tokenManager.clearDeepSeekAPIKey()
    }
    
    // MARK: - Convenience Methods
    func hasAPIKey() -> Bool {
        return getAPIKey() != nil
    }
    
    func isAPIKeyValid() -> Bool {
        guard let apiKey = getAPIKey() else { return false }
        return !apiKey.isEmpty && apiKey.hasPrefix("sk-")
    }
}
