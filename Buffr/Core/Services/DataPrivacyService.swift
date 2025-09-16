import Foundation
import SwiftUI

// MARK: - Data Privacy Service
class DataPrivacyService: ObservableObject {
    @Published var dataSharingSettings: DataSharingSettings
    @Published var privacySettings: PrivacySettings
    @Published var notificationSettings: NotificationSettings
    @Published var isLoading = false
    @Published var error: DataPrivacyError?
    
    private let logger: BuffrLogger
    private let apiClient: APIClient
    private let keychainService: KeychainService
    private let userDefaults = UserDefaults.standard
    
    // MARK: - Constants
    private let dataSharingKey = "buffr_data_sharing_settings"
    private let privacyKey = "buffr_privacy_settings"
    private let notificationKey = "buffr_notification_settings"
    
    init(logger: BuffrLogger = BuffrLogger(category: "DataPrivacyService"),
         apiClient: APIClient = APIClient.shared,
         keychainService: KeychainService = KeychainService.shared) {
        self.logger = logger
        self.apiClient = apiClient
        self.keychainService = keychainService
        
        // Load settings from UserDefaults
        self.dataSharingSettings = Self.loadDataSharingSettings()
        self.privacySettings = Self.loadPrivacySettings()
        self.notificationSettings = Self.loadNotificationSettings()
    }
    
    // MARK: - Data Sharing Management
    
    func updateDataSharingSettings(_ settings: DataSharingSettings, userId: UUID) async throws {
        isLoading = true
        error = nil
        
        do {
            // Update locally first
            await MainActor.run {
                self.dataSharingSettings = settings
            }
            
            // Save to UserDefaults
            saveDataSharingSettings(settings)
            
            // Sync with server
            try await syncDataSharingSettings(settings, userId: userId)
            
            await MainActor.run {
                self.isLoading = false
            }
            
            logger.info("Data sharing settings updated", metadata: [
                "userId": userId.uuidString,
                "allowAnalytics": "\(settings.allowAnalytics)",
                "allowPersonalizedAds": "\(settings.allowPersonalizedAds)",
                "allowThirdPartySharing": "\(settings.allowThirdPartySharing)"
            ])
            
        } catch {
            await MainActor.run {
                self.error = DataPrivacyError.updateFailed(error.localizedDescription)
                self.isLoading = false
            }
            throw error
        }
    }
    
    func optInToDataSharing(userId: UUID) async throws {
        var updatedSettings = dataSharingSettings
        updatedSettings.allowAnalytics = true
        updatedSettings.allowUsageData = true
        updatedSettings.allowCrashReports = true
        updatedSettings.allowPerformanceData = true
        updatedSettings.allowAIInsights = true
        updatedSettings.lastUpdated = Date()
        
        try await updateDataSharingSettings(updatedSettings, userId: userId)
    }
    
    func optOutOfDataSharing(userId: UUID) async throws {
        var updatedSettings = dataSharingSettings
        updatedSettings.allowAnalytics = false
        updatedSettings.allowPersonalizedAds = false
        updatedSettings.allowUsageData = false
        updatedSettings.allowCrashReports = false
        updatedSettings.allowPerformanceData = false
        updatedSettings.allowLocationData = false
        updatedSettings.allowBiometricData = false
        updatedSettings.allowTransactionData = false
        updatedSettings.allowAIInsights = false
        updatedSettings.allowThirdPartySharing = false
        updatedSettings.lastUpdated = Date()
        
        try await updateDataSharingSettings(updatedSettings, userId: userId)
    }
    
    // MARK: - Privacy Settings Management
    
    func updatePrivacySettings(_ settings: PrivacySettings, userId: UUID) async throws {
        isLoading = true
        error = nil
        
        do {
            // Update locally first
            await MainActor.run {
                self.privacySettings = settings
            }
            
            // Save to UserDefaults
            savePrivacySettings(settings)
            
            // Sync with server
            try await syncPrivacySettings(settings, userId: userId)
            
            await MainActor.run {
                self.isLoading = false
            }
            
            logger.info("Privacy settings updated", metadata: [
                "userId": userId.uuidString,
                "allowBiometricAccess": "\(settings.allowBiometricAccess)",
                "allowLocationForTransactions": "\(settings.allowLocationForTransactions)"
            ])
            
        } catch {
            await MainActor.run {
                self.error = DataPrivacyError.updateFailed(error.localizedDescription)
                self.isLoading = false
            }
            throw error
        }
    }
    
