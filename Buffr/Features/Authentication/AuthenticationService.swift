//
//  AuthenticationService.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import LocalAuthentication
import Combine

// MARK: - Authentication Service
class AuthenticationService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var biometricType: LABiometryType = .none
    
    private let keychainService = KeychainService()
    private let apiClient = APIClient()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Biometric Properties
    var biometricIcon: String {
        switch biometricType {
        case .faceID:
            return "faceid"
        case .touchID:
            return "touchid"
        case .opticID:
            return "opticid"
        default:
            return "lock"
        }
    }
    
    // MARK: - Initialization
    init() {
        checkAuthenticationStatus()
        checkBiometricAvailability()
    }
    
    // MARK: - Authentication Methods
    
    /// Sign in with email and password
    func signIn(email: String, password: String) async throws {
        let request = SignInRequest(email: email, password: password)
        
        do {
            let response = try await apiClient.signIn(request)
            
            // Store tokens securely
            try keychainService.store(service: "buffr_auth", account: "access_token", data: response.accessToken.data(using: .utf8)!)
            try keychainService.store(service: "buffr_auth", account: "refresh_token", data: response.refreshToken.data(using: .utf8)!)
            
            // Update user state
            await MainActor.run {
                self.currentUser = response.user
                self.isAuthenticated = true
            }
            
            // Store user credentials for biometric authentication
            try keychainService.store(service: "buffr_credentials", account: email, data: password.data(using: .utf8)!)
            
        } catch {
            throw AuthenticationError.signInFailed(error.localizedDescription)
        }
    }
    
    /// Sign up with email and password
    func signUp(email: String, password: String) async throws {
        let request = SignUpRequest(email: email, password: password)
        
        do {
            let response = try await apiClient.signUp(request)
            
            // Store tokens securely
            try keychainService.store(service: "buffr_auth", account: "access_token", data: response.accessToken.data(using: .utf8)!)
            try keychainService.store(service: "buffr_auth", account: "refresh_token", data: response.refreshToken.data(using: .utf8)!)
            
            // Update user state
            await MainActor.run {
                self.currentUser = response.user
                self.isAuthenticated = true
            }
            
        } catch {
            throw AuthenticationError.signUpFailed(error.localizedDescription)
        }
    }
    
    /// Authenticate with biometric
    func authenticateWithBiometric() async throws {
        guard biometricType != .none else {
            throw AuthenticationError.biometricNotAvailable
        }
        
        let context = LAContext()
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            throw AuthenticationError.biometricNotAvailable
        }
        
        do {
            let result = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Use biometric authentication to access your Buffr account"
            )
            
            if result {
                // Retrieve stored credentials and sign in
                if let email = getStoredEmail(),
                   let passwordData = try? keychainService.retrieve(service: "buffr_credentials", account: email),
                   let password = String(data: passwordData, encoding: .utf8) {
                    try await signIn(email: email, password: password)
                } else {
                    throw AuthenticationError.biometricAuthenticationFailed
                }
            } else {
                throw AuthenticationError.biometricAuthenticationFailed
            }
        } catch {
            throw AuthenticationError.biometricAuthenticationFailed
        }
    }
    
    /// Sign out
    func signOut() async {
        // Clear stored tokens
        try? keychainService.delete(service: "buffr_auth", account: "access_token")
        try? keychainService.delete(service: "buffr_auth", account: "refresh_token")
        
        // Clear user credentials
        if let email = currentUser?.email {
            try? keychainService.delete(service: "buffr_credentials", account: email)
        }
        
        // Update state
        await MainActor.run {
            self.currentUser = nil
            self.isAuthenticated = false
        }
    }
    
    /// Refresh authentication token
    func refreshToken() async throws {
        guard let refreshTokenData = try? keychainService.retrieve(service: "buffr_auth", account: "refresh_token"),
              let refreshToken = String(data: refreshTokenData, encoding: .utf8) else {
            throw AuthenticationError.noRefreshToken
        }
        
        let request = RefreshTokenRequest(refreshToken: refreshToken)
        
        do {
            let response = try await apiClient.refreshToken(request)
            
            // Store new tokens
            try keychainService.store(service: "buffr_auth", account: "access_token", data: response.accessToken.data(using: .utf8)!)
            try keychainService.store(service: "buffr_auth", account: "refresh_token", data: response.refreshToken.data(using: .utf8)!)
            
        } catch {
            // If refresh fails, sign out user
            await signOut()
            throw AuthenticationError.tokenRefreshFailed
        }
    }
    
    // MARK: - Helper Methods
    
    /// Check if user is currently authenticated
    private func checkAuthenticationStatus() {
        if let _ = try? keychainService.retrieve(service: "buffr_auth", account: "access_token") {
            // Token exists, but we should validate it
            Task {
                do {
                    try await validateToken()
                } catch {
                    await signOut()
                }
            }
        }
    }
    
    /// Validate current token
    private func validateToken() async throws {
        // This would typically make an API call to validate the token
        // For now, we'll assume the token is valid if it exists
        await MainActor.run {
            self.isAuthenticated = true
        }
    }
    
    /// Check biometric availability
    func checkBiometricAvailability() {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            biometricType = context.biometryType
        } else {
            biometricType = .none
        }
    }
    
    /// Get stored email for biometric authentication
    private func getStoredEmail() -> String? {
        // This would typically retrieve the last signed-in email
        // For now, we'll return nil
        return nil
    }
    
    /// Get current access token
    func getAccessToken() -> String? {
        guard let tokenData = try? keychainService.retrieve(service: "buffr_auth", account: "access_token"),
              let token = String(data: tokenData, encoding: .utf8) else {
            return nil
        }
        return token
    }
}

