//
//  BiometricPaymentService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Service for biometric authentication of payments and transactions
//

import Foundation
import LocalAuthentication
import Combine
import SwiftUI

class BiometricPaymentService: ObservableObject {
    static let shared = BiometricPaymentService()
    
    @Published var isBiometricAvailable = false
    @Published var biometricType: BiometricType = .none
    @Published var isBiometricEnabled = false
    @Published var isAuthenticating = false
    @Published var authenticationError: String?
    
    private let context = LAContext()
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        checkBiometricAvailability()
        loadBiometricSettings()
    }
    
    // MARK: - Biometric Availability
    
    func checkBiometricAvailability() {
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            isBiometricAvailable = true
            biometricType = getBiometricType()
        } else {
            isBiometricAvailable = false
            biometricType = .none
        }
    }
    
    private func getBiometricType() -> BiometricType {
        switch context.biometryType {
        case .faceID:
            return .faceID
        case .touchID:
            return .touchID
        case .opticID:
            return .opticID
        default:
            return .none
        }
    }
    
    // MARK: - Biometric Authentication
    
    func authenticateForPayment(
        amount: Double,
        recipient: String,
        transactionType: TransactionType,
        completion: @escaping (Result<Bool, BiometricError>) -> Void
    ) {
        guard isBiometricAvailable && isBiometricEnabled else {
            completion(.failure(.biometricNotAvailable))
            return
        }
        
        isAuthenticating = true
        authenticationError = nil
        
        let reason = getAuthenticationReason(
            amount: amount,
            recipient: recipient,
            transactionType: transactionType
        )
        
        context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: reason
        ) { [weak self] success, error in
            DispatchQueue.main.async {
                self?.isAuthenticating = false
                
                if success {
                    // Log successful authentication
                    self?.logAuthenticationSuccess(transactionType: transactionType, amount: amount)
                    completion(.success(true))
                } else {
                    let biometricError = self?.handleAuthenticationError(error) ?? .authenticationFailed
                    self?.authenticationError = biometricError.localizedDescription
                    completion(.failure(biometricError))
                }
            }
        }
    }
    
    func authenticateForTransaction(
        transaction: PaymentTransaction,
        completion: @escaping (Result<Bool, BiometricError>) -> Void
    ) {
        authenticateForPayment(
            amount: transaction.amount,
            recipient: transaction.recipient,
            transactionType: transaction.type,
            completion: completion
        )
    }
    
    func authenticateForGroupPayment(
        groupId: UUID,
        amount: Double,
        recipient: String,
        completion: @escaping (Result<Bool, BiometricError>) -> Void
    ) {
        authenticateForPayment(
            amount: amount,
            recipient: recipient,
            transactionType: .groupPayment,
            completion: completion
        )
    }
    
    func authenticateForWalletAccess(
        completion: @escaping (Result<Bool, BiometricError>) -> Void
    ) {
        guard isBiometricAvailable && isBiometricEnabled else {
            completion(.failure(.biometricNotAvailable))
            return
        }
        
        isAuthenticating = true
        authenticationError = nil
        
        let reason = "Authenticate to access your Buffr wallet"
        
        context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: reason
        ) { [weak self] success, error in
            DispatchQueue.main.async {
                self?.isAuthenticating = false
                
                if success {
                    completion(.success(true))
                } else {
                    let biometricError = self?.handleAuthenticationError(error) ?? .authenticationFailed
                    self?.authenticationError = biometricError.localizedDescription
                    completion(.failure(biometricError))
                }
            }
        }
    }
    
    // MARK: - Settings Management
    
    func enableBiometricAuthentication() {
        isBiometricEnabled = true
        UserDefaults.standard.set(true, forKey: "biometric_enabled")
        
        // Log biometric enablement
        logBiometricSettingChange(enabled: true)
    }
    
    func disableBiometricAuthentication() {
        isBiometricEnabled = false
        UserDefaults.standard.set(false, forKey: "biometric_enabled")
        
        // Log biometric disablement
        logBiometricSettingChange(enabled: false)
    }
    
    private func loadBiometricSettings() {
        isBiometricEnabled = UserDefaults.standard.bool(forKey: "biometric_enabled")
    }
    
    // MARK: - Helper Methods
    
    private func getAuthenticationReason(
        amount: Double,
        recipient: String,
        transactionType: TransactionType
    ) -> String {
        let formattedAmount = String(format: "N$%.2f", amount)
        
        switch transactionType {
        case .sendMoney:
            return "Confirm payment of \(formattedAmount) to \(recipient)"
        case .groupPayment:
            return "Confirm group payment of \(formattedAmount) to \(recipient)"
        case .billPayment:
            return "Confirm bill payment of \(formattedAmount) to \(recipient)"
        case .loanRepayment:
            return "Confirm loan repayment of \(formattedAmount)"
        case .savingsDeposit:
            return "Confirm savings deposit of \(formattedAmount)"
        case .withdrawal:
            return "Confirm withdrawal of \(formattedAmount)"
        case .transfer:
            return "Confirm transfer of \(formattedAmount) to \(recipient)"
        }
    }
    
    private func handleAuthenticationError(_ error: Error?) -> BiometricError {
        guard let error = error as? LAError else {
            return .authenticationFailed
        }
        
        switch error.code {
        case .userCancel:
            return .userCancelled
        case .userFallback:
            return .userFallback
        case .systemCancel:
            return .systemCancelled
        case .passcodeNotSet:
            return .passcodeNotSet
        case .biometryNotAvailable:
            return .biometricNotAvailable
        case .biometryNotEnrolled:
            return .biometricNotEnrolled
        case .biometryLockout:
            return .biometricLockout
        case .authenticationFailed:
            return .authenticationFailed
        default:
            return .unknown(error.localizedDescription)
        }
    }
    
    // MARK: - Logging
    
    private func logAuthenticationSuccess(transactionType: TransactionType, amount: Double) {
        // Log successful biometric authentication
        print("✅ Biometric authentication successful for \(transactionType.rawValue) - N$\(amount)")
        
        // You can integrate with your analytics service here
        // AnalyticsService.shared.track("biometric_authentication_success", properties: [
        //     "transaction_type": transactionType.rawValue,
        //     "amount": amount
        // ])
    }
    
    private func logBiometricSettingChange(enabled: Bool) {
        print("🔐 Biometric authentication \(enabled ? "enabled" : "disabled")")
        
        // You can integrate with your analytics service here
        // AnalyticsService.shared.track("biometric_setting_changed", properties: [
        //     "enabled": enabled
        // ])
    }
    
    // MARK: - Computed Properties
    
    var biometricIcon: String {
        switch biometricType {
        case .faceID:
            return "faceid"
        case .touchID:
            return "touchid"
        case .opticID:
            return "opticid"
        case .none:
            return "lock"
        }
    }
    
    var biometricDisplayName: String {
        switch biometricType {
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        case .opticID:
            return "Optic ID"
        case .none:
            return "Biometric"
        }
    }
    
    var canUseBiometric: Bool {
        return isBiometricAvailable && isBiometricEnabled
    }
}

