//
//  BiometricConfirmationView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Biometric confirmation view for payments and transactions
//

import SwiftUI
import LocalAuthentication

struct BiometricConfirmationView: View {
    @StateObject private var biometricService = BiometricPaymentService.shared
    @Environment(\.dismiss) private var dismiss
    
    let amount: Double
    let recipient: String
    let transactionType: TransactionType
    let onSuccess: () -> Void
    let onFailure: (BiometricError) -> Void
    
    @State private var showingError = false
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {
            // Background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    // Don't dismiss on background tap for security
                }
            
            // Confirmation Card
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    // Biometric Icon
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.1))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: biometricService.biometricIcon)
                            .font(.system(size: 32))
                            .foregroundColor(.blue)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Confirm Payment")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Use \(biometricService.biometricDisplayName) to confirm this transaction")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                
                // Transaction Details
                VStack(spacing: 16) {
                    // Amount
                    VStack(spacing: 4) {
                        Text("Amount")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("N$\(amount, specifier: "%.2f")")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                    }
                    
                    // Recipient
                    VStack(spacing: 4) {
                        Text("To")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(recipient)
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    
                    // Transaction Type
                    VStack(spacing: 4) {
                        Text("Type")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(transactionType.displayName)
                            .font(.body)
                            .fontWeight(.medium)
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
                
                // Action Buttons
                VStack(spacing: 12) {
                    // Authenticate Button
                    Button(action: authenticatePayment) {
                        HStack {
                            if biometricService.isAuthenticating {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: biometricService.biometricIcon)
                                    .font(.title3)
                            }
                            
                            Text(biometricService.isAuthenticating ? "Authenticating..." : "Confirm with \(biometricService.biometricDisplayName)")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(biometricService.canUseBiometric ? Color.blue : Color.gray)
                        )
                    }
                    .disabled(!biometricService.canUseBiometric || biometricService.isAuthenticating)
                    
                    // Cancel Button
                    Button(action: { dismiss() }) {
                        Text("Cancel")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(12)
                    }
                }
            }
            .padding(24)
            .background(Color(.systemBackground))
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 20)
        }
        .alert("Authentication Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            // Auto-trigger authentication when view appears
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if biometricService.canUseBiometric {
                    authenticatePayment()
                }
            }
        }
    }
    
    private func authenticatePayment() {
        biometricService.authenticateForPayment(
            amount: amount,
            recipient: recipient,
            transactionType: transactionType
        ) { result in
            switch result {
            case .success:
                onSuccess()
                dismiss()
            case .failure(let error):
                errorMessage = error.localizedDescription
                showingError = true
                onFailure(error)
            }
        }
    }
}

// MARK: - Group Payment Confirmation

struct GroupPaymentConfirmationView: View {
    @StateObject private var biometricService = BiometricPaymentService.shared
    @Environment(\.dismiss) private var dismiss
    
    let groupId: UUID
    let amount: Double
    let recipient: String
    let onSuccess: () -> Void
    let onFailure: (BiometricError) -> Void
    
    @State private var showingError = false
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {
            // Background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    // Don't dismiss on background tap for security
                }
            
