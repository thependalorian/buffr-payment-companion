import Foundation
import LocalAuthentication
import Combine

// MARK: - Biometric Service Protocol
protocol BiometricServiceProtocol {
    var isBiometricAvailable: Bool { get }
    var biometricType: BiometricType { get }
    var isBiometricEnabled: Bool { get }
    
    func authenticateWithBiometrics(reason: String) -> AnyPublisher<Bool, BiometricError>
    func enableBiometricAuthentication() -> AnyPublisher<Bool, BiometricError>
    func disableBiometricAuthentication() -> AnyPublisher<Bool, BiometricError>
    func checkBiometricStatus() -> AnyPublisher<BiometricStatus, BiometricError>
}

// MARK: - Biometric Type Enum
enum BiometricType {
    case none
    case touchID
    case faceID
    case opticID
    
    var displayName: String {
        switch self {
        case .none:
            return "None"
        case .touchID:
            return "Touch ID"
        case .faceID:
            return "Face ID"
        case .opticID:
            return "Optic ID"
        }
    }
    
    var iconName: String {
        switch self {
        case .none:
            return "lock"
        case .touchID:
            return "touchid"
        case .faceID:
            return "faceid"
        case .opticID:
            return "opticid"
        }
    }
}

// MARK: - Biometric Status
struct BiometricStatus {
    let isAvailable: Bool
    let isEnabled: Bool
    let type: BiometricType
    let canEvaluate: Bool
    let error: BiometricError?
}

// MARK: - Biometric Service Implementation
class BiometricService: BiometricServiceProtocol, ObservableObject {
    private let context = LAContext()
    private let keychainService: KeychainServiceProtocol
    
    @Published var isBiometricAvailable: Bool = false
    @Published var biometricType: BiometricType = .none
    @Published var isBiometricEnabled: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init(keychainService: KeychainServiceProtocol) {
        self.keychainService = keychainService
        checkBiometricAvailability()
        loadBiometricStatus()
    }
    
