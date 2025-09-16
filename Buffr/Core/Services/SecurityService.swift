//
//  SecurityService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-14.
//  Security Service - Best practices for African fintech security
//

import Foundation
import Combine
import CryptoKit
import LocalAuthentication

// MARK: - Security Models
enum SecurityLevel: String, Codable {
    case basic = "basic"
    case enhanced = "enhanced"
    case maximum = "maximum"
    
    var description: String {
        switch self {
        case .basic: return "Basic Security"
        case .enhanced: return "Enhanced Security"
        case .maximum: return "Maximum Security"
        }
    }
}

enum BiometricType: String, Codable {
    case faceID = "face_id"
    case touchID = "touch_id"
    case none = "none"
    
    var displayName: String {
        switch self {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .none: return "None"
        }
    }
}

struct SecuritySettings: Codable {
    let biometricEnabled: Bool
    let biometricType: BiometricType
    let pinEnabled: Bool
    let sessionTimeout: Int // minutes
    let requirePinForTransactions: Bool
    let requireBiometricForLargeTransactions: Bool
    let largeTransactionThreshold: Double
    let maxLoginAttempts: Int
    let lockoutDuration: Int // minutes
}

struct SecurityEvent: Codable {
    let id: String
    let type: SecurityEventType
    let severity: SecuritySeverity
    let description: String
    let timestamp: String
    let deviceInfo: DeviceInfo
    let location: LocationInfo?
    let resolved: Bool
}

enum SecurityEventType: String, Codable {
    case loginAttempt = "login_attempt"
    case failedLogin = "failed_login"
    case suspiciousActivity = "suspicious_activity"
    case largeTransaction = "large_transaction"
    case deviceChange = "device_change"
    case locationChange = "location_change"
    case biometricFailure = "biometric_failure"
    case pinFailure = "pin_failure"
}

enum SecuritySeverity: String, Codable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
    
    var color: String {
        switch self {
        case .low: return "green"
        case .medium: return "orange"
        case .high: return "red"
        case .critical: return "purple"
        }
    }
}

struct DeviceInfo: Codable {
    let deviceId: String
    let deviceName: String
    let osVersion: String
    let appVersion: String
    let isJailbroken: Bool
    let hasVPN: Bool
    let hasProxy: Bool
}

struct LocationInfo: Codable {
    let latitude: Double
    let longitude: Double
    let country: String
    let city: String
    let accuracy: Double
}