// MARK: - Data Models

enum BiometricType: String, CaseIterable {
    case none = "none"
    case faceID = "faceid"
    case touchID = "touchid"
    case opticID = "opticid"
    
    var displayName: String {
        switch self {
        case .none:
            return "None"
        case .faceID:
            return "Face ID"
        case .touchID:
            return "Touch ID"
        case .opticID:
            return "Optic ID"
        }
    }
}

enum TransactionType: String, CaseIterable {
    case sendMoney = "send_money"
    case groupPayment = "group_payment"
    case billPayment = "bill_payment"
    case loanRepayment = "loan_repayment"
    case savingsDeposit = "savings_deposit"
    case withdrawal = "withdrawal"
    case transfer = "transfer"
    
    var displayName: String {
        switch self {
        case .sendMoney:
            return "Send Money"
        case .groupPayment:
            return "Group Payment"
        case .billPayment:
            return "Bill Payment"
        case .loanRepayment:
            return "Loan Repayment"
        case .savingsDeposit:
            return "Savings Deposit"
        case .withdrawal:
            return "Withdrawal"
        case .transfer:
            return "Transfer"
        }
    }
}

struct PaymentTransaction {
    let id: UUID
    let amount: Double
    let recipient: String
    let type: TransactionType
    let description: String?
    let timestamp: Date
    