// MARK: - Authentication Models
struct SignInRequest: Codable {
    let email: String
    let password: String
}

struct SignUpRequest: Codable {
    let email: String
    let password: String
    let firstName: String?
    let lastName: String?
}

struct RefreshTokenRequest: Codable {
    let refreshToken: String
}

struct AuthenticationResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let user: User
    let expiresIn: Int
}

// MARK: - Authentication Errors
enum AuthenticationError: LocalizedError {
    case signInFailed(String)
    case signUpFailed(String)
    case biometricNotAvailable
    case biometricAuthenticationFailed
    case noRefreshToken
    case tokenRefreshFailed
    case invalidCredentials
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .signInFailed(let message):
            return "Sign in failed: \(message)"
        case .signUpFailed(let message):
            return "Sign up failed: \(message)"
        case .biometricNotAvailable:
            return "Biometric authentication is not available on this device"
        case .biometricAuthenticationFailed:
            return "Biometric authentication failed. Please try again."
        case .noRefreshToken:
            return "No refresh token available. Please sign in again."
        case .tokenRefreshFailed:
            return "Token refresh failed. Please sign in again."
        case .invalidCredentials:
            return "Invalid email or password"
        case .networkError:
            return "Network error. Please check your connection and try again."
        }
    }
}

// MARK: - APIClient Extensions
extension APIClient {
    
    /// Sign in API call
    func signIn(_ request: SignInRequest) async throws -> AuthenticationResponse {
        let endpoint = APIEndpoint.signIn
        return try await performRequest(endpoint: endpoint, method: .POST, body: request, responseType: AuthenticationResponse.self)
    }
    
    /// Sign up API call
    func signUp(_ request: SignUpRequest) async throws -> AuthenticationResponse {
        let endpoint = APIEndpoint.signUp
        return try await performRequest(endpoint: endpoint, method: .POST, body: request, responseType: AuthenticationResponse.self)
    }
    
    /// Refresh token API call
    func refreshToken(_ request: RefreshTokenRequest) async throws -> AuthenticationResponse {
        let endpoint = APIEndpoint.refreshToken
        return try await performRequest(endpoint: endpoint, method: .POST, body: request, responseType: AuthenticationResponse.self)
    }
}

// MARK: - API Endpoints
extension APIEndpoint {
    static let signIn = APIEndpoint(path: "/auth/signin")
    static let signUp = APIEndpoint(path: "/auth/signup")
    static let refreshToken = APIEndpoint(path: "/auth/refresh")
}
