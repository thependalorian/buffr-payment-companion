import Foundation
import Combine

// MARK: - Token Manager Protocol
protocol TokenManagerProtocol {
    var accessToken: String? { get }
    var refreshToken: String? { get }
    var isAuthenticated: Bool { get }
    
    func setTokens(accessToken: String, refreshToken: String)
    func clearTokens()
    func refreshAccessToken() -> AnyPublisher<String, Error>
    func validateToken() -> AnyPublisher<Bool, Error>
}

// MARK: - Token Manager Implementation
class TokenManager: TokenManagerProtocol, ObservableObject {
    private let keychainService: KeychainServiceProtocol
    private let networkService: NetworkServiceProtocol
    private let apiClient: APIClientProtocol
    
    @Published var accessToken: String?
    @Published var refreshToken: String?
    @Published var isAuthenticated: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init(keychainService: KeychainServiceProtocol, networkService: NetworkServiceProtocol, apiClient: APIClientProtocol) {
        self.keychainService = keychainService
        self.networkService = networkService
        self.apiClient = apiClient
        
        loadTokensFromKeychain()
    }
    
    // MARK: - Token Management
    func setTokens(accessToken: String, refreshToken: String) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.isAuthenticated = true
        
        // Store in keychain
        _ = keychainService.storeToken(accessToken, for: KeychainKeys.accessToken)
        _ = keychainService.storeToken(refreshToken, for: KeychainKeys.refreshToken)
    }
    
    func clearTokens() {
        accessToken = nil
        refreshToken = nil
        isAuthenticated = false
        
        // Clear from keychain
        _ = keychainService.delete(for: KeychainKeys.accessToken)
        _ = keychainService.delete(for: KeychainKeys.refreshToken)
    }
    
    func refreshAccessToken() -> AnyPublisher<String, Error> {
        guard let refreshToken = refreshToken else {
            return Fail(error: TokenManagerError.noRefreshToken)
                .eraseToAnyPublisher()
        }
        
        let endpoint = APIEndpoint(
            baseURL: ProcessInfo.processInfo.environment["BUFFR_API_BASE_URL"] ?? "https://api.buffr.ai",
            path: "/auth/refresh",
            method: .POST,
            headers: ["Content-Type": "application/json"],
            body: try? JSONEncoder().encode(["refresh_token": refreshToken]),
            queryParameters: nil
        )
        
        return networkService.request(endpoint)
            .decode(type: TokenRefreshResponse.self, decoder: JSONDecoder())
            .map { [weak self] response in
                self?.setTokens(accessToken: response.accessToken, refreshToken: response.refreshToken)
                return response.accessToken
            }
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return TokenManagerError.networkError(networkError)
                }
                return TokenManagerError.refreshFailed(error)
            }
            .eraseToAnyPublisher()
    }
    
    func validateToken() -> AnyPublisher<Bool, Error> {
        guard let accessToken = accessToken else {
            return Just(false)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        
        let endpoint = APIEndpoint(
            baseURL: ProcessInfo.processInfo.environment["BUFFR_API_BASE_URL"] ?? "https://api.buffr.ai",
            path: "/auth/validate",
            method: .GET,
            headers: ["Authorization": "Bearer \(accessToken)"],
            body: nil,
            queryParameters: nil
        )
        
        return networkService.request(endpoint)
            .map { _ in true }
            .catch { error -> AnyPublisher<Bool, Error> in
                if case .unauthorized = error as? NetworkError {
                    return Just(false)
                        .setFailureType(to: Error.self)
                        .eraseToAnyPublisher()
                }
                return Fail(error: error)
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Private Methods
    private func loadTokensFromKeychain() {
        accessToken = keychainService.retrieveToken(for: KeychainKeys.accessToken)
        refreshToken = keychainService.retrieveToken(for: KeychainKeys.refreshToken)
        isAuthenticated = accessToken != nil && refreshToken != nil
    }
    
    private func isTokenExpired(_ token: String) -> Bool {
        // Basic JWT token expiration check
        // In a real implementation, you would decode the JWT and check the exp claim
        return false
    }
}

// MARK: - Token Manager Errors
enum TokenManagerError: LocalizedError {
    case noRefreshToken
    case refreshFailed(Error)
    case networkError(NetworkError)
    case invalidToken
    
    var errorDescription: String? {
        switch self {
        case .noRefreshToken:
            return "No refresh token available"
        case .refreshFailed(let error):
            return "Token refresh failed: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidToken:
            return "Invalid or expired token"
        }
    }
}

// MARK: - Token Refresh Response
struct TokenRefreshResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int?
    let tokenType: String?
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn = "expires_in"
        case tokenType = "token_type"
    }
}