// MARK: - Security Service
class SecurityService: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var securitySettings: SecuritySettings
    @Published var securityEvents: [SecurityEvent] = []
    @Published var isBiometricAvailable = false
    @Published var currentBiometricType: BiometricType = .none
    
    private var cancellables = Set<AnyCancellable>()
    private let keychain = KeychainService()
    
    init() {
        // Initialize with default security settings
        securitySettings = SecuritySettings(
            biometricEnabled: false,
            biometricType: .none,
            pinEnabled: true,
            sessionTimeout: 15, // 15 minutes
            requirePinForTransactions: true,
            requireBiometricForLargeTransactions: true,
            largeTransactionThreshold: 10000, // NAD 10,000
            maxLoginAttempts: 5,
            lockoutDuration: 30 // 30 minutes
        )
        
        checkBiometricAvailability()
        loadSecurityEvents()
    }
    
    // MARK: - Biometric Authentication
    func authenticateWithBiometrics(reason: String) -> AnyPublisher<Bool, Error> {
        return Future<Bool, Error> { [weak self] promise in
            let context = LAContext()
            var error: NSError?
            
            guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
                promise(.failure(error ?? SecurityError.biometricNotAvailable))
                return
            }
            
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, error in
                DispatchQueue.main.async {
                    if success {
                        self?.logSecurityEvent(.loginAttempt, severity: .low, description: "Successful biometric authentication")
                        promise(.success(true))
                    } else {
                        self?.logSecurityEvent(.biometricFailure, severity: .medium, description: "Biometric authentication failed")
                        promise(.failure(error ?? SecurityError.biometricAuthenticationFailed))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - PIN Authentication
    func authenticateWithPIN(_ pin: String) -> AnyPublisher<Bool, Error> {
        return Future<Bool, Error> { [weak self] promise in
            // Simulate PIN validation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                let isValid = self?.validatePIN(pin) ?? false
                
                if isValid {
                    self?.logSecurityEvent(.loginAttempt, severity: .low, description: "Successful PIN authentication")
                    promise(.success(true))
                } else {
                    self?.logSecurityEvent(.pinFailure, severity: .medium, description: "Invalid PIN entered")
                    promise(.failure(SecurityError.invalidPIN))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Transaction Security
    func authorizeTransaction(amount: Double, method: String) -> AnyPublisher<Bool, Error> {
        return Future<Bool, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(SecurityError.unknown))
                return
            }
            
            // Check if transaction requires additional authentication
            let requiresBiometric = self.securitySettings.requireBiometricForLargeTransactions && 
                                  amount >= self.securitySettings.largeTransactionThreshold
            
            if requiresBiometric {
                self.authenticateWithBiometrics(reason: "Authorize transaction of NAD \(amount)")
                    .sink(
                        receiveCompletion: { completion in
                            if case .failure(let error) = completion {
                                promise(.failure(error))
                            }
                        },
                        receiveValue: { success in
                            if success {
                                self.logSecurityEvent(.largeTransaction, severity: .high, description: "Large transaction authorized: NAD \(amount)")
                                promise(.success(true))
                            } else {
                                promise(.failure(SecurityError.transactionNotAuthorized))
                            }
                        }
                    )
                    .store(in: &self.cancellables)
            } else {
                self.logSecurityEvent(.loginAttempt, severity: .low, description: "Transaction authorized: NAD \(amount)")
                promise(.success(true))
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Device Security
    func checkDeviceSecurity() -> AnyPublisher<DeviceSecurityReport, Error> {
        return Future<DeviceSecurityReport, Error> { promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                // Demo device security check
                let report = DeviceSecurityReport(
                    isSecure: true,
                    isJailbroken: false,
                    hasVPN: false,
                    hasProxy: false,
                    securityScore: 95,
                    recommendations: [
                        "Enable automatic app updates",
                        "Use strong device passcode"
                    ]
                )
                promise(.success(report))
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Encryption
    func encryptSensitiveData(_ data: String) -> String {
        // Simple encryption for demo - in production use proper encryption
        let key = "BuffrEncryptionKey2025"
        let encrypted = data.data(using: .utf8)?.base64EncodedString() ?? ""
        return encrypted
    }
    
    func decryptSensitiveData(_ encryptedData: String) -> String {
        // Simple decryption for demo - in production use proper decryption
        guard let data = Data(base64Encoded: encryptedData),
              let decrypted = String(data: data, encoding: .utf8) else {
            return ""
        }
        return decrypted
    }
    
    // MARK: - Security Monitoring
    func monitorSuspiciousActivity() -> AnyPublisher<[SecurityEvent], Error> {
        return Future<[SecurityEvent], Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                // Demo suspicious activity monitoring
                let suspiciousEvents = self?.securityEvents.filter { $0.severity == .high || $0.severity == .critical } ?? []
                promise(.success(suspiciousEvents))
            }
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Private Methods
    private func checkBiometricAvailability() {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            isBiometricAvailable = true
            
            switch context.biometryType {
            case .faceID:
                currentBiometricType = .faceID
            case .touchID:
                currentBiometricType = .touchID
            default:
                currentBiometricType = .none
            }
        } else {
            isBiometricAvailable = false
            currentBiometricType = .none
        }
    }
    
    private func validatePIN(_ pin: String) -> Bool {
        // Demo PIN validation - in production, use secure PIN storage
        let storedPIN = "1234" // This should be stored securely
        return pin == storedPIN
    }
    
    private func logSecurityEvent(_ type: SecurityEventType, severity: SecuritySeverity, description: String) {
        let event = SecurityEvent(
            id: "SEC_\(Int.random(in: 100000...999999))",
            type: type,
            severity: severity,
            description: description,
            timestamp: ISO8601DateFormatter().string(from: Date()),
            deviceInfo: getCurrentDeviceInfo(),
            location: nil, // Would get from location service
            resolved: false
        )
        
        securityEvents.insert(event, at: 0) // Add to beginning of array
        
        // Keep only last 100 events
        if securityEvents.count > 100 {
            securityEvents = Array(securityEvents.prefix(100))
        }
    }
    
    private func getCurrentDeviceInfo() -> DeviceInfo {
        return DeviceInfo(
            deviceId: UIDevice.current.identifierForVendor?.uuidString ?? "unknown",
            deviceName: UIDevice.current.name,
            osVersion: UIDevice.current.systemVersion,
            appVersion: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0",
            isJailbroken: false, // Would implement jailbreak detection
            hasVPN: false, // Would implement VPN detection
            hasProxy: false // Would implement proxy detection
        )
    }
    
    private func loadSecurityEvents() {
        // Demo security events
        securityEvents = [
            SecurityEvent(
                id: "SEC_001",
                type: .loginAttempt,
                severity: .low,
                description: "Successful login from registered device",
                timestamp: "2025-01-14T10:00:00Z",
                deviceInfo: getCurrentDeviceInfo(),
                location: nil,
                resolved: true
            ),
            SecurityEvent(
                id: "SEC_002",
                type: .largeTransaction,
                severity: .high,
                description: "Large transaction of NAD 25,000 authorized",
                timestamp: "2025-01-14T09:30:00Z",
                deviceInfo: getCurrentDeviceInfo(),
                location: nil,
                resolved: true
            )
        ]
    }
}

// MARK: - Supporting Models
struct DeviceSecurityReport: Codable {
    let isSecure: Bool
    let isJailbroken: Bool
    let hasVPN: Bool
    let hasProxy: Bool
    let securityScore: Int
    let recommendations: [String]
}

enum SecurityError: Error, LocalizedError {
    case biometricNotAvailable
    case biometricAuthenticationFailed
    case invalidPIN
    case transactionNotAuthorized
    case deviceNotSecure
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .biometricNotAvailable:
            return "Biometric authentication is not available on this device"
        case .biometricAuthenticationFailed:
            return "Biometric authentication failed"
        case .invalidPIN:
            return "Invalid PIN entered"
        case .transactionNotAuthorized:
            return "Transaction not authorized"
        case .deviceNotSecure:
            return "Device security check failed"
        case .unknown:
            return "An unknown security error occurred"
        }
    }
}
