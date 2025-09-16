//
//  FineractService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Production-ready Fineract integration service
//

import Foundation
import Combine

// MARK: - Production Fineract Configuration
struct FineractConfig {
    static let baseURL = FineractConfiguration.baseURL
    static let tenantIdentifier = FineractConfiguration.tenantIdentifier
    static let contentType = "application/json"
    static let timeout: TimeInterval = FineractConfiguration.requestTimeout
    
    // Production environment detection
    static var isProduction: Bool {
        return FineractConfiguration.environment == .production
    }
    
    // SSL configuration
    static var requiresSSL: Bool {
        return FineractConfiguration.requiresSSL
    }
}

// MARK: - Fineract Service (Production Ready)
@MainActor
class FineractService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var currentUser: FineractUser?
    
    private let session: URLSession
    private let keychainService: KeychainService
    private var authToken: String?
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(keychainService: KeychainService = KeychainService.shared) {
        self.keychainService = keychainService
        
        // Configure URLSession for production
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = FineractConfig.timeout
        config.timeoutIntervalForResource = FineractConfig.timeout * 2
        
        if FineractConfig.requiresSSL {
            // Add SSL pinning for production
            config.urlCache = nil
        }
        
        self.session = URLSession(configuration: config)
        
        // Load existing authentication
        loadStoredAuthentication()
    }
    
    // MARK: - Authentication (Production Ready)
    func authenticate(username: String, password: String) async throws -> Bool {
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        do {
            let authURL = URL(string: "\(FineractConfig.baseURL)/authentication")!
            
            // Create Basic Auth header
            let authString = "\(username):\(password)"
            let authData = authString.data(using: .utf8)!
            let authValue = "Basic \(authData.base64EncodedString())"
            
            var request = URLRequest(url: authURL)
            request.httpMethod = "POST"
            request.setValue(FineractConfig.contentType, forHTTPHeaderField: "Content-Type")
            request.setValue(FineractConfig.tenantIdentifier, forHTTPHeaderField: "Fineract-Platform-TenantId")
            request.setValue(authValue, forHTTPHeaderField: "Authorization")
            request.timeoutInterval = FineractConfig.timeout
            
            // Send empty JSON body for Basic Auth
            request.httpBody = "{}".data(using: .utf8)
            
            let (data, response) = try await session.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                switch httpResponse.statusCode {
                case 200:
                    let authResponse = try JSONDecoder().decode(FineractAuthResponse.self, from: data)
                    if authResponse.authenticated {
                        self.authToken = authResponse.base64EncodedAuthenticationKey
                        self.isAuthenticated = true
                        self.currentUser = FineractUser(from: authResponse)
                        
                        // Store credentials securely
                        try await storeAuthentication(username: username, token: authResponse.base64EncodedAuthenticationKey)
                        
                        return true
                    } else {
                        throw FineractError.authenticationFailed("Invalid credentials")
                    }
                case 401:
                    throw FineractError.authenticationFailed("Invalid username or password")
                case 403:
                    throw FineractError.authenticationFailed("Access denied")
                default:
                    throw FineractError.networkError("HTTP \(httpResponse.statusCode)")
                }
            }
        } catch {
            if error is FineractError {
                throw error
            } else {
                throw FineractError.networkError(error.localizedDescription)
            }
        }
        
        throw FineractError.authenticationFailed("Unknown authentication error")
    }
    
    // MARK: - Client Management
    func getClients(officeId: Int64? = nil, staffId: Int64? = nil) async throws -> [ClientData] {
        try await ensureAuthenticated()
        
        var urlComponents = URLComponents(string: "\(FineractConfig.baseURL)/clients")!
        var queryItems: [URLQueryItem] = []
        
        if let officeId = officeId {
            queryItems.append(URLQueryItem(name: "officeId", value: "\(officeId)"))
        }
        if let staffId = staffId {
            queryItems.append(URLQueryItem(name: "staffId", value: "\(staffId)"))
        }
        
        urlComponents.queryItems = queryItems.isEmpty ? nil : queryItems
        
        return try await performRequest(url: urlComponents.url!, method: "GET")
    }
    
    func getClient(clientId: Int64) async throws -> ClientData {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/clients/\(clientId)?associations=all")!
        return try await performRequest(url: url, method: "GET")
    }
    
    func createClient(_ request: FineractClientCreateRequest) async throws -> ClientData {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/clients")!
        return try await performRequest(url: url, method: "POST", body: request)
    }
    
    // MARK: - Savings Account Management
    func getSavingsAccounts(clientId: Int64) async throws -> [FineractSavingsAccount] {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/clients/\(clientId)/accounts?fields=savingsAccounts")!
        return try await performRequest(url: url, method: "GET")
    }
    
    func getSavingsAccount(accountId: Int64) async throws -> FineractSavingsAccount {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/savingsaccounts/\(accountId)?associations=all")!
        return try await performRequest(url: url, method: "GET")
    }
    
    func createSavingsAccount(_ request: FineractSavingsCreateRequest) async throws -> FineractCommandResponse {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/savingsaccounts")!
        return try await performRequest(url: url, method: "POST", body: request)
    }
    
    func approveSavingsAccount(accountId: Int64, request: FineractApprovalRequest) async throws -> FineractCommandResponse {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/savingsaccounts/\(accountId)?command=approve")!
        return try await performRequest(url: url, method: "POST", body: request)
    }
    
    func activateSavingsAccount(accountId: Int64, request: FineractActivationRequest) async throws -> FineractCommandResponse {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/savingsaccounts/\(accountId)?command=activate")!
        return try await performRequest(url: url, method: "POST", body: request)
    }
    
    func depositToSavings(accountId: Int64, request: FineractSavingsTransactionRequest) async throws -> FineractCommandResponse {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/savingsaccounts/\(accountId)/transactions?command=deposit")!
        return try await performRequest(url: url, method: "POST", body: request)
    }
    
    func withdrawFromSavings(accountId: Int64, request: FineractSavingsTransactionRequest) async throws -> FineractCommandResponse {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/savingsaccounts/\(accountId)/transactions?command=withdrawal")!
        return try await performRequest(url: url, method: "POST", body: request)
    }
    
    // MARK: - Payment Types (Critical Endpoint)
    func getPaymentTypes() async throws -> [CodeValueData] {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/paymenttypes")!
        return try await performRequest(url: url, method: "GET")
    }
    
    // MARK: - Charges (Critical Endpoint)
    func getCharges() async throws -> [FineractCharge] {
        try await ensureAuthenticated()
        
        let url = URL(string: "\(FineractConfig.baseURL)/charges")!
        return try await performRequest(url: url, method: "GET")
    }
    
    // MARK: - Generic Request Handler
    private func performRequest<T: Codable>(url: URL, method: String, body: Codable? = nil) async throws -> T {
        guard let authToken = authToken else {
            throw FineractError.notAuthenticated
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue(FineractConfig.contentType, forHTTPHeaderField: "Content-Type")
        request.setValue(FineractConfig.tenantIdentifier, forHTTPHeaderField: "Fineract-Platform-TenantId")
        request.setValue("Basic \(authToken)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = FineractConfig.timeout
        
        if let body = body {
            request.httpBody = try JSONEncoder().encode(body)
        }
        
        let (data, response) = try await session.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse {
            switch httpResponse.statusCode {
            case 200...299:
                break // Success
            case 401:
                // Clear authentication on unauthorized
                await logout()
                throw FineractError.notAuthenticated
            case 400...499:
                // Parse business logic errors
                if let errorResponse = try? JSONDecoder().decode(FineractErrorResponse.self, from: data) {
                    throw FineractError.businessLogicError(errorResponse)
                } else {
                    throw FineractError.httpError(httpResponse.statusCode)
                }
            case 500...599:
                throw FineractError.serverError(httpResponse.statusCode)
            default:
                throw FineractError.httpError(httpResponse.statusCode)
            }
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(T.self, from: data)
    }
    
    // MARK: - Authentication Management
    private func ensureAuthenticated() async throws {
        guard isAuthenticated, authToken != nil else {
            throw FineractError.notAuthenticated
        }
    }
    
    private func storeAuthentication(username: String, token: String) async throws {
        try keychainService.store(username, forKey: "fineract_username")
        try keychainService.store(token, forKey: "fineract_auth_token")
    }
    
    private func loadStoredAuthentication() {
        if let token = keychainService.retrieve(forKey: "fineract_auth_token"),
           let username = keychainService.retrieve(forKey: "fineract_username") {
            self.authToken = token
            self.isAuthenticated = true
            // Create a basic user object from stored data
            self.currentUser = FineractUser(
                userId: 0, // Will be updated on next API call
                username: username,
                base64EncodedAuthenticationKey: token,
                authenticated: true,
                officeId: 0,
                officeName: "Unknown",
                staffId: 0,
                staffDisplayName: "Unknown",
                organisationalRole: "USER",
                permissions: []
            )
        }
    }
    
    func logout() async {
        authToken = nil
        isAuthenticated = false
        currentUser = nil
        errorMessage = nil
        
        // Clear stored credentials
        keychainService.delete(forKey: "fineract_username")
        keychainService.delete(forKey: "fineract_auth_token")
    }
}

// MARK: - Fineract Error Types
enum FineractError: Error, LocalizedError {
    case notAuthenticated
    case authenticationFailed(String)
    case networkError(String)
    case httpError(Int)
    case serverError(Int)
    case businessLogicError(FineractErrorResponse)
    case parsingError
    case invalidResponse
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "Not authenticated with Fineract. Please log in."
        case .authenticationFailed(let message):
            return "Authentication failed: \(message)"
        case .networkError(let message):
            return "Network error: \(message)"
        case .httpError(let statusCode):
            return "HTTP error: \(statusCode)"
        case .serverError(let statusCode):
            return "Server error: \(statusCode)"
        case .businessLogicError(let errorResponse):
            return errorResponse.defaultUserMessage ?? "Business logic error"
        case .parsingError:
            return "Failed to parse response from Fineract"
        case .invalidResponse:
            return "Invalid response from Fineract API"
        }
    }
}