    // MARK: - Notification Settings Management
    
    func updateNotificationSettings(_ settings: NotificationSettings, userId: UUID) async throws {
        isLoading = true
        error = nil
        
        do {
            // Update locally first
            await MainActor.run {
                self.notificationSettings = settings
            }
            
            // Save to UserDefaults
            saveNotificationSettings(settings)
            
            // Sync with server
            try await syncNotificationSettings(settings, userId: userId)
            
            await MainActor.run {
                self.isLoading = false
            }
            
            logger.info("Notification settings updated", metadata: [
                "userId": userId.uuidString,
                "pushNotifications": "\(settings.pushNotifications)",
                "emailNotifications": "\(settings.emailNotifications)"
            ])
            
        } catch {
            await MainActor.run {
                self.error = DataPrivacyError.updateFailed(error.localizedDescription)
                self.isLoading = false
            }
            throw error
        }
    }
    
    // MARK: - Data Export
    
    func requestDataExport(_ request: DataExportRequest) async throws -> DataExportResponse {
        isLoading = true
        error = nil
        
        do {
            let response: DataExportResponse = try await apiClient.post(
                endpoint: "/api/users/\(request.userId.uuidString)/data-export",
                body: request
            )
            
            await MainActor.run {
                self.isLoading = false
            }
            
            logger.info("Data export requested", metadata: [
                "userId": request.userId.uuidString,
                "exportType": request.exportType.rawValue,
                "format": request.format.rawValue,
                "exportId": response.exportId.uuidString
            ])
            
            return response
            
        } catch {
            await MainActor.run {
                self.error = DataPrivacyError.exportFailed(error.localizedDescription)
                self.isLoading = false
            }
            throw error
        }
    }
    
    func getDataExportStatus(exportId: UUID, userId: UUID) async throws -> DataExportResponse {
        let response: DataExportResponse = try await apiClient.get(
            endpoint: "/api/users/\(userId.uuidString)/data-export/\(exportId.uuidString)"
        )
        
        return response
    }
    
    func downloadDataExport(exportId: UUID, userId: UUID) async throws -> Data {
        let data: Data = try await apiClient.get(
            endpoint: "/api/users/\(userId.uuidString)/data-export/\(exportId.uuidString)/download"
        )
        
        return data
    }
    
    // MARK: - Data Deletion
    
    func requestDataDeletion(userId: UUID, reason: String? = nil) async throws {
        isLoading = true
        error = nil
        
        do {
            let request = DataDeletionRequest(
                userId: userId,
                reason: reason,
                requestedAt: Date()
            )
            
            try await apiClient.post(
                endpoint: "/api/users/\(userId.uuidString)/data-deletion",
                body: request
            )
            
            await MainActor.run {
                self.isLoading = false
            }
            
            logger.info("Data deletion requested", metadata: [
                "userId": userId.uuidString,
                "reason": reason ?? "No reason provided"
            ])
            
        } catch {
            await MainActor.run {
                self.error = DataPrivacyError.deletionFailed(error.localizedDescription)
                self.isLoading = false
            }
            throw error
        }
    }
    
    // MARK: - Local Storage
    
    private func saveDataSharingSettings(_ settings: DataSharingSettings) {
        if let data = try? JSONEncoder().encode(settings) {
            userDefaults.set(data, forKey: dataSharingKey)
        }
    }
    
    private func savePrivacySettings(_ settings: PrivacySettings) {
        if let data = try? JSONEncoder().encode(settings) {
            userDefaults.set(data, forKey: privacyKey)
        }
    }
    
    private func saveNotificationSettings(_ settings: NotificationSettings) {
        if let data = try? JSONEncoder().encode(settings) {
            userDefaults.set(data, forKey: notificationKey)
        }
    }
    
    private static func loadDataSharingSettings() -> DataSharingSettings {
        guard let data = UserDefaults.standard.data(forKey: "buffr_data_sharing_settings"),
              let settings = try? JSONDecoder().decode(DataSharingSettings.self, from: data) else {
            return DataSharingSettings()
        }
        return settings
    }
    
    private static func loadPrivacySettings() -> PrivacySettings {
        guard let data = UserDefaults.standard.data(forKey: "buffr_privacy_settings"),
              let settings = try? JSONDecoder().decode(PrivacySettings.self, from: data) else {
            return PrivacySettings()
        }
        return settings
    }
    