// MARK: - JWT Token Utilities
struct JWTToken {
    let header: [String: Any]
    let payload: [String: Any]
    let signature: String
    
    init?(from tokenString: String) {
        let components = tokenString.components(separatedBy: ".")
        guard components.count == 3 else { return nil }
        
        // Decode header
        guard let headerData = Data(base64Encoded: components[0]),
              let header = try? JSONSerialization.jsonObject(with: headerData) as? [String: Any] else {
            return nil
        }
        
        // Decode payload
        guard let payloadData = Data(base64Encoded: components[1]),
              let payload = try? JSONSerialization.jsonObject(with: payloadData) as? [String: Any] else {
            return nil
        }
        
        self.header = header
        self.payload = payload
        self.signature = components[2]
    }
    
    var isExpired: Bool {
        guard let exp = payload["exp"] as? TimeInterval else { return true }
        return Date().timeIntervalSince1970 >= exp
    }
    
    var expiresAt: Date? {
        guard let exp = payload["exp"] as? TimeInterval else { return nil }
        return Date(timeIntervalSince1970: exp)
    }
    
    var userId: String? {
        return payload["sub"] as? String
    }
    
    var email: String? {
        return payload["email"] as? String
    }
}

// MARK: - Token Interceptor for Network Requests
class TokenInterceptor {
    private let tokenManager: TokenManagerProtocol
    
    init(tokenManager: TokenManagerProtocol) {
        self.tokenManager = tokenManager
    }
    
    func interceptRequest(_ request: inout URLRequest) {
        if let accessToken = tokenManager.accessToken {
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        }
    }
    
    func shouldRetryRequest(_ error: Error) -> Bool {
        if case .unauthorized = error as? NetworkError {
            return tokenManager.refreshToken != nil
        }
        return false
    }
}

// MARK: - Token Validation Service
class TokenValidationService {
    private let tokenManager: TokenManagerProtocol
    
    init(tokenManager: TokenManagerProtocol) {
        self.tokenManager = tokenManager
    }
    
    func validateTokenPeriodically() -> AnyPublisher<Void, Error> {
        return Timer.publish(every: 300, on: .main, in: .common) // Every 5 minutes
            .autoconnect()
            .flatMap { [weak self] _ -> AnyPublisher<Void, Error> in
                guard let self = self else {
                    return Empty().eraseToAnyPublisher()
                }
                
                return self.tokenManager.validateToken()
                    .flatMap { isValid -> AnyPublisher<Void, Error> in
                        if !isValid {
                            return self.tokenManager.refreshAccessToken()
                                .map { _ in () }
                                .eraseToAnyPublisher()
                        }
                        return Just(())
                            .setFailureType(to: Error.self)
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
}

// MARK: - Secure Token Storage
class SecureTokenStorage {
    private let keychainService: KeychainServiceProtocol
    
    init(keychainService: KeychainServiceProtocol) {
        self.keychainService = keychainService
    }
    
    func storeTokens(_ tokens: TokenPair) -> Bool {
        let accessTokenStored = keychainService.storeToken(tokens.accessToken, for: KeychainKeys.accessToken)
        let refreshTokenStored = keychainService.storeToken(tokens.refreshToken, for: KeychainKeys.refreshToken)
        
        return accessTokenStored && refreshTokenStored
    }
    
    func retrieveTokens() -> TokenPair? {
        guard let accessToken = keychainService.retrieveToken(for: KeychainKeys.accessToken),
              let refreshToken = keychainService.retrieveToken(for: KeychainKeys.refreshToken) else {
            return nil
        }
        
        return TokenPair(accessToken: accessToken, refreshToken: refreshToken)
    }
    
    func clearTokens() -> Bool {
        let accessTokenCleared = keychainService.delete(for: KeychainKeys.accessToken)
        let refreshTokenCleared = keychainService.delete(for: KeychainKeys.refreshToken)
        
        return accessTokenCleared && refreshTokenCleared
    }
}

// MARK: - Token Pair Model
struct TokenPair {
    let accessToken: String
    let refreshToken: String
    let expiresAt: Date?
    
    init(accessToken: String, refreshToken: String, expiresAt: Date? = nil) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.expiresAt = expiresAt
    }
    
    var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() >= expiresAt
    }
    
    var willExpireSoon: Bool {
        guard let expiresAt = expiresAt else { return false }
        let fiveMinutesFromNow = Date().addingTimeInterval(300)
        return expiresAt <= fiveMinutesFromNow
    }
}