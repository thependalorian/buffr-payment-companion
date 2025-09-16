import Foundation
import Combine

// MARK: - Network Error Types
enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError(Error)
    case encodingError(Error)
    case serverError(Int)
    case networkError(Error)
    case unauthorized
    case forbidden
    case notFound
    case rateLimited
    case maintenance
    case timeout
    case noInternetConnection
    case requestFailed(Error)
    case networkUnavailable
    case conflict
    case internalServerError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError(let error):
            return "Data decoding error: \(error.localizedDescription)"
        case .encodingError(let error):
            return "Data encoding error: \(error.localizedDescription)"
        case .serverError(let code):
            return "Server error with code: \(code)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .unauthorized:
            return "Unauthorized access"
        case .forbidden:
            return "Access forbidden"
        case .notFound:
            return "Resource not found"
        case .rateLimited:
            return "Rate limit exceeded"
        case .maintenance:
            return "Service under maintenance"
        case .timeout:
            return "Request timeout"
        case .noInternetConnection:
            return "No internet connection"
        case .requestFailed(let error):
            return "Request failed: \(error.localizedDescription)"
        case .networkUnavailable:
            return "Network is unavailable"
        case .conflict:
            return "Resource conflict"
        case .internalServerError:
            return "Internal server error"
        }
    }
}

// MARK: - Response Types
struct EmptyResponse: Codable {
    let success: Bool
    let message: String?
    let timestamp: String?
}

struct ErrorResponse: Codable {
    let error: String
    let message: String
    let code: Int?
    let details: [String: String]?
}

// MARK: - Authentication Types
struct AuthenticationResponse: Codable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int
    let tokenType: String
    let user: UserInfo
    let permissions: [String]
    let features: [String]
}

struct UserInfo: Codable {
    let id: String
    let email: String
    let firstName: String?
    let lastName: String?
    let phoneNumber: String?
    let isVerified: Bool
    let profileImage: String?
    let dateOfBirth: String?
    let address: AddressInfo?
    let kycStatus: String
    let createdAt: String
    let lastLoginAt: String?
}

struct AddressInfo: Codable {
    let street: String?
    let city: String?
    let state: String?
    let country: String
    let postalCode: String?
}

struct UserRegistrationRequest: Codable {
    let email: String
    let password: String
    let firstName: String
    let lastName: String
    let phoneNumber: String?
    let dateOfBirth: String?
    let address: AddressInfo?
    let acceptTerms: Bool
    let marketingConsent: Bool
}

struct UserLoginRequest: Codable {
    let email: String
    let password: String
    let deviceInfo: DeviceInfo?
    let biometricEnabled: Bool?
}

struct DeviceInfo: Codable {
    let deviceId: String
    let deviceName: String
    let osVersion: String
    let appVersion: String
    let pushToken: String?
}

struct PasswordResetRequest: Codable {
    let email: String
}

struct PasswordResetConfirmRequest: Codable {
    let token: String
    let newPassword: String
}

// MARK: - Wallet Types
struct WalletDTO: Codable {
    let id: String
    let name: String
    let balance: Double
    let currency: String
    let isActive: Bool
    let isDefault: Bool
    let accountNumber: String?
    let bankCode: String?
    let createdAt: String
    let updatedAt: String
    let transactions: [TransactionDTO]?
}

struct WalletCreationRequest: Codable {
    let name: String
    let currency: String
    let isDefault: Bool?
    let bankAccount: BankAccountInfo?
}

struct BankAccountInfo: Codable {
    let accountNumber: String
    let bankCode: String
    let accountHolderName: String
    let accountType: String
}

struct WalletBalanceUpdate: Codable {
    let walletId: String
    let balance: Double
    let currency: String
    let lastUpdated: String
    let pendingTransactions: [TransactionDTO]?
}

struct WalletTransferRequest: Codable {
    let fromWalletId: String
    let toWalletId: String
    let amount: Double
    let description: String?
    let pin: String?
}

