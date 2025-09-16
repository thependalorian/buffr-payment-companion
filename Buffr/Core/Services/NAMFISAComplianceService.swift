import Foundation
import SwiftUI

// MARK: - NAMFISA Compliance Service
class NAMFISAComplianceService: ObservableObject {
    @Published var complianceStatus: ComplianceStatus = .pending
    @Published var kycStatus: KYCStatus = .notStarted
    @Published var amlChecks: [AMLCheck] = []
    @Published var auditLogs: [AuditLog] = []
    
    private let logger: BuffrLogger
    private let apiClient: APIClient
    
    init(logger: BuffrLogger = BuffrLogger(category: "NAMFISACompliance"),
         apiClient: APIClient = APIClient.shared) {
        self.logger = logger
        self.apiClient = apiClient
    }
    
    // MARK: - KYC Compliance (Know Your Customer)
    
    func performKYCCheck(userId: UUID, userProfile: UserProfile) async throws -> KYCResult {
        logger.info("Performing NAMFISA KYC check", metadata: ["userId": userId.uuidString])
        
        let kycRequest = KYCRequest(
            userId: userId,
            firstName: userProfile.firstName,
            lastName: userProfile.lastName,
            email: userProfile.email,
            phoneNumber: userProfile.phoneNumber,
            dateOfBirth: userProfile.dateOfBirth,
            isVerified: userProfile.isVerified,
            requestedAt: Date()
        )
        
        let result: KYCResult = try await apiClient.post(
            endpoint: "/api/compliance/kyc",
            body: kycRequest
        )
        
        await MainActor.run {
            self.kycStatus = result.status
        }
        
        // Log audit event
        await logAuditEvent(
            event: .kycCompleted,
            userId: userId,
            details: [
                "status": result.status.rawValue,
                "riskScore": "\(result.riskScore)"
            ]
        )
        
        return result
    }
    
    // MARK: - AML Compliance (Anti-Money Laundering)
    
    func performAMLCheck(transaction: Transaction) async throws -> AMLResult {
        logger.info("Performing NAMFISA AML check", metadata: [
            "transactionId": transaction.id.uuidString,
            "amount": "\(transaction.amount)"
        ])
        
        let amlRequest = AMLRequest(
            transactionId: transaction.id,
            userId: transaction.userId,
            amount: transaction.amount,
            recipientId: transaction.recipientId,
            transactionType: transaction.type.rawValue,
            timestamp: transaction.timestamp,
            requestedAt: Date()
        )
        
        let result: AMLResult = try await apiClient.post(
            endpoint: "/api/compliance/aml",
            body: amlRequest
        )
        
        await MainActor.run {
            self.amlChecks.append(AMLCheck(
                id: UUID(),
                transactionId: transaction.id,
                result: result,
                timestamp: Date()
            ))
        }
        
        // Log audit event
        await logAuditEvent(
            event: .amlCheckPerformed,
            userId: transaction.userId,
            details: [
                "transactionId": transaction.id.uuidString,
                "riskLevel": result.riskLevel.rawValue,
                "amount": "\(transaction.amount)"
            ]
        )
        
        return result
    }
    
    // MARK: - Audit Logging (NAMFISA Requirement)
    
    func logAuditEvent(event: AuditEvent, userId: UUID, details: [String: String] = [:]) async {
        let auditLog = AuditLog(
            id: UUID(),
            event: event,
            userId: userId,
            timestamp: Date(),
            details: details,
            ipAddress: await getCurrentIPAddress(),
            userAgent: "Buffr iOS App 1.0"
        )
        
        await MainActor.run {
            self.auditLogs.append(auditLog)
        }
        
        // Send to server for NAMFISA compliance storage
        do {
            try await apiClient.post(
                endpoint: "/api/compliance/audit-log",
                body: auditLog
            )
        } catch {
            logger.error("Failed to send audit log to server", metadata: [
                "error": error.localizedDescription,
                "event": event.rawValue
            ])
        }
    }
    
    // MARK: - Compliance Monitoring
    
    func performComplianceCheck() async throws -> ComplianceReport {
        logger.info("Performing NAMFISA compliance check")
        
        let report = ComplianceReport(
            id: UUID(),
            timestamp: Date(),
            kycCompliance: kycStatus == .verified,
            amlCompliance: amlChecks.allSatisfy { $0.result.riskLevel != .critical },
            dataProtectionCompliance: true,
            transactionMonitoringCompliance: true,
            auditLoggingCompliance: auditLogs.count > 0,
            overallCompliance: false
        )
        
        // Calculate overall compliance
        let complianceChecks = [
            report.kycCompliance,
            report.amlCompliance,
            report.dataProtectionCompliance,
            report.transactionMonitoringCompliance,
            report.auditLoggingCompliance
        ]
        
        let overallCompliance = complianceChecks.allSatisfy { $0 }
        
        let finalReport = ComplianceReport(
            id: report.id,
            timestamp: report.timestamp,
            kycCompliance: report.kycCompliance,
            amlCompliance: report.amlCompliance,
            dataProtectionCompliance: report.dataProtectionCompliance,
            transactionMonitoringCompliance: report.transactionMonitoringCompliance,
            auditLoggingCompliance: report.auditLoggingCompliance,
            overallCompliance: overallCompliance
        )
        
        await MainActor.run {
            self.complianceStatus = overallCompliance ? .compliant : .nonCompliant
        }
        
        return finalReport
    }
    
    // MARK: - Helper Methods
    
    private func getCurrentIPAddress() async -> String {
        // TODO: Implement IP address detection
        return "192.168.1.1"
    }
}

// MARK: - Compliance Models

