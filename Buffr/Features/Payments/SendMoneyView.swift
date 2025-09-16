//
//  SendMoneyView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

struct SendMoneyView: View {
    @StateObject private var walletService = WalletService()
    @StateObject private var paymentService = PaymentService()
    @StateObject private var biometricService = BiometricPaymentService.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedWallet: Wallet?
    @State private var recipientPhone = ""
    @State private var amount = ""
    @State private var description = ""
    @State private var selectedCurrency = "NAD"
    @State private var isLoading = false
    @State private var showConfirmation = false
    @State private var showBiometricConfirmation = false
    @State private var errorMessage = ""
    @State private var showError = false
    
    private let currencies = ["NAD", "USD", "ZAR", "BWP"]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: .buffrSpacingL) {
                    // Recipient Information
                    recipientSection
                    
                    // Amount and Description
                    amountSection
                    
                    // Send Money Button
                    sendMoneyButton
                }
                .padding(.horizontal, .buffrSpacingM)
                .padding(.top, .buffrSpacingM)
            }
            .background(Color.buffrBackground)
            .navigationTitle("Send Money")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Back") {
                        dismiss()
                    }
                    .foregroundColor(.buffrPrimary)
                }
            }
        }
        .alert("Send Money", isPresented: $showConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Confirm") {
                if biometricService.canUseBiometric {
                    showBiometricConfirmation = true
                } else {
                    sendMoney()
                }
            }
        } message: {
            Text("Send \(formatCurrency(amount)) to \(recipientPhone)?")
        }
        .fullScreenCover(isPresented: $showBiometricConfirmation) {
            BiometricConfirmationView(
                amount: Double(amount) ?? 0.0,
                recipient: recipientPhone,
                transactionType: .sendMoney,
                onSuccess: {
                    sendMoney()
                },
                onFailure: { error in
                    errorMessage = error.localizedDescription
                    showError = true
                }
            )
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            // loadWallets() // No longer needed as wallet selection is removed
        }
    }
    
    // MARK: - Header Section (Removed as per wireframe, navigation title used instead)
    // private var headerSection: some View { ... }

    // MARK: - Wallet Selection Section (Removed as per wireframe)
    // private var walletSelectionSection: some View { ... }

    // MARK: - Recipient Section
    private var recipientSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingS) {
            Text("To")
                .font(.buffrSubheadline)
                .foregroundColor(.buffrTextSecondary)
            
            HStack {
                TextField("Contact/Phone/QR Search", text: $recipientPhone)
                    .font(.buffrBody)
                    .foregroundColor(.buffrText)
                
                Button(action: {
                    // QR Scanner action
                }) {
                    Image(systemName: "qrcode.viewfinder")
                        .foregroundColor(.buffrPrimary)
                }
            }
            .padding(.buffrSpacingM)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Amount Section - Updated to match wireframe
    private var amountSection: some View {
        VStack(alignment: .leading, spacing: .buffrSpacingS) {
            Text("Amount")
                .font(.buffrSubheadline)
                .foregroundColor(.buffrTextSecondary)
            
            HStack {
                Text("N$")
                    .font(.buffrTitle3)
                    .foregroundColor(.buffrText)
                
                TextField("0.00", text: $amount)
                    .font(.buffrTitle3)
                    .keyboardType(.decimalPad)
            }
            .padding(.buffrSpacingM)
            .background(Color.buffrSurface)
            .cornerRadius(12)
            
            Text("Message (Optional)")
                .font(.buffrSubheadline)
                .foregroundColor(.buffrTextSecondary)
            
            TextField("What's this for?", text: $description)
                .font(.buffrBody)
                .foregroundColor(.buffrText)
                .padding(.buffrSpacingM)
                .background(Color.buffrSurface)
                .cornerRadius(12)
        }
    }
    
    // MARK: - Summary Section - Updated to match wireframe
    private var sendMoneyButton: some View {
        Button(action: {
            showConfirmation = true
        }) {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Text("Send Money")
                        .font(.buffrHeadline)
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(isFormValid ? Color.buffrPrimary : Color.buffrGray300)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!isFormValid || isLoading)
    }
    
    // MARK: - Helper Methods
    private var isFormValid: Bool {
        return selectedWallet != nil &&
               !recipientPhone.isEmpty &&
               !amount.isEmpty &&
               Double(amount) ?? 0 > 0
    }
    
    private func formatCurrency(_ amount: String) -> String {
        guard let amountValue = Double(amount), amountValue > 0 else {
            return "N$0.00"
        }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = selectedCurrency
        formatter.locale = Locale(identifier: "en_NA")
        
        return formatter.string(from: NSNumber(value: amountValue)) ?? "N$0.00"
    }
    
    private func loadWallets() {
        walletService.loadWallets()
        selectedWallet = walletService.getDefaultWallet()
    }
    
    private func sendMoney() {
        guard let wallet = selectedWallet,
              let amountValue = Decimal(string: amount) else {
            return
        }
        
        isLoading = true
        
        Task {
            do {
                _ = try await walletService.sendMoney(
                    from: wallet,
                    to: recipientPhone,
                    amount: amountValue,
                    description: description.isEmpty ? nil : description
                )
                
                await MainActor.run {
                    isLoading = false
                    dismiss()
                }
                
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                    showError = true
                }
            }
        }
    }
}

// MARK: - Custom Text Field Style
struct PaymentTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.buffrSpacingM)
            .background(Color.buffrSurface)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.buffrBorder, lineWidth: 1)
            )
    }
}

// MARK: - Preview
struct SendMoneyView_Previews: PreviewProvider {
    static var previews: some View {
        SendMoneyView()
    }
}
