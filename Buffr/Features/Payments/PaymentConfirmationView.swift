//
//  PaymentConfirmationView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Purpose: Payment confirmation and verification screen
//  Location: Features/Payments/PaymentConfirmationView.swift
//

import SwiftUI

struct PaymentConfirmationView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isProcessing = false
    @State private var showSuccess = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var selectedPaymentMethod = "Buffr Wallet"
    @State private var showBiometricAuth = false
    @State private var isAuthenticated = false
    
    let billType: String
    let accountNumber: String
    let amount: String
    let reference: String
    
    let paymentMethods = [
        PaymentMethod(id: "wallet", name: "Buffr Wallet", icon: "creditcard.fill", balance: 2500.0),
        PaymentMethod(id: "bank", name: "Bank Account", icon: "building.columns.fill", balance: 8500.0),
        PaymentMethod(id: "card", name: "Debit Card", icon: "creditcard", balance: 1200.0)
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Payment Summary
                    paymentSummarySection
                    
                    // Payment Method Selection
                    paymentMethodSection
                    
                    // Security Notice
                    securityNoticeSection
                    
                    // Action Buttons
                    actionButtonsSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Confirm Payment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.secondary)
                }
            }
        }
        .sheet(isPresented: $showBiometricAuth) {
            BiometricAuthView(isAuthenticated: $isAuthenticated)
        }
        .alert("Payment Error", isPresented: $showError) {
            Button("OK") {
                showError = false
            }
        } message: {
            Text(errorMessage)
        }
        .fullScreenCover(isPresented: $showSuccess) {
            PaymentSuccessView(
                billType: billType,
                amount: amount,
                reference: reference
            )
        }
    }
    
    private var paymentSummarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Payment Summary")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            VStack(spacing: 16) {
                // Bill type and account
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Bill Type")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(billType)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Account")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Text(accountNumber)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                }
                
                Divider()
                
                // Amount
                HStack {
                    Text("Amount")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("N$\(amount)")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                }
                
                // Reference
                if !reference.isEmpty {
                    HStack {
                        Text("Reference")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Text(reference)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.primary)
                    }
                }
                
                // Transaction fee
                HStack {
                    Text("Transaction Fee")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text("N$2.50")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.secondary)
                }
                
                Divider()
                
                // Total
                HStack {
                    Text("Total")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Text("N$\(String(format: "%.2f", (Double(amount) ?? 0) + 2.50))")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                }
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
    }
    
    private var paymentMethodSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Payment Method")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                ForEach(paymentMethods) { method in
                    PaymentMethodRow(
                        method: method,
                        isSelected: selectedPaymentMethod == method.name
                    ) {
                        selectedPaymentMethod = method.name
                    }
                }
            }
        }
    }
    
    private var securityNoticeSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "shield.checkered")
                    .font(.system(size: 20))
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Secure Payment")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text("Your payment is protected with end-to-end encryption")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
            }
            .padding(16)
            .background(Color(red: 0.0, green: 0.7, blue: 0.85).opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    private var actionButtonsSection: some View {
        VStack(spacing: 16) {
            // Confirm Payment Button
            Button(action: {
                showBiometricAuth = true
            }) {
                HStack {
                    if isProcessing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Confirm Payment")
                    }
                }
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.0, green: 0.7, blue: 0.85),
                            Color(red: 0.0, green: 0.6, blue: 0.75)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(12)
            }
            .disabled(isProcessing)
            .opacity(isProcessing ? 0.6 : 1.0)
            .onChange(of: isAuthenticated) { authenticated in
                if authenticated {
                    processPayment()
                }
            }
            
            // Cancel Button
            Button(action: {
                dismiss()
            }) {
                Text("Cancel")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color(.systemGray5))
                    .cornerRadius(12)
            }
        }
    }
    
    private func processPayment() {
        isProcessing = true
        
        // Simulate payment processing
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isProcessing = false
            
            // Simulate success (in real app, check actual payment result)
            let success = Bool.random() ? true : false
            
            if success {
                showSuccess = true
            } else {
                errorMessage = "Payment failed. Please try again or use a different payment method."
                showError = true
            }
        }
    }
}

struct PaymentMethod: Identifiable {
    let id: String
    let name: String
    let icon: String
    let balance: Double
}

struct PaymentMethodRow: View {
    let method: PaymentMethod
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Method icon
                ZStack {
                    Circle()
                        .fill(isSelected ? Color(red: 0.0, green: 0.7, blue: 0.85).opacity(0.2) : Color(.systemGray6))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: method.icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(isSelected ? Color(red: 0.0, green: 0.7, blue: 0.85) : .secondary)
                }
                
                // Method details
                VStack(alignment: .leading, spacing: 4) {
                    Text(method.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text("Balance: N$\(Int(method.balance))")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Selection indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                } else {
                    Image(systemName: "circle")
                        .font(.system(size: 20))
                        .foregroundColor(.secondary)
                }
            }
            .padding(16)
            .background(
                isSelected ? Color(red: 0.0, green: 0.7, blue: 0.85).opacity(0.1) : Color(.systemBackground)
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color(red: 0.0, green: 0.7, blue: 0.85) : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct BiometricAuthView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var isAuthenticated: Bool
    @State private var isAuthenticating = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Biometric icon
            Image(systemName: "faceid")
                .font(.system(size: 80))
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            
            VStack(spacing: 16) {
                Text("Authenticate Payment")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.primary)
                
                Text("Use Face ID or Touch ID to confirm your payment")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
            
            // Authenticate button
            Button(action: {
                authenticate()
            }) {
                HStack {
                    if isAuthenticating {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "faceid")
                        Text("Authenticate")
                    }
                }
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                .cornerRadius(12)
            }
            .disabled(isAuthenticating)
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .background(Color(.systemGroupedBackground))
    }
    
    private func authenticate() {
        isAuthenticating = true
        
        // Simulate biometric authentication
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isAuthenticating = false
            isAuthenticated = true
            dismiss()
        }
    }
}

struct PaymentSuccessView: View {
    @Environment(\.dismiss) private var dismiss
    let billType: String
    let amount: String
    let reference: String
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Success icon
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
            }
            
            VStack(spacing: 16) {
                Text("Payment Successful!")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.primary)
                
                Text("Your \(billType) bill payment of N$\(amount) has been processed successfully")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            // Transaction details
            VStack(spacing: 12) {
                DetailRow(title: "Reference", value: reference)
                DetailRow(title: "Amount", value: "N$\(amount)")
                DetailRow(title: "Date", value: DateFormatter.shortDate.string(from: Date()))
                DetailRow(title: "Time", value: DateFormatter.shortTime.string(from: Date()))
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
            .padding(.horizontal, 40)
            
            Spacer()
            
            // Done button
            Button(action: {
                dismiss()
            }) {
                Text("Done")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color(red: 0.0, green: 0.7, blue: 0.85))
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .background(Color(.systemGroupedBackground))
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.primary)
        }
    }
}

extension DateFormatter {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter
    }()
    
    static let shortTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }()
}

#Preview {
    PaymentConfirmationView(
        billType: "Electricity",
        accountNumber: "123456789",
        amount: "450.00",
        reference: "ELEC001"
    )
}