// MARK: - Transaction Types
struct TransactionDTO: Codable {
    let id: String
    let amount: Double
    let currency: String
    let type: String
    let status: String
    let description: String?
    let reference: String?
    let recipientId: String?
    let recipientName: String?
    let senderId: String?
    let senderName: String?
    let walletId: String
    let category: String?
    let tags: [String]?
    let metadata: [String: String]?
    let createdAt: String
    let updatedAt: String
    let processedAt: String?
    let fees: Double?
    let exchangeRate: Double?
    let originalAmount: Double?
    let originalCurrency: String?
}

struct TransactionHistoryRequest: Codable {
    let walletId: String?
    let type: String?
    let status: String?
    let category: String?
    let startDate: String?
    let endDate: String?
    let limit: Int?
    let offset: Int?
    let sortBy: String?
    let sortOrder: String?
}

struct TransactionHistoryResponse: Codable {
    let transactions: [TransactionDTO]
    let totalCount: Int
    let hasMore: Bool
    let nextOffset: Int?
    let summary: TransactionSummary?
}

struct TransactionSummary: Codable {
    let totalIncome: Double
    let totalExpenses: Double
    let netAmount: Double
    let transactionCount: Int
    let averageTransaction: Double
    let topCategories: [CategorySummary]?
}

struct CategorySummary: Codable {
    let category: String
    let amount: Double
    let count: Int
    let percentage: Double
}

struct TransactionCreationRequest: Codable {
    let amount: Double
    let currency: String
    let type: String
    let description: String?
    let recipientId: String?
    let recipientPhone: String?
    let recipientEmail: String?
    let category: String?
    let tags: [String]?
    let metadata: [String: String]?
    let pin: String?
    let biometricAuth: Bool?
}

// MARK: - Payment Types
struct PaymentRequest: Codable {
    let amount: Double
    let currency: String
    let recipientId: String?
    let recipientPhone: String?
    let recipientEmail: String?
    let description: String?
    let category: String?
    let pin: String?
    let biometricAuth: Bool?
    let saveAsContact: Bool?
}

struct QRCodePaymentRequest: Codable {
    let qrCode: String
    let amount: Double
    let currency: String
    let description: String?
    let pin: String?
    let biometricAuth: Bool?
}

struct BillPaymentRequest: Codable {
    let billerId: String
    let billerName: String
    let accountNumber: String
    let amount: Double
    let currency: String
    let description: String?
    let pin: String?
    let biometricAuth: Bool?
}

struct InternationalTransferRequest: Codable {
    let recipientName: String
    let recipientBank: String
    let recipientAccount: String
    let recipientSwiftCode: String
    let amount: Double
    let sourceCurrency: String
    let targetCurrency: String
    let description: String?
    let pin: String?
    let biometricAuth: Bool?
}

// MARK: - AI and Analytics Types
struct AIInsightRequest: Codable {
    let userId: String
    let timeRange: String
    let categories: [String]?
    let includePredictions: Bool
}

struct AIInsightResponse: Codable {
    let insights: [AIInsight]
    let recommendations: [AIRecommendation]
    let predictions: [AIPrediction]?
    let generatedAt: String
}

struct AIInsight: Codable {
    let type: String
    let title: String
    let description: String
    let value: Double?
    let percentage: Double?
    let trend: String
    let confidence: Double
    let actionable: Bool
}

struct AIRecommendation: Codable {
    let id: String
    let type: String
    let title: String
    let description: String
    let priority: String
    let estimatedSavings: Double?
    let estimatedImpact: String
    let actionRequired: String
    let category: String
}

struct AIPrediction: Codable {
    let type: String
    let title: String
    let predictedValue: Double
    let confidence: Double
    let timeFrame: String
    let factors: [String]
}

// MARK: - Gamification Types
struct BuffrPointsResponse: Codable {
    let totalPoints: Int
    let level: Int
    let levelName: String
    let pointsToNextLevel: Int
    let recentEarnings: [PointsEarning]
    let availableRewards: [Reward]
    let achievements: [Achievement]
}

struct PointsEarning: Codable {
    let id: String
    let points: Int
    let reason: String
    let category: String
    let multiplier: Double
    let earnedAt: String
}

