import Foundation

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