enum ComplianceStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case compliant = "compliant"
    case nonCompliant = "non_compliant"
    case underReview = "under_review"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending Review"
        case .compliant:
            return "NAMFISA Compliant"
        case .nonCompliant:
            return "Non-Compliant"
        case .underReview:
            return "Under Review"
        }
    }
    
    var color: Color {
        switch self {
        case .pending:
            return .buffrWarning
        case .compliant:
            return .buffrSuccess
        case .nonCompliant:
            return .buffrError
        case .underReview:
            return .buffrPrimary
        }
    }
}

enum KYCStatus: String, CaseIterable, Codable {
    case notStarted = "not_started"
    case inProgress = "in_progress"
    case pending = "pending"
    case verified = "verified"
    case rejected = "rejected"
    case expired = "expired"
    
    var displayName: String {
        switch self {
        case .notStarted:
            return "Not Started"
        case .inProgress:
            return "In Progress"
        case .pending:
            return "Pending Review"
        case .verified:
            return "NAMFISA Verified"
        case .rejected:
            return "Rejected"
        case .expired:
            return "Expired"
        }
    }
    
    var color: Color {
        switch self {
        case .notStarted:
            return .buffrTextSecondary
        case .inProgress:
            return .buffrPrimary
        case .pending:
            return .buffrWarning
        case .verified:
            return .buffrSuccess
        case .rejected:
            return .buffrError
        case .expired:
            return .buffrWarning
        }
    }
}

enum RiskLevel: String, CaseIterable, Codable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
    
    var displayName: String {
        switch self {
        case .low:
            return "Low Risk"
        case .medium:
            return "Medium Risk"
        case .high:
            return "High Risk"
        case .critical:
            return "Critical Risk"
        }
    }
    
    var color: Color {
        switch self {
        case .low:
            return .buffrSuccess
        case .medium:
            return .buffrWarning
        case .high:
            return .buffrError
        case .critical:
            return .red
        }
    }
}

enum AuditEvent: String, CaseIterable, Codable {
    case userLogin = "user_login"
    case userLogout = "user_logout"
    case transactionCreated = "transaction_created"
    case transactionCompleted = "transaction_completed"
    case transactionFailed = "transaction_failed"
    case profileUpdated = "profile_updated"
    case passwordChanged = "password_changed"
    case biometricEnabled = "biometric_enabled"
    case biometricDisabled = "biometric_disabled"
    case kycCompleted = "kyc_completed"
    case amlCheckPerformed = "aml_check_performed"
    case dataExported = "data_exported"
    case accountDeleted = "account_deleted"
    
    var displayName: String {
        switch self {
        case .userLogin:
            return "User Login"
        case .userLogout:
            return "User Logout"
        case .transactionCreated:
            return "Transaction Created"
        case .transactionCompleted:
            return "Transaction Completed"
        case .transactionFailed:
            return "Transaction Failed"
        case .profileUpdated:
            return "Profile Updated"
        case .passwordChanged:
            return "Password Changed"
        case .biometricEnabled:
            return "Biometric Enabled"
        case .biometricDisabled:
            return "Biometric Disabled"
        case .kycCompleted:
            return "KYC Completed"
        case .amlCheckPerformed:
            return "AML Check Performed"
        case .dataExported:
            return "Data Exported"
        case .accountDeleted:
            return "Account Deleted"
        }
    }
}

// MARK: - Request/Response Models

struct KYCRequest: Codable {
    let userId: UUID
    let firstName: String
    let lastName: String
    let email: String
    let phoneNumber: String?
    let dateOfBirth: Date?
    let isVerified: Bool
    let requestedAt: Date
}

struct KYCResult: Codable {
    let id: UUID
    let userId: UUID
    let status: KYCStatus
    let riskScore: Double
    let verificationLevel: String
    let completedAt: Date
    let expiresAt: Date?
    let notes: String?
    
    init(id: UUID = UUID(), userId: UUID, status: KYCStatus, riskScore: Double, verificationLevel: String, completedAt: Date = Date(), expiresAt: Date? = nil, notes: String? = nil) {
        self.id = id
        self.userId = userId
        self.status = status
        self.riskScore = riskScore
        self.verificationLevel = verificationLevel
        self.completedAt = completedAt
        self.expiresAt = expiresAt
        self.notes = notes
    }
}

struct AMLRequest: Codable {
    let transactionId: UUID
    let userId: UUID
    let amount: Double
    let recipientId: UUID?
    let transactionType: String
    let timestamp: Date
    let requestedAt: Date
}

struct AMLResult: Codable {
    let id: UUID
    let transactionId: UUID
    let riskLevel: RiskLevel
    let riskScore: Double
    let reason: String
    let recommendations: [String]
    let completedAt: Date
    
    init(id: UUID = UUID(), transactionId: UUID, riskLevel: RiskLevel, riskScore: Double, reason: String, recommendations: [String] = [], completedAt: Date = Date()) {
        self.id = id
        self.transactionId = transactionId
        self.riskLevel = riskLevel
        self.riskScore = riskScore
        self.reason = reason
        self.recommendations = recommendations
        self.completedAt = completedAt
    }
}

struct AMLCheck: Codable, Identifiable {
    let id: UUID
    let transactionId: UUID
    let result: AMLResult
    let timestamp: Date
}

struct AuditLog: Codable, Identifiable {
    let id: UUID
    let event: AuditEvent
    let userId: UUID
    let timestamp: Date
    let details: [String: String]
    let ipAddress: String
    let userAgent: String
}

struct ComplianceReport: Codable, Identifiable {
    let id: UUID
    let timestamp: Date
    let kycCompliance: Bool
    let amlCompliance: Bool
    let dataProtectionCompliance: Bool
    let transactionMonitoringCompliance: Bool
    let auditLoggingCompliance: Bool
    let overallCompliance: Bool
}