struct Reward: Codable {
    let id: String
    let name: String
    let description: String
    let pointsCost: Int
    let category: String
    let isAvailable: Bool
    let expiryDate: String?
    let imageUrl: String?
}

struct Achievement: Codable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let points: Int
    let isUnlocked: Bool
    let unlockedAt: String?
    let progress: Double?
}

// MARK: - Tax Integration Types
struct TaxCalculationRequest: Codable {
    let userId: String
    let taxYear: String
    let income: Double
    let deductions: [TaxDeduction]
    let businessIncome: Double?
    let businessExpenses: Double?
    let taxType: String
}

struct TaxDeduction: Codable {
    let type: String
    let amount: Double
    let description: String
    let category: String
}

struct TaxCalculationResponse: Codable {
    let totalTax: Double
    let effectiveRate: Double
    let marginalRate: Double
    let breakdown: [TaxBreakdown]
    let recommendations: [TaxRecommendation]
    let filingDeadline: String
    let penalties: Double?
}

struct TaxBreakdown: Codable {
    let category: String
    let amount: Double
    let rate: Double
    let description: String
}

struct TaxRecommendation: Codable {
    let type: String
    let title: String
    let description: String
    let potentialSavings: Double
    let priority: String
}

struct EmptyRequest: Codable {}

// MARK: - API Client Protocol
protocol APIClientProtocol {
    // Authentication
    func register(_ request: UserRegistrationRequest) -> AnyPublisher<AuthenticationResponse, NetworkError>
    func login(_ request: UserLoginRequest) -> AnyPublisher<AuthenticationResponse, NetworkError>
    func refreshToken(_ refreshToken: String) -> AnyPublisher<AuthenticationResponse, NetworkError>
    func logout() -> AnyPublisher<EmptyResponse, NetworkError>
    func requestPasswordReset(_ request: PasswordResetRequest) -> AnyPublisher<EmptyResponse, NetworkError>
    func confirmPasswordReset(_ request: PasswordResetConfirmRequest) -> AnyPublisher<EmptyResponse, NetworkError>
    
    // Wallet Management
    func getWallets() -> AnyPublisher<[WalletDTO], NetworkError>
    func createWallet(_ request: WalletCreationRequest) -> AnyPublisher<WalletDTO, NetworkError>
    func getWalletBalance(_ walletId: String) -> AnyPublisher<WalletBalanceUpdate, NetworkError>
    func transferBetweenWallets(_ request: WalletTransferRequest) -> AnyPublisher<TransactionDTO, NetworkError>
    
    // Transactions
    func getTransactions(_ request: TransactionHistoryRequest) -> AnyPublisher<TransactionHistoryResponse, NetworkError>
    func createTransaction(_ request: TransactionCreationRequest) -> AnyPublisher<TransactionDTO, NetworkError>
    func getTransaction(_ transactionId: String) -> AnyPublisher<TransactionDTO, NetworkError>
    
    // Payments
    func processPayment(_ request: PaymentRequest) -> AnyPublisher<TransactionDTO, NetworkError>
    func processQRPayment(_ request: QRCodePaymentRequest) -> AnyPublisher<TransactionDTO, NetworkError>
    func processBillPayment(_ request: BillPaymentRequest) -> AnyPublisher<TransactionDTO, NetworkError>
    func processInternationalTransfer(_ request: InternationalTransferRequest) -> AnyPublisher<TransactionDTO, NetworkError>
    
    // AI and Analytics
    func getAIInsights(_ request: AIInsightRequest) -> AnyPublisher<AIInsightResponse, NetworkError>
    func getSpendingAnalytics(_ timeRange: String) -> AnyPublisher<TransactionSummary, NetworkError>
    
    // Gamification
    func getBuffrPoints() -> AnyPublisher<BuffrPointsResponse, NetworkError>
    func redeemReward(_ rewardId: String) -> AnyPublisher<EmptyResponse, NetworkError>
    func getAchievements() -> AnyPublisher<[Achievement], NetworkError>
    