    // MARK: - Biometric Authentication
    func authenticateWithBiometrics(reason: String) -> AnyPublisher<Bool, BiometricError> {
        return Future<Bool, BiometricError> { [weak self] promise in
            guard let self = self else {
                promise(.failure(.serviceUnavailable))
                return
            }
            
            let context = LAContext()
            context.localizedFallbackTitle = "Use Passcode"
            
            let policy: LAPolicy = .deviceOwnerAuthenticationWithBiometrics
            
            context.evaluatePolicy(policy, localizedReason: reason) { success, error in
                DispatchQueue.main.async {
                    if success {
                        promise(.success(true))
                    } else {
                        if let error = error as? LAError {
                            promise(.failure(self.mapLAErrorToBiometricError(error)))
                        } else {
                            promise(.failure(.authenticationFailed))
                        }
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func enableBiometricAuthentication() -> AnyPublisher<Bool, BiometricError> {
        return authenticateWithBiometrics(reason: "Enable biometric authentication for Buffr")
            .map { [weak self] success in
                if success {
                    self?.isBiometricEnabled = true
                    _ = self?.keychainService.storeString("enabled", for: KeychainKeys.biometricEnabled)
                }
                return success
            }
            .eraseToAnyPublisher()
    }
    
    func disableBiometricAuthentication() -> AnyPublisher<Bool, BiometricError> {
        return Future<Bool, BiometricError> { [weak self] promise in
            self?.isBiometricEnabled = false
            _ = self?.keychainService.delete(for: KeychainKeys.biometricEnabled)
            promise(.success(true))
        }
        .eraseToAnyPublisher()
    }
    
    func checkBiometricStatus() -> AnyPublisher<BiometricStatus, BiometricError> {
        return Future<BiometricStatus, BiometricError> { [weak self] promise in
            guard let self = self else {
                promise(.failure(.serviceUnavailable))
                return
            }
            
            let context = LAContext()
            var error: NSError?
            
            let canEvaluate = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
            
            let status = BiometricStatus(
                isAvailable: self.isBiometricAvailable,
                isEnabled: self.isBiometricEnabled,
                type: self.biometricType,
                canEvaluate: canEvaluate,
                error: error != nil ? self.mapLAErrorToBiometricError(LAError(_nsError: error!)) : nil
            )
            
            promise(.success(status))
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Private Methods
    private func checkBiometricAvailability() {
        let context = LAContext()
        var error: NSError?
        
        let canEvaluate = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        
        DispatchQueue.main.async { [weak self] in
            self?.isBiometricAvailable = canEvaluate
            
            if canEvaluate {
                switch context.biometryType {
                case .none:
                    self?.biometricType = .none
                case .touchID:
                    self?.biometricType = .touchID
                case .faceID:
                    self?.biometricType = .faceID
                case .opticID:
                    self?.biometricType = .opticID
                @unknown default:
                    self?.biometricType = .none
                }
            } else {
                self?.biometricType = .none
            }
        }
    }
    
    private func loadBiometricStatus() {
        let status = keychainService.retrieveString(for: KeychainKeys.biometricEnabled)
        isBiometricEnabled = status == "enabled"
    }
    
    private func mapLAErrorToBiometricError(_ error: LAError) -> BiometricError {
        switch error.code {
        case .biometryNotAvailable:
            return .notAvailable
        case .biometryNotEnrolled:
            return .notEnrolled
        case .biometryLockout:
            return .lockedOut
        case .userCancel:
            return .userCancelled
        case .userFallback:
            return .userFallback
        case .systemCancel:
            return .systemCancelled
        case .passcodeNotSet:
            return .passcodeNotSet
        case .touchIDNotAvailable:
            return .touchIDNotAvailable
        case .touchIDNotEnrolled:
            return .touchIDNotEnrolled
        case .touchIDLockout:
            return .touchIDLockout
        case .faceIDNotAvailable:
            return .faceIDNotAvailable
        case .faceIDNotEnrolled:
            return .faceIDNotEnrolled
        case .faceIDLockout:
            return .faceIDLockout
        case .appCancel:
            return .appCancelled
        case .invalidContext:
            return .invalidContext
        case .notInteractive:
            return .notInteractive
        default:
            return .unknown(error.localizedDescription)
        }
    }
}

// MARK: - Biometric Error
enum BiometricError: LocalizedError {
    case notAvailable
    case notEnrolled
    case lockedOut
    case userCancelled
    case userFallback
    case systemCancelled
    case passcodeNotSet
    case touchIDNotAvailable
    case touchIDNotEnrolled
    case touchIDLockout
    case faceIDNotAvailable
    case faceIDNotEnrolled
    case faceIDLockout
    case appCancelled
    case invalidContext
    case notInteractive
    case authenticationFailed
    case serviceUnavailable
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "Biometric authentication is not available on this device"
        case .notEnrolled:
            return "No biometric data is enrolled. Please set up biometric authentication in Settings"
        case .lockedOut:
            return "Biometric authentication is locked out. Please use your passcode"
        case .userCancelled:
            return "Authentication was cancelled by the user"
        case .userFallback:
            return "User chose to use fallback authentication"
        case .systemCancelled:
            return "Authentication was cancelled by the system"
        case .passcodeNotSet:
            return "Passcode is not set on this device"
        case .touchIDNotAvailable:
            return "Touch ID is not available on this device"
        case .touchIDNotEnrolled:
            return "Touch ID is not enrolled. Please set up Touch ID in Settings"
        case .touchIDLockout:
            return "Touch ID is locked out. Please use your passcode"
        case .faceIDNotAvailable:
            return "Face ID is not available on this device"
        case .faceIDNotEnrolled:
            return "Face ID is not enrolled. Please set up Face ID in Settings"
        case .faceIDLockout:
            return "Face ID is locked out. Please use your passcode"
        case .appCancelled:
            return "Authentication was cancelled by the app"
        case .invalidContext:
            return "Invalid authentication context"
        case .notInteractive:
            return "Authentication is not interactive"
        case .authenticationFailed:
            return "Biometric authentication failed"
        case .serviceUnavailable:
            return "Biometric service is unavailable"
        case .unknown(let message):
            return "Unknown biometric error: \(message)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .notAvailable, .touchIDNotAvailable, .faceIDNotAvailable:
            return "This device does not support biometric authentication"
        case .notEnrolled, .touchIDNotEnrolled, .faceIDNotEnrolled:
            return "Please set up biometric authentication in Settings > Face ID & Passcode or Touch ID & Passcode"
        case .lockedOut, .touchIDLockout, .faceIDLockout:
            return "Please use your passcode to unlock biometric authentication"
        case .passcodeNotSet:
            return "Please set up a passcode in Settings > Face ID & Passcode or Touch ID & Passcode"
        case .userCancelled, .userFallback:
            return "You can try again or use your passcode instead"
        case .systemCancelled, .appCancelled:
            return "Please try again"
        case .invalidContext:
            return "Please restart the app and try again"
        case .notInteractive:
            return "Please try again when the app is active"
        case .authenticationFailed:
            return "Please try again or use your passcode"
        case .serviceUnavailable:
            return "Please restart the app and try again"
        case .unknown:
            return "Please try again or contact support"
        }
    }
}

// MARK: - Biometric Authentication Manager
class BiometricAuthenticationManager: ObservableObject {
    private let biometricService: BiometricServiceProtocol
    private let keychainService: KeychainServiceProtocol
    
    @Published var isAuthenticated: Bool = false
    @Published var authenticationError: BiometricError?
    
    init(biometricService: BiometricServiceProtocol, keychainService: KeychainServiceProtocol) {
        self.biometricService = biometricService
        self.keychainService = keychainService
    }
    
    func authenticateForSensitiveOperation(operation: String) -> AnyPublisher<Bool, BiometricError> {
        let reason = "Authenticate to \(operation)"
        
        return biometricService.authenticateWithBiometrics(reason: reason)
            .handleEvents(
                receiveOutput: { [weak self] success in
                    self?.isAuthenticated = success
                },
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.authenticationError = error
                    }
                }
            )
            .eraseToAnyPublisher()
    }
    
    func authenticateForPayment(amount: Double, recipient: String) -> AnyPublisher<Bool, BiometricError> {
        let reason = "Authenticate to send N$\(String(format: "%.2f", amount)) to \(recipient)"
        return authenticateForSensitiveOperation(operation: reason)
    }
    
    func authenticateForLoanApplication(amount: Double) -> AnyPublisher<Bool, BiometricError> {
        let reason = "Authenticate to apply for a loan of N$\(String(format: "%.2f", amount))"
        return authenticateForSensitiveOperation(operation: reason)
    }
    
    func authenticateForAccountSettings() -> AnyPublisher<Bool, BiometricError> {
        return authenticateForSensitiveOperation(operation: "access account settings")
    }
}

// MARK: - Biometric Settings Manager
class BiometricSettingsManager: ObservableObject {
    private let biometricService: BiometricServiceProtocol
    private let keychainService: KeychainServiceProtocol
    
    @Published var isBiometricEnabled: Bool = false
    @Published var biometricType: BiometricType = .none
    @Published var isBiometricAvailable: Bool = false
    
    init(biometricService: BiometricServiceProtocol, keychainService: KeychainServiceProtocol) {
        self.biometricService = biometricService
        self.keychainService = keychainService
        
        loadBiometricSettings()
    }
    
    func toggleBiometricAuthentication() -> AnyPublisher<Bool, BiometricError> {
        if isBiometricEnabled {
            return biometricService.disableBiometricAuthentication()
                .handleEvents(receiveOutput: { [weak self] _ in
                    self?.isBiometricEnabled = false
                })
                .eraseToAnyPublisher()
        } else {
            return biometricService.enableBiometricAuthentication()
                .handleEvents(receiveOutput: { [weak self] _ in
                    self?.isBiometricEnabled = true
                })
                .eraseToAnyPublisher()
        }
    }
    
    func refreshBiometricStatus() {
        loadBiometricSettings()
    }
    
    private func loadBiometricSettings() {
        isBiometricAvailable = biometricService.isBiometricAvailable
        biometricType = biometricService.biometricType
        isBiometricEnabled = biometricService.isBiometricEnabled
    }
}

// MARK: - Keychain Keys Extension
extension KeychainKeys {
    static let biometricEnabled = "biometric_enabled"
    static let biometricData = "biometric_data"
}
