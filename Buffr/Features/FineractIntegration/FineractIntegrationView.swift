//
//  FineractIntegrationView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

struct FineractIntegrationView: View {
    @StateObject private var fineractService = FineractService()
    @State private var username = ""
    @State private var password = ""
    @State private var showingAlert = false
    @State private var alertMessage = ""
    @State private var isLoading = false
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if fineractService.isAuthenticated {
                    // Main Fineract Dashboard
                    fineractDashboard
                } else {
                    // Authentication View
                    authenticationView
                }
            }
            .background(Color(red: 0.98, green: 0.98, blue: 0.98)) // #FAFAFA
            .navigationTitle("Core Banking")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    // MARK: - Authentication View
    private var authenticationView: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "building.2.fill")
                        .font(.system(size: 48))
                        .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85)) // #00B4D8
                    
                    Text("Apache Fineract Integration")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Connect to your core banking system")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 40)
                
                // Login Form
                VStack(spacing: 16) {
                    TextField("Username", text: $username)
                        .textFieldStyle(FineractTextFieldStyle())
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    
                    SecureField("Password", text: $password)
                        .textFieldStyle(FineractTextFieldStyle())
                    
                    Button(action: authenticate) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            } else {
                                Text("Connect to Fineract")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(red: 0.0, green: 0.71, blue: 0.85)) // #00B4D8
                        .cornerRadius(12)
                        .shadow(color: Color(red: 0.0, green: 0.71, blue: 0.85).opacity(0.3), radius: 4, x: 0, y: 2)
                    }
                    .disabled(username.isEmpty || password.isEmpty || isLoading)
                }
                .padding(.horizontal, 16)
                
                // Info Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("About Apache Fineract")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        InfoRow(
                            icon: "globe",
                            title: "Open Source",
                            description: "Mature platform with open APIs"
                        )
                        
                        InfoRow(
                            icon: "building.2",
                            title: "Core Banking",
                            description: "Reliable and robust banking solution"
                        )
                        
                        InfoRow(
                            icon: "person.3",
                            title: "Microfinance",
                            description: "Serving the world's underbanked"
                        )
                    }
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                .padding(.horizontal, 16)
                
                Spacer()
            }
        }
        .alert("Authentication", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Fineract Dashboard
    private var fineractDashboard: some View {
        VStack(spacing: 0) {
            // Tab Selection
            HStack(spacing: 0) {
                TabButton(title: "Accounts", isSelected: selectedTab == 0) {
                    selectedTab = 0
                }
                
                TabButton(title: "Transactions", isSelected: selectedTab == 1) {
                    selectedTab = 1
                }
                
                TabButton(title: "Loans", isSelected: selectedTab == 2) {
                    selectedTab = 2
                }
                
                TabButton(title: "Settings", isSelected: selectedTab == 3) {
                    selectedTab = 3
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            
            // Content
            TabView(selection: $selectedTab) {
                // Accounts Tab
                accountsTab
                    .tag(0)
                
                // Transactions Tab
                transactionsTab
                    .tag(1)
                
                // Loans Tab
                loansTab
                    .tag(2)
                
                // Settings Tab
                settingsTab
                    .tag(3)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        }
    }
    
    // MARK: - Accounts Tab
    private var accountsTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Account Summary Cards
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                    AccountSummaryCard(
                        title: "Savings Accounts",
                        count: "3",
                        balance: "N$12,450.00",
                        color: Color(red: 0.0, green: 0.8, blue: 0.32) // #00C851
                    )
                    
                    AccountSummaryCard(
                        title: "Loan Accounts",
                        count: "1",
                        balance: "N$5,200.00",
                        color: Color(red: 1.0, green: 0.27, blue: 0.27) // #FF4444
                    )
                }
                .padding(.horizontal, 16)
                
                // Recent Activity
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Activity")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 16)
                    
                    LazyVStack(spacing: 8) {
                        ForEach(0..<5) { index in
                            TransactionRow(
                                title: "Savings Deposit",
                                amount: "+N$500.00",
                                date: "Today",
                                type: .deposit
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Transactions Tab
    private var transactionsTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Transaction Filters
                HStack {
                    Button("All") { }
                        .buttonStyle(FilterButtonStyle(isSelected: true))
                    
                    Button("Deposits") { }
                        .buttonStyle(FilterButtonStyle(isSelected: false))
                    
                    Button("Withdrawals") { }
                        .buttonStyle(FilterButtonStyle(isSelected: false))
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                
                // Transaction List
                LazyVStack(spacing: 8) {
                    ForEach(0..<10) { index in
                        TransactionRow(
                            title: index % 2 == 0 ? "Savings Deposit" : "Loan Payment",
                            amount: index % 2 == 0 ? "+N$\(500 + index * 100).00" : "-N$\(200 + index * 50).00",
                            date: "\(index + 1) days ago",
                            type: index % 2 == 0 ? .deposit : .withdrawal
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Loans Tab
    private var loansTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Loan Summary
                VStack(spacing: 12) {
                    Text("Active Loans")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    LoanSummaryCard(
                        loanNumber: "LN-001",
                        principal: "N$10,000.00",
                        outstanding: "N$5,200.00",
                        nextPayment: "N$450.00",
                        dueDate: "15 Feb 2025"
                    )
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                .padding(.horizontal, 16)
                
                // Quick Actions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Actions")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 16)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                        QuickActionButton(
                            title: "Make Payment",
                            icon: "creditcard.fill",
                            color: Color(red: 0.0, green: 0.71, blue: 0.85) // #00B4D8
                        ) {
                            // Make payment action
                        }
                        
                        QuickActionButton(
                            title: "View Schedule",
                            icon: "calendar",
                            color: Color(red: 0.56, green: 0.16, blue: 0.69) // #9C27B0
                        ) {
                            // View schedule action
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Settings Tab
    private var settingsTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Connection Status
                VStack(spacing: 12) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color(red: 0.0, green: 0.8, blue: 0.32)) // #00C851
                        
                        Text("Connected to Fineract")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Spacer()
                    }
                    
                    Text("Successfully connected to Apache Fineract core banking system")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                .padding(.horizontal, 16)
                
                // Settings Options
                VStack(spacing: 0) {
                    SettingsRow(
                        title: "Sync Frequency",
                        subtitle: "Every 15 minutes",
                        icon: "arrow.clockwise"
                    ) {
                        // Sync settings
                    }
                    
                    Divider()
                        .padding(.leading, 50)
                    
                    SettingsRow(
                        title: "Auto Backup",
                        subtitle: "Enabled",
                        icon: "icloud.fill"
                    ) {
                        // Backup settings
                    }
                    
                    Divider()
                        .padding(.leading, 50)
                    
                    SettingsRow(
                        title: "Notifications",
                        subtitle: "All enabled",
                        icon: "bell.fill"
                    ) {
                        // Notification settings
                    }
                }
                .background(Color.white)
                .cornerRadius(12)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                .padding(.horizontal, 16)
                
                // Disconnect Button
                Button(action: disconnect) {
                    Text("Disconnect from Fineract")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.27, blue: 0.27)) // #FF4444
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(red: 1.0, green: 0.27, blue: 0.27), lineWidth: 1)
                        )
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Helper Methods
    private func authenticate() {
        isLoading = true
        
        Task {
            do {
                let success = try await fineractService.authenticate(username: username, password: password)
                await MainActor.run {
                    isLoading = false
                    if success {
                        alertMessage = "Successfully connected to Fineract core banking system!"
                        // Load payment types and charges after successful authentication
                        Task {
                            await loadFineractData()
                        }
                    } else {
                        alertMessage = "Authentication failed. Please check your credentials."
                    }
                    showingAlert = true
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    alertMessage = "Connection failed: \(error.localizedDescription)"
                    showingAlert = true
                }
            }
        }
    }
    
    private func loadFineractData() async {
        do {
            // Load critical data needed for transactions
            let _ = try await fineractService.getPaymentTypes()
            let _ = try await fineractService.getCharges()
            print("✅ Fineract data loaded successfully")
        } catch {
            print("❌ Failed to load Fineract data: \(error.localizedDescription)")
        }
    }
    
    private func disconnect() {
        fineractService.logout()
    }
}

// MARK: - Supporting Views
struct FineractTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85)) // #00B4D8
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
    }
}

struct AccountSummaryCard: View {
    let title: String
    let count: String
    let balance: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
            
            Text(count)
                .font(.system(size: 24, weight: .bold, design: .monospaced))
                .foregroundColor(color)
            
            Text(balance)
                .font(.system(size: 16, weight: .semibold, design: .monospaced))
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct TransactionRow: View {
    let title: String
    let amount: String
    let date: String
    let type: TransactionType
    
    enum TransactionType {
        case deposit, withdrawal, payment
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: typeIcon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(typeColor)
                .cornerRadius(20)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Text(date)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(amount)
                .font(.system(size: 16, weight: .semibold, design: .monospaced))
                .foregroundColor(amountColor)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(8)
    }
    
    private var typeIcon: String {
        switch type {
        case .deposit:
            return "arrow.down.circle.fill"
        case .withdrawal:
            return "arrow.up.circle.fill"
        case .payment:
            return "creditcard.fill"
        }
    }
    
    private var typeColor: Color {
        switch type {
        case .deposit:
            return Color(red: 0.0, green: 0.8, blue: 0.32) // #00C851
        case .withdrawal:
            return Color(red: 1.0, green: 0.27, blue: 0.27) // #FF4444
        case .payment:
            return Color(red: 0.0, green: 0.71, blue: 0.85) // #00B4D8
        }
    }
    
    private var amountColor: Color {
        switch type {
        case .deposit:
            return Color(red: 0.0, green: 0.8, blue: 0.32) // #00C851
        case .withdrawal, .payment:
            return Color(red: 1.0, green: 0.27, blue: 0.27) // #FF4444
        }
    }
}

struct LoanSummaryCard: View {
    let loanNumber: String
    let principal: String
    let outstanding: String
    let nextPayment: String
    let dueDate: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(loanNumber)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("Active")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(red: 0.0, green: 0.8, blue: 0.32)) // #00C851
                    .cornerRadius(8)
            }
            
            VStack(spacing: 8) {
                HStack {
                    Text("Principal:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(principal)
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundColor(.primary)
                }
                
                HStack {
                    Text("Outstanding:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(outstanding)
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundColor(Color(red: 1.0, green: 0.27, blue: 0.27)) // #FF4444
                }
                
                HStack {
                    Text("Next Payment:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(nextPayment)
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundColor(.primary)
                }
                
                HStack {
                    Text("Due Date:")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(dueDate)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                }
            }
        }
    }
}

struct FilterButtonStyle: ButtonStyle {
    let isSelected: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(isSelected ? .white : Color(red: 0.0, green: 0.71, blue: 0.85))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color(red: 0.0, green: 0.71, blue: 0.85) : Color.white)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color(red: 0.0, green: 0.71, blue: 0.85), lineWidth: 1)
            )
    }
}

struct SettingsRow: View {
    let title: String
    let subtitle: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(red: 0.0, green: 0.71, blue: 0.85)) // #00B4D8
                    .frame(width: 20)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .padding(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
struct FineractIntegrationView_Previews: PreviewProvider {
    static var previews: some View {
        FineractIntegrationView()
    }
}