    // Tax Integration
    func calculateTax(_ request: TaxCalculationRequest) -> AnyPublisher<TaxCalculationResponse, NetworkError>
    func submitTaxReturn(_ request: TaxCalculationRequest) -> AnyPublisher<EmptyResponse, NetworkError>
    
    // User Profile
    func updateProfile(_ request: UserInfo) -> AnyPublisher<UserInfo, NetworkError>
    func uploadProfileImage(_ imageData: Data) -> AnyPublisher<String, NetworkError>
    func deleteAccount() -> AnyPublisher<EmptyResponse, NetworkError>
}

// MARK: - API Client Implementation
class APIClient: APIClientProtocol {
    private let networkService: NetworkServiceProtocol
    private let baseURL: String
    private let session: URLSession
    private var accessToken: String?
    private var refreshToken: String?
    
    init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
        self.baseURL = ProcessInfo.processInfo.environment["BUFFR_API_BASE_URL"] ?? "https://api.buffr.ai"
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - Authentication Endpoints
    func register(_ request: UserRegistrationRequest) -> AnyPublisher<AuthenticationResponse, NetworkError> {
        return performRequest(
            endpoint: "/auth/register",
            method: "POST",
            body: request,
            responseType: AuthenticationResponse.self
        )
    }
    
    func login(_ request: UserLoginRequest) -> AnyPublisher<AuthenticationResponse, NetworkError> {
        return performRequest(
            endpoint: "/auth/login",
            method: "POST",
            body: request,
            responseType: AuthenticationResponse.self
        )
        .handleEvents(receiveOutput: { [weak self] response in
            self?.accessToken = response.accessToken
            self?.refreshToken = response.refreshToken
        })
        .eraseToAnyPublisher()
    }
    
    func refreshToken(_ refreshToken: String) -> AnyPublisher<AuthenticationResponse, NetworkError> {
        return performRequest(
            endpoint: "/auth/refresh",
            method: "POST",
            body: ["refreshToken": refreshToken],
            responseType: AuthenticationResponse.self
        )
        .handleEvents(receiveOutput: { [weak self] response in
            self?.accessToken = response.accessToken
            self?.refreshToken = response.refreshToken
        })
        .eraseToAnyPublisher()
    }
    
    func logout() -> AnyPublisher<EmptyResponse, NetworkError> {
        return performRequest(
            endpoint: "/auth/logout",
            method: "POST",
            body: EmptyRequest(),
            responseType: EmptyResponse.self
        )
        .handleEvents(receiveOutput: { [weak self] _ in
            self?.accessToken = nil
            self?.refreshToken = nil
        })
        .eraseToAnyPublisher()
    }
    
    func requestPasswordReset(_ request: PasswordResetRequest) -> AnyPublisher<EmptyResponse, NetworkError> {
        return performRequest(
            endpoint: "/auth/password-reset",
            method: "POST",
            body: request,
            responseType: EmptyResponse.self
        )
    }
    
    func confirmPasswordReset(_ request: PasswordResetConfirmRequest) -> AnyPublisher<EmptyResponse, NetworkError> {
        return performRequest(
            endpoint: "/auth/password-reset/confirm",
            method: "POST",
            body: request,
            responseType: EmptyResponse.self
        )
    }
    
    // MARK: - Wallet Management Endpoints
    func getWallets() -> AnyPublisher<[WalletDTO], NetworkError> {
        return performRequest(
            endpoint: "/wallets",
            method: "GET",
            body: nil as EmptyRequest?,
            responseType: [WalletDTO].self
        )
    }
    
    func createWallet(_ request: WalletCreationRequest) -> AnyPublisher<WalletDTO, NetworkError> {
        return performRequest(
            endpoint: "/wallets",
            method: "POST",
            body: request,
            responseType: WalletDTO.self
        )
    }
    
    func getWalletBalance(_ walletId: String) -> AnyPublisher<WalletBalanceUpdate, NetworkError> {
        return performRequest(
            endpoint: "/wallets/\(walletId)/balance",
            method: "GET",
            body: nil as EmptyRequest?,
            responseType: WalletBalanceUpdate.self
        )
    }
    
