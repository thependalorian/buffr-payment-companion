import Foundation
import SwiftUI
import PhotosUI

// MARK: - User Profile Model
struct UserProfile: Codable, Identifiable {
    let id: UUID
    let userId: UUID
    var firstName: String
    var lastName: String
    var email: String
    var phoneNumber: String?
    var dateOfBirth: Date?
    var profilePhotoURL: String?
    var profilePhotoData: Data?
    var isVerified: Bool
    var createdAt: Date
    var updatedAt: Date
    
    // Privacy and Data Sharing Settings
    var dataSharingSettings: DataSharingSettings
    var privacySettings: PrivacySettings
    var notificationSettings: NotificationSettings
    
    // Computed Properties
    var fullName: String {
        return "\(firstName) \(lastName)"
    }
    
    var initials: String {
        let firstInitial = firstName.first?.uppercased() ?? ""
        let lastInitial = lastName.first?.uppercased() ?? ""
        return "\(firstInitial)\(lastInitial)"
    }
    
    var displayName: String {
        return fullName.isEmpty ? email : fullName
    }
    
    var age: Int? {
        guard let dateOfBirth = dateOfBirth else { return nil }
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year], from: dateOfBirth, to: Date())
        return ageComponents.year
    }
    
    init(
        id: UUID = UUID(),
        userId: UUID,
        firstName: String,
        lastName: String,
        email: String,
        phoneNumber: String? = nil,
        dateOfBirth: Date? = nil,
        profilePhotoURL: String? = nil,
        profilePhotoData: Data? = nil,
        isVerified: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        dataSharingSettings: DataSharingSettings = DataSharingSettings(),
        privacySettings: PrivacySettings = PrivacySettings(),
        notificationSettings: NotificationSettings = NotificationSettings()
    ) {
        self.id = id
        self.userId = userId
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.phoneNumber = phoneNumber
        self.dateOfBirth = dateOfBirth
        self.profilePhotoURL = profilePhotoURL
        self.profilePhotoData = profilePhotoData
        self.isVerified = isVerified
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.dataSharingSettings = dataSharingSettings
        self.privacySettings = privacySettings
        self.notificationSettings = notificationSettings
    }
}

// MARK: - Data Sharing Settings
struct DataSharingSettings: Codable {
    var allowAnalytics: Bool
    var allowPersonalizedAds: Bool
    var allowUsageData: Bool
    var allowCrashReports: Bool
    var allowPerformanceData: Bool
    var allowLocationData: Bool
    var allowBiometricData: Bool
    var allowTransactionData: Bool
    var allowAIInsights: Bool
    var allowThirdPartySharing: Bool
    var dataRetentionPeriod: DataRetentionPeriod
    var lastUpdated: Date
    
    init(
        allowAnalytics: Bool = true,
        allowPersonalizedAds: Bool = false,
        allowUsageData: Bool = true,
        allowCrashReports: Bool = true,
        allowPerformanceData: Bool = true,
        allowLocationData: Bool = false,
        allowBiometricData: Bool = true,
        allowTransactionData: Bool = false,
        allowAIInsights: Bool = true,
        allowThirdPartySharing: Bool = false,
        dataRetentionPeriod: DataRetentionPeriod = .oneYear,
        lastUpdated: Date = Date()
    ) {
        self.allowAnalytics = allowAnalytics
        self.allowPersonalizedAds = allowPersonalizedAds
        self.allowUsageData = allowUsageData
        self.allowCrashReports = allowCrashReports
        self.allowPerformanceData = allowPerformanceData
        self.allowLocationData = allowLocationData
        self.allowBiometricData = allowBiometricData
        self.allowTransactionData = allowTransactionData
        self.allowAIInsights = allowAIInsights
        self.allowThirdPartySharing = allowThirdPartySharing
        self.dataRetentionPeriod = dataRetentionPeriod
        self.lastUpdated = lastUpdated
    }
}

// MARK: - Privacy Settings
struct PrivacySettings: Codable {
    var showTransactionHistory: Bool
    var showSavingsGoals: Bool
    var showLoanStatus: Bool
    var allowBiometricAccess: Bool
    var allowLocationForTransactions: Bool
    var allowContactAccess: Bool
    var lastUpdated: Date
    