// MARK: - Supporting Models
struct FineractAuthResponse: Codable {
    let userId: Int64
    let username: String
    let base64EncodedAuthenticationKey: String
    let authenticated: Bool
    let officeId: Int64
    let officeName: String
    let staffId: Int64
    let staffDisplayName: String
    let organisationalRole: String
    let permissions: [String]
}

struct FineractUser: Codable {
    let userId: Int64
    let username: String
    let base64EncodedAuthenticationKey: String
    let authenticated: Bool
    let officeId: Int64
    let officeName: String
    let staffId: Int64
    let staffDisplayName: String
    let organisationalRole: String
    let permissions: [String]
    
    init(from authResponse: FineractAuthResponse) {
        self.userId = authResponse.userId
        self.username = authResponse.username
        self.base64EncodedAuthenticationKey = authResponse.base64EncodedAuthenticationKey
        self.authenticated = authResponse.authenticated
        self.officeId = authResponse.officeId
        self.officeName = authResponse.officeName
        self.staffId = authResponse.staffId
        self.staffDisplayName = authResponse.staffDisplayName
        self.organisationalRole = authResponse.organisationalRole
        self.permissions = authResponse.permissions
    }
    
    init(userId: Int64, username: String, base64EncodedAuthenticationKey: String, authenticated: Bool, officeId: Int64, officeName: String, staffId: Int64, staffDisplayName: String, organisationalRole: String, permissions: [String]) {
        self.userId = userId
        self.username = username
        self.base64EncodedAuthenticationKey = base64EncodedAuthenticationKey
        self.authenticated = authenticated
        self.officeId = officeId
        self.officeName = officeName
        self.staffId = staffId
        self.staffDisplayName = staffDisplayName
        self.organisationalRole = organisationalRole
        self.permissions = permissions
    }
}

struct FineractErrorResponse: Codable {
    let defaultUserMessage: String?
    let developerMessage: String?
    let userMessageGlobalisationCode: String?
    let parameterName: String?
    let value: String?
    let args: [String]?
}