    func transferBetweenWallets(_ request: WalletTransferRequest) -> AnyPublisher<TransactionDTO, NetworkError> {
        return performRequest(
            endpoint: "/wallets/transfer",
            method: "POST",
            body: request,
            responseType: TransactionDTO.self
        )
    }
    
    // MARK: - Transaction Endpoints
    func getTransactions(_ request: TransactionHistoryRequest) -> AnyPublisher<TransactionHistoryResponse, NetworkError> {
        let queryItems = buildQueryItems(from: request)
        return performRequest(
            endpoint: "/transactions",
            method: "GET",
            body: nil as EmptyRequest?,
            responseType: TransactionHistoryResponse.self,
            queryItems: queryItems
        )
    }
    
    func createTransaction(_ request: TransactionCreationRequest) -> AnyPublisher<TransactionDTO, NetworkError> {
        return performRequest(
            endpoint: "/transactions",
            method: "POST",
            body: request,
            responseType: TransactionDTO.self
        )
    }
    
    func getTransaction(_ transactionId: String) -> AnyPublisher<TransactionDTO, NetworkError> {
        return performRequest(
            endpoint: "/transactions/\(transactionId)",
            method: "GET",
            body: nil as EmptyRequest?,
            responseType: TransactionDTO.self
        )
    }
    
    // MARK: - Payment Endpoints
    func processPayment(_ request: PaymentRequest) -> AnyPublisher<TransactionDTO, NetworkError> {
        return performRequest(
            endpoint: "/payments/send",
            method: "POST",
            body: request,
            responseType: TransactionDTO.self
        )
    }
    
    func processQRPayment(_ request: QRCodePaymentRequest) -> AnyPublisher<TransactionDTO, NetworkError> {
        return performRequest(
            endpoint: "/payments/qr",
            method: "POST",
            body: request,
            responseType: TransactionDTO.self
        )
    }
    
    func processBillPayment(_ request: BillPaymentRequest) -> AnyPublisher<TransactionDTO, NetworkError> {
        return performRequest(
            endpoint: "/payments/bill",
            method: "POST",
            body: request,
            responseType: TransactionDTO.self
        )
    }
    
    func processInternationalTransfer(_ request: InternationalTransferRequest) -> AnyPublisher<TransactionDTO, NetworkError> {
        return performRequest(
            endpoint: "/payments/international",
            method: "POST",
            body: request,
            responseType: TransactionDTO.self
        )
    }
    
    // MARK: - AI and Analytics Endpoints
    func getAIInsights(_ request: AIInsightRequest) -> AnyPublisher<AIInsightResponse, NetworkError> {
        return performRequest(
            endpoint: "/ai/insights",
            method: "POST",
            body: request,
            responseType: AIInsightResponse.self
        )
    }
    
    func getSpendingAnalytics(_ timeRange: String) -> AnyPublisher<TransactionSummary, NetworkError> {
        return performRequest(
            endpoint: "/analytics/spending",
            method: "GET",
            body: nil as EmptyRequest?,
            responseType: TransactionSummary.self,
            queryItems: [URLQueryItem(name: "timeRange", value: timeRange)]
        )
    }
    
    // MARK: - Gamification Endpoints
    func getBuffrPoints() -> AnyPublisher<BuffrPointsResponse, NetworkError> {
        return performRequest(
            endpoint: "/gamification/points",
            method: "GET",
            body: nil as EmptyRequest?,
            responseType: BuffrPointsResponse.self
        )
    }
    
    func redeemReward(_ rewardId: String) -> AnyPublisher<EmptyResponse, NetworkError> {
        return performRequest(
            endpoint: "/gamification/rewards/\(rewardId)/redeem",
            method: "POST",
            body: EmptyRequest(),
            responseType: EmptyResponse.self
        )
    }
    
    func getAchievements() -> AnyPublisher<[Achievement], NetworkError> {
        return performRequest(
            endpoint: "/gamification/achievements",
            method: "GET",
            body: nil as EmptyRequest?,
            responseType: [Achievement].self
        )
    }
    