    init(
        showTransactionHistory: Bool = false,
        showSavingsGoals: Bool = false,
        showLoanStatus: Bool = false,
        allowBiometricAccess: Bool = true,
        allowLocationForTransactions: Bool = false,
        allowContactAccess: Bool = false,
        lastUpdated: Date = Date()
    ) {
        self.showTransactionHistory = showTransactionHistory
        self.showSavingsGoals = showSavingsGoals
        self.showLoanStatus = showLoanStatus
        self.allowBiometricAccess = allowBiometricAccess
        self.allowLocationForTransactions = allowLocationForTransactions
        self.allowContactAccess = allowContactAccess
        self.lastUpdated = lastUpdated
    }
}

// MARK: - Notification Settings
struct NotificationSettings: Codable {
    var pushNotifications: Bool
    var emailNotifications: Bool
    var smsNotifications: Bool
    var transactionAlerts: Bool
    var loanReminders: Bool
    var savingsGoals: Bool
    var securityAlerts: Bool
    var marketingEmails: Bool
    var weeklyReports: Bool
    var monthlyReports: Bool
    var lastUpdated: Date
    
    init(
        pushNotifications: Bool = true,
        emailNotifications: Bool = true,
        smsNotifications: Bool = false,
        transactionAlerts: Bool = true,
        loanReminders: Bool = true,
        savingsGoals: Bool = true,
        securityAlerts: Bool = true,
        marketingEmails: Bool = false,
        weeklyReports: Bool = false,
        monthlyReports: Bool = true,
        lastUpdated: Date = Date()
    ) {
        self.pushNotifications = pushNotifications
        self.emailNotifications = emailNotifications
        self.smsNotifications = smsNotifications
        self.transactionAlerts = transactionAlerts
        self.loanReminders = loanReminders
        self.savingsGoals = savingsGoals
        self.securityAlerts = securityAlerts
        self.marketingEmails = marketingEmails
        self.weeklyReports = weeklyReports
        self.monthlyReports = monthlyReports
        self.lastUpdated = lastUpdated
    }
}

// MARK: - Enums

enum DataRetentionPeriod: String, CaseIterable, Codable {
    case threeMonths = "3_months"
    case sixMonths = "6_months"
    case oneYear = "1_year"
    case twoYears = "2_years"
    case fiveYears = "5_years"
    case indefinite = "indefinite"
    
    var displayName: String {
        switch self {
        case .threeMonths:
            return "3 Months"
        case .sixMonths:
            return "6 Months"
        case .oneYear:
            return "1 Year"
        case .twoYears:
            return "2 Years"
        case .fiveYears:
            return "5 Years"
        case .indefinite:
            return "Indefinite"
        }
    }
    
    var duration: TimeInterval {
        switch self {
        case .threeMonths:
            return 3 * 30 * 24 * 60 * 60 // 3 months in seconds
        case .sixMonths:
            return 6 * 30 * 24 * 60 * 60 // 6 months in seconds
        case .oneYear:
            return 365 * 24 * 60 * 60 // 1 year in seconds
        case .twoYears:
            return 2 * 365 * 24 * 60 * 60 // 2 years in seconds
        case .fiveYears:
            return 5 * 365 * 24 * 60 * 60 // 5 years in seconds
        case .indefinite:
            return .infinity
        }
    }
}

// MARK: - Data Export Models
struct DataExportRequest: Codable {
    let userId: UUID
    let exportType: DataExportType
    let dateRange: DateRange?
    let includePersonalData: Bool
    let includeTransactionData: Bool
    let includeAnalyticsData: Bool
    let format: DataExportFormat
    let requestedAt: Date
    
    init(
        userId: UUID,
        exportType: DataExportType = .complete,
        dateRange: DateRange? = nil,
        includePersonalData: Bool = true,
        includeTransactionData: Bool = true,
        includeAnalyticsData: Bool = false,
        format: DataExportFormat = .json,
        requestedAt: Date = Date()
    ) {
        self.userId = userId
        self.exportType = exportType
        self.dateRange = dateRange
        self.includePersonalData = includePersonalData
        self.includeTransactionData = includeTransactionData
        self.includeAnalyticsData = includeAnalyticsData
        self.format = format
        self.requestedAt = requestedAt
    }
}