            // Confirmation Card
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    // Group Icon
                    ZStack {
                        Circle()
                            .fill(Color.green.opacity(0.1))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "person.3.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.green)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Confirm Group Payment")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Use \(biometricService.biometricDisplayName) to confirm this group transaction")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                
                // Transaction Details
                VStack(spacing: 16) {
                    // Amount
                    VStack(spacing: 4) {
                        Text("Amount")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("N$\(amount, specifier: "%.2f")")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                    }
                    
                    // Recipient
                    VStack(spacing: 4) {
                        Text("To")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(recipient)
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    
                    // Group Payment Badge
                    HStack {
                        Image(systemName: "person.3.fill")
                            .font(.caption)
                            .foregroundColor(.green)
                        
                        Text("Group Payment")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.green)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(8)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
                
                // Action Buttons
                VStack(spacing: 12) {
                    // Authenticate Button
                    Button(action: authenticateGroupPayment) {
                        HStack {
                            if biometricService.isAuthenticating {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: biometricService.biometricIcon)
                                    .font(.title3)
                            }
                            
                            Text(biometricService.isAuthenticating ? "Authenticating..." : "Confirm with \(biometricService.biometricDisplayName)")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(biometricService.canUseBiometric ? Color.green : Color.gray)
                        )
                    }
                    .disabled(!biometricService.canUseBiometric || biometricService.isAuthenticating)
                    
                    // Cancel Button
                    Button(action: { dismiss() }) {
                        Text("Cancel")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(12)
                    }
                }
            }
            .padding(24)
            .background(Color(.systemBackground))
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 20)
        }
        .alert("Authentication Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            // Auto-trigger authentication when view appears
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if biometricService.canUseBiometric {
                    authenticateGroupPayment()
                }
            }
        }
    }
    
    private func authenticateGroupPayment() {
        biometricService.authenticateForGroupPayment(
            groupId: groupId,
            amount: amount,
            recipient: recipient
        ) { result in
            switch result {
            case .success:
                onSuccess()
                dismiss()
            case .failure(let error):
                errorMessage = error.localizedDescription
                showingError = true
                onFailure(error)
            }
        }
    }
}

// MARK: - Wallet Access Confirmation

struct WalletAccessConfirmationView: View {
    @StateObject private var biometricService = BiometricPaymentService.shared
    @Environment(\.dismiss) private var dismiss
    
    let onSuccess: () -> Void
    let onFailure: (BiometricError) -> Void
    
    @State private var showingError = false
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {
            // Background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    // Don't dismiss on background tap for security
                }
            
            // Confirmation Card
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    // Wallet Icon
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.1))
                            .frame(width: 80, height: 80)
                        
                        Image(systemName: "creditcard.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.blue)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Access Wallet")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Use \(biometricService.biometricDisplayName) to access your wallet securely")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                
                // Security Info
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "shield.checkered")
                            .font(.title3)
                            .foregroundColor(.green)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Secure Access")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Text("Your wallet information is protected")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    
                    HStack {
                        Image(systemName: "lock.shield")
                            .font(.title3)
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Biometric Protection")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Text("Only you can access your wallet")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
                
                // Action Buttons
                VStack(spacing: 12) {
                    // Authenticate Button
                    Button(action: authenticateWalletAccess) {
                        HStack {
                            if biometricService.isAuthenticating {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: biometricService.biometricIcon)
                                    .font(.title3)
                            }
                            
                            Text(biometricService.isAuthenticating ? "Authenticating..." : "Access with \(biometricService.biometricDisplayName)")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(biometricService.canUseBiometric ? Color.blue : Color.gray)
                        )
                    }
                    .disabled(!biometricService.canUseBiometric || biometricService.isAuthenticating)
                    
                    // Cancel Button
                    Button(action: { dismiss() }) {
                        Text("Cancel")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(12)
                    }
                }
            }
            .padding(24)
            .background(Color(.systemBackground))
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 20)
        }
        .alert("Authentication Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            // Auto-trigger authentication when view appears
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if biometricService.canUseBiometric {
                    authenticateWalletAccess()
                }
            }
        }
    }
    
    private func authenticateWalletAccess() {
        biometricService.authenticateForWalletAccess { result in
            switch result {
            case .success:
                onSuccess()
                dismiss()
            case .failure(let error):
                errorMessage = error.localizedDescription
                showingError = true
                onFailure(error)
            }
        }
    }
}

// MARK: - Preview

#Preview("Payment Confirmation") {
    BiometricConfirmationView(
        amount: 150.00,
        recipient: "John Doe",
        transactionType: .sendMoney,
        onSuccess: { print("Payment confirmed") },
        onFailure: { error in print("Payment failed: \(error)") }
    )
}

#Preview("Group Payment Confirmation") {
    GroupPaymentConfirmationView(
        groupId: UUID(),
        amount: 75.50,
        recipient: "Sarah Smith",
        onSuccess: { print("Group payment confirmed") },
        onFailure: { error in print("Group payment failed: \(error)") }
    )
}

#Preview("Wallet Access Confirmation") {
    WalletAccessConfirmationView(
        onSuccess: { print("Wallet access granted") },
        onFailure: { error in print("Wallet access failed: \(error)") }
    )
}