    // MARK: - Tax Integration Endpoints
    func calculateTax(_ request: TaxCalculationRequest) -> AnyPublisher<TaxCalculationResponse, NetworkError> {
        return performRequest(
            endpoint: "/tax/calculate",
            method: "POST",
            body: request,
            responseType: TaxCalculationResponse.self
        )
    }
    
    func submitTaxReturn(_ request: TaxCalculationRequest) -> AnyPublisher<EmptyResponse, NetworkError> {
        return performRequest(
            endpoint: "/tax/submit",
            method: "POST",
            body: request,
            responseType: EmptyResponse.self
        )
    }
    
    // MARK: - User Profile Endpoints
    func updateProfile(_ request: UserInfo) -> AnyPublisher<UserInfo, NetworkError> {
        return performRequest(
            endpoint: "/user/profile",
            method: "PUT",
            body: request,
            responseType: UserInfo.self
        )
    }
    
    func uploadProfileImage(_ imageData: Data) -> AnyPublisher<String, NetworkError> {
        return performMultipartRequest(
            endpoint: "/user/profile/image",
            method: "POST",
            data: imageData,
            fieldName: "image",
            fileName: "profile.jpg",
            mimeType: "image/jpeg"
        )
    }
    
    func deleteAccount() -> AnyPublisher<EmptyResponse, NetworkError> {
        return performRequest(
            endpoint: "/user/account",
            method: "DELETE",
            body: EmptyRequest(),
            responseType: EmptyResponse.self
        )
    }
    
    // MARK: - Private Helper Methods
    private func performRequest<T: Codable, U: Codable>(
        endpoint: String,
        method: String,
        body: T?,
        responseType: U.Type,
        queryItems: [URLQueryItem]? = nil
    ) -> AnyPublisher<U, NetworkError> {
        guard let url = buildURL(endpoint: endpoint, queryItems: queryItems) else {
            return Fail(error: NetworkError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Buffr-iOS/1.0", forHTTPHeaderField: "User-Agent")
        
        if let accessToken = accessToken {
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        }
        
        if let body = body {
            do {
                request.httpBody = try JSONEncoder().encode(body)
            } catch {
                return Fail(error: NetworkError.encodingError(error))
                    .eraseToAnyPublisher()
            }
        }
        
        return session.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: U.self, decoder: JSONDecoder())
            .mapError { error in
                if error is DecodingError {
                    return NetworkError.decodingError(error)
                } else {
                    return NetworkError.networkError(error)
                }
            }
            .eraseToAnyPublisher()
    }
    
    private func performMultipartRequest(
        endpoint: String,
        method: String,
        data: Data,
        fieldName: String,
        fileName: String,
        mimeType: String
    ) -> AnyPublisher<String, NetworkError> {
        guard let url = buildURL(endpoint: endpoint) else {
            return Fail(error: NetworkError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        if let accessToken = accessToken {
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        }
        
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"\(fieldName)\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        body.append(data)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        return session.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: [String: String].self, decoder: JSONDecoder())
            .map { $0["imageUrl"] ?? "" }
            .mapError { error in
                if error is DecodingError {
                    return NetworkError.decodingError(error)
                } else {
                    return NetworkError.networkError(error)
                }
            }
            .eraseToAnyPublisher()
    }
    
    private func buildURL(endpoint: String, queryItems: [URLQueryItem]? = nil) -> URL? {
        guard let baseURL = URL(string: baseURL) else { return nil }
        guard let url = URL(string: endpoint, relativeTo: baseURL) else { return nil }
        
        if let queryItems = queryItems, !queryItems.isEmpty {
            var components = URLComponents(url: url, resolvingAgainstBaseURL: true)
            components?.queryItems = queryItems
            return components?.url
        }
        
        return url
    }
    
    private func buildQueryItems<T: Codable>(from request: T) -> [URLQueryItem] {
        let mirror = Mirror(reflecting: request)
        var queryItems: [URLQueryItem] = []
        
        for child in mirror.children {
            if let label = child.label,
               let value = child.value as? CustomStringConvertible {
                queryItems.append(URLQueryItem(name: label, value: String(describing: value)))
            }
        }
        
        return queryItems
    }
}