    init(
        id: UUID = UUID(),
        amount: Double,
        recipient: String,
        type: TransactionType,
        description: String? = nil,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.amount = amount
        self.recipient = recipient
        self.type = type
        self.description = description
        self.timestamp = timestamp
    }
}

// MARK: - Error Types

enum BiometricError: LocalizedError {
    case biometricNotAvailable
    case biometricNotEnrolled
    case biometricLockout
    case passcodeNotSet
    case userCancelled
    case userFallback
    case systemCancelled
    case authenticationFailed
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .biometricNotAvailable:
            return "Biometric authentication is not available on this device"
        case .biometricNotEnrolled:
            return "No biometric data is enrolled. Please set up Face ID or Touch ID in Settings"
        case .biometricLockout:
            return "Biometric authentication is locked. Please use your passcode to unlock"
        case .passcodeNotSet:
            return "Passcode is not set. Please set up a passcode in Settings"
        case .userCancelled:
            return "Authentication was cancelled by user"
        case .userFallback:
            return "User chose to use passcode instead"
        case .systemCancelled:
            return "Authentication was cancelled by system"
        case .authenticationFailed:
            return "Biometric authentication failed. Please try again"
        case .unknown(let message):
            return "Authentication error: \(message)"
        }
    }
}

// MARK: - Biometric Settings View

struct BiometricSettingsView: View {
    @StateObject private var biometricService = BiometricPaymentService.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    HStack {
                        Image(systemName: biometricService.biometricIcon)
                            .font(.title2)
                            .foregroundColor(.blue)
                            .frame(width: 30)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(biometricService.biometricDisplayName)
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Text(biometricService.isBiometricAvailable ? "Available" : "Not Available")
                                .font(.caption)
                                .foregroundColor(biometricService.isBiometricAvailable ? .green : .red)
                        }
                        
                        Spacer()
                        
                        if biometricService.isBiometricAvailable {
                            Toggle("", isOn: $biometricService.isBiometricEnabled)
                                .onChange(of: biometricService.isBiometricEnabled) { enabled in
                                    if enabled {
                                        biometricService.enableBiometricAuthentication()
                                    } else {
                                        biometricService.disableBiometricAuthentication()
                                    }
                                }
                        }
                    }
                    .padding(.vertical, 8)
                } header: {
                    Text("Biometric Authentication")
                } footer: {
                    if biometricService.isBiometricAvailable {
                        Text("Use \(biometricService.biometricDisplayName) to confirm payments and access your wallet securely.")
                    } else {
                        Text("Biometric authentication is not available on this device. Please set up Face ID or Touch ID in Settings.")
                    }
                }
                
                if biometricService.isBiometricAvailable && biometricService.isBiometricEnabled {
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Protected Actions")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                ProtectedActionRow(
                                    icon: "arrow.up.right",
                                    title: "Send Money",
                                    description: "All money transfers require biometric confirmation"
                                )
                                
                                ProtectedActionRow(
                                    icon: "person.3.fill",
                                    title: "Group Payments",
                                    description: "Group wallet transactions require biometric confirmation"
                                )
                                
                                ProtectedActionRow(
                                    icon: "creditcard.fill",
                                    title: "Wallet Access",
                                    description: "Viewing wallet details requires biometric confirmation"
                                )
                                
                                ProtectedActionRow(
                                    icon: "banknote.fill",
                                    title: "Bill Payments",
                                    description: "All bill payments require biometric confirmation"
                                )
                            }
                        }
                        .padding(.vertical, 8)
                    } header: {
                        Text("Security Features")
                    }
                }
            }
            .navigationTitle("Biometric Security")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ProtectedActionRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.shield.fill")
                .font(.caption)
                .foregroundColor(.green)
        }
    }
}

#Preview {
    BiometricSettingsView()
}