    private static func loadNotificationSettings() -> NotificationSettings {
        guard let data = UserDefaults.standard.data(forKey: "buffr_notification_settings"),
              let settings = try? JSONDecoder().decode(NotificationSettings.self, from: data) else {
            return NotificationSettings()
        }
        return settings
    }
    
    // MARK: - Server Sync
    
    private func syncDataSharingSettings(_ settings: DataSharingSettings, userId: UUID) async throws {
        try await apiClient.put(
            endpoint: "/api/users/\(userId.uuidString)/data-sharing-settings",
            body: settings
        )
    }
    
    private func syncPrivacySettings(_ settings: PrivacySettings, userId: UUID) async throws {
        try await apiClient.put(
            endpoint: "/api/users/\(userId.uuidString)/privacy-settings",
            body: settings
        )
    }
    
    private func syncNotificationSettings(_ settings: NotificationSettings, userId: UUID) async throws {
        try await apiClient.put(
            endpoint: "/api/users/\(userId.uuidString)/notification-settings",
            body: settings
        )
    }
    
    // MARK: - Helper Methods
    
    func getDataSharingSummary() -> DataSharingSummary {
        let totalSettings = 10
        let enabledSettings = [
            dataSharingSettings.allowAnalytics,
            dataSharingSettings.allowPersonalizedAds,
            dataSharingSettings.allowUsageData,
            dataSharingSettings.allowCrashReports,
            dataSharingSettings.allowPerformanceData,
            dataSharingSettings.allowLocationData,
            dataSharingSettings.allowBiometricData,
            dataSharingSettings.allowTransactionData,
            dataSharingSettings.allowAIInsights,
            dataSharingSettings.allowThirdPartySharing
        ].filter { $0 }.count
        
        return DataSharingSummary(
            totalSettings: totalSettings,
            enabledSettings: enabledSettings,
            percentage: Double(enabledSettings) / Double(totalSettings) * 100
        )
    }
    
    func isDataSharingEnabled() -> Bool {
        return dataSharingSettings.allowAnalytics ||
               dataSharingSettings.allowUsageData ||
               dataSharingSettings.allowCrashReports ||
               dataSharingSettings.allowPerformanceData ||
               dataSharingSettings.allowAIInsights
    }
}

// MARK: - Data Privacy Error
enum DataPrivacyError: LocalizedError {
    case updateFailed(String)
    case exportFailed(String)
    case deletionFailed(String)
    case networkError(String)
    case unauthorized
    case serverError(String)
    case invalidSettings
    case exportNotFound
    case exportExpired
    
    var errorDescription: String? {
        switch self {
        case .updateFailed(let message):
            return "Failed to update settings: \(message)"
        case .exportFailed(let message):
            return "Failed to export data: \(message)"
        case .deletionFailed(let message):
            return "Failed to delete data: \(message)"
        case .networkError(let message):
            return "Network error: \(message)"
        case .unauthorized:
            return "Unauthorized access"
        case .serverError(let message):
            return "Server error: \(message)"
        case .invalidSettings:
            return "Invalid settings provided"
        case .exportNotFound:
            return "Data export not found"
        case .exportExpired:
            return "Data export has expired"
        }
    }
}

// MARK: - Supporting Models

struct DataSharingSummary {
    let totalSettings: Int
    let enabledSettings: Int
    let percentage: Double
    
    var isMinimalSharing: Bool {
        return percentage < 30
    }
    
    var isModerateSharing: Bool {
        return percentage >= 30 && percentage < 70
    }
    
    var isFullSharing: Bool {
        return percentage >= 70
    }
}

struct DataDeletionRequest: Codable {
    let userId: UUID
    let reason: String?
    let requestedAt: Date
    
    init(userId: UUID, reason: String? = nil, requestedAt: Date = Date()) {
        self.userId = userId
        self.reason = reason
        self.requestedAt = requestedAt
    }
}

struct DataDeletionResponse: Codable {
    let deletionId: UUID
    let status: DataDeletionStatus
    let estimatedCompletionTime: Date?
    let createdAt: Date
    
    init(deletionId: UUID, status: DataDeletionStatus, estimatedCompletionTime: Date? = nil, createdAt: Date = Date()) {
        self.deletionId = deletionId
        self.status = status
        self.estimatedCompletionTime = estimatedCompletionTime
        self.createdAt = createdAt
    }
}

enum DataDeletionStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
    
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
        case .cancelled:
            return "Cancelled"
        }
    }
}