struct DataExportResponse: Codable {
    let exportId: UUID
    let status: DataExportStatus
    let downloadURL: String?
    let expiresAt: Date?
    let fileSize: Int?
    let createdAt: Date
    let estimatedCompletionTime: Date?
    
    init(
        exportId: UUID,
        status: DataExportStatus,
        downloadURL: String? = nil,
        expiresAt: Date? = nil,
        fileSize: Int? = nil,
        createdAt: Date = Date(),
        estimatedCompletionTime: Date? = nil
    ) {
        self.exportId = exportId
        self.status = status
        self.downloadURL = downloadURL
        self.expiresAt = expiresAt
        self.fileSize = fileSize
        self.createdAt = createdAt
        self.estimatedCompletionTime = estimatedCompletionTime
    }
}

enum DataExportType: String, CaseIterable, Codable {
    case complete = "complete"
    case personalData = "personal_data"
    case transactionData = "transaction_data"
    case analyticsData = "analytics_data"
    case custom = "custom"
    
    var displayName: String {
        switch self {
        case .complete:
            return "Complete Data Export"
        case .personalData:
            return "Personal Data Only"
        case .transactionData:
            return "Transaction Data Only"
        case .analyticsData:
            return "Analytics Data Only"
        case .custom:
            return "Custom Selection"
        }
    }
}

enum DataExportFormat: String, CaseIterable, Codable {
    case json = "json"
    case csv = "csv"
    case pdf = "pdf"
    case xml = "xml"
    
    var displayName: String {
        switch self {
        case .json:
            return "JSON"
        case .csv:
            return "CSV"
        case .pdf:
            return "PDF"
        case .xml:
            return "XML"
        }
    }
    
    var fileExtension: String {
        return rawValue.uppercased()
    }
}

enum DataExportStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
    case expired = "expired"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .processing:
            return "Processing"
        case .completed:
            return "Completed"
        case .failed:
            return "Failed"
        case .expired:
            return "Expired"
        }
    }
}

struct DateRange: Codable {
    let startDate: Date
    let endDate: Date
    
    init(startDate: Date, endDate: Date) {
        self.startDate = startDate
        self.endDate = endDate
    }
    
    var duration: TimeInterval {
        return endDate.timeIntervalSince(startDate)
    }
    
    var days: Int {
        return Int(duration / (24 * 60 * 60))
    }
}

// MARK: - Profile Photo Models
struct ProfilePhoto: Codable {
    let id: UUID
    let userId: UUID
    let imageData: Data
    let thumbnailData: Data?
    let uploadedAt: Date
    let fileSize: Int
    let mimeType: String
    let isDefault: Bool
    
    init(
        id: UUID = UUID(),
        userId: UUID,
        imageData: Data,
        thumbnailData: Data? = nil,
        uploadedAt: Date = Date(),
        fileSize: Int,
        mimeType: String,
        isDefault: Bool = false
    ) {
        self.id = id
        self.userId = userId
        self.imageData = imageData
        self.thumbnailData = thumbnailData
        self.uploadedAt = uploadedAt
        self.fileSize = fileSize
        self.mimeType = mimeType
        self.isDefault = isDefault
    }
}

// MARK: - Profile Update Request
struct ProfileUpdateRequest: Codable {
    let firstName: String?
    let lastName: String?
    let phoneNumber: String?
    let dateOfBirth: Date?
    let profilePhotoData: Data?
    let dataSharingSettings: DataSharingSettings?
    let privacySettings: PrivacySettings?
    let notificationSettings: NotificationSettings?
    
    init(
        firstName: String? = nil,
        lastName: String? = nil,
        phoneNumber: String? = nil,
        dateOfBirth: Date? = nil,
        profilePhotoData: Data? = nil,
        dataSharingSettings: DataSharingSettings? = nil,
        privacySettings: PrivacySettings? = nil,
        notificationSettings: NotificationSettings? = nil
    ) {
        self.firstName = firstName
        self.lastName = lastName
        self.phoneNumber = phoneNumber
        self.dateOfBirth = dateOfBirth
        self.profilePhotoData = profilePhotoData
        self.dataSharingSettings = dataSharingSettings
        self.privacySettings = privacySettings
        self.notificationSettings = notificationSettings
    }
}
