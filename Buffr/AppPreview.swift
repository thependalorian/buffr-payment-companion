//
//  AppPreview.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Comprehensive app preview showing all key screens
//

import SwiftUI

struct AppPreview: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Home Dashboard
            HomeDashboardPreview()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }
                .tag(0)
            
            // Transactions
            TransactionHistoryPreview()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Transactions")
                }
                .tag(1)
            
            // Wallet
            WalletPreview()
                .tabItem {
                    Image(systemName: "wallet.pass.fill")
                    Text("Wallet")
                }
                .tag(2)
            
            // AI Companion
            AICompanionPreview()
                .tabItem {
                    Image(systemName: "brain.head.profile")
                    Text("AI")
                }
                .tag(3)
            
            // Settings
            SettingsPreview()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
                .tag(4)
        }
        .accentColor(Color(red: 0.0, green: 0.16, blue: 0.84)) // Buffr Primary
    }
}

// MARK: - Home Dashboard Preview

struct HomeDashboardPreview: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Good morning, John")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text("Welcome back to Buffr")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 40, height: 40)
                    }
                    .padding(.horizontal)
                    
                    // Balance Card
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Total Balance")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        Text("N$ 12,450.00")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        HStack {
                            Image(systemName: "arrow.up.right")
                                .foregroundColor(.green)
                            Text("+2.5% this month")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                    .padding(24)
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 2)
                    .padding(.horizontal)
                    
                    // Quick Actions
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Quick Actions")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        HStack(spacing: 16) {
                            QuickActionButton(icon: "arrow.up.right", title: "Send\nMoney", color: .blue)
                            QuickActionButton(icon: "qrcode.viewfinder", title: "Scan\nQR", color: .green)
                            QuickActionButton(icon: "creditcard", title: "Add\nCard", color: .orange)
                            QuickActionButton(icon: "ellipsis", title: "More", color: .gray)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Recent Transactions
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Recent Transactions")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 12) {
                            TransactionRow(icon: "arrow.down.left", title: "Received from Jane", amount: "+N$500.00", color: .green)
                            TransactionRow(icon: "arrow.up.right", title: "Sent to Shop", amount: "-N$150.00", color: .red)
                            TransactionRow(icon: "creditcard", title: "Card Payment", amount: "-N$89.00", color: .red)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Buffr")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Transaction History Preview

struct TransactionHistoryPreview: View {
    var body: some View {
        NavigationView {
            List {
                Section("Today") {
                    TransactionRow(icon: "arrow.down.left", title: "Received from Jane", amount: "+N$500.00", color: .green)
                    TransactionRow(icon: "arrow.up.right", title: "Sent to Shop", amount: "-N$150.00", color: .red)
                }
                
                Section("Yesterday") {
                    TransactionRow(icon: "creditcard", title: "Card Payment", amount: "-N$89.00", color: .red)
                    TransactionRow(icon: "qrcode", title: "QR Payment", amount: "-N$25.00", color: .red)
                }
                
                Section("This Week") {
                    TransactionRow(icon: "banknote", title: "Cash Deposit", amount: "+N$1000.00", color: .green)
                    TransactionRow(icon: "building.columns", title: "Bank Transfer", amount: "-N$200.00", color: .red)
                }
            }
            .navigationTitle("Transactions")
            .searchable(text: .constant(""))
        }
    }
}

// MARK: - Wallet Preview

struct WalletPreview: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Payment Card
                    VStack(alignment: .leading, spacing: 24) {
                        HStack {
                            Spacer()
                            Image(systemName: "creditcard.fill")
                                .font(.title)
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("•••• •••• •••• 1234")
                                .font(.title3)
                                .foregroundColor(.white)
                            
                            HStack {
                                Text("JOHN DOE")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Text("12/25")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .padding(24)
                    .frame(height: 200)
                    .background(
                        LinearGradient(
                            colors: [Color.blue, Color.blue.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)
                    
                    // Quick Actions
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Quick Actions")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        HStack(spacing: 16) {
                            QuickActionButton(icon: "arrow.up.right", title: "Send\nMoney", color: .blue)
                            QuickActionButton(icon: "qrcode.viewfinder", title: "Scan\nQR", color: .green)
                            QuickActionButton(icon: "creditcard", title: "Add\nCard", color: .orange)
                            QuickActionButton(icon: "ellipsis", title: "More", color: .gray)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Account Summary
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Account Summary")
                            .font(.headline)
                            .fontWeight(.semibold)
                        
                        VStack(spacing: 12) {
                            SummaryRow(title: "Available Balance", amount: "N$12,450.00", color: .green)
                            SummaryRow(title: "Pending Transactions", amount: "N$150.00", color: .orange)
                            SummaryRow(title: "Monthly Spending", amount: "N$2,340.00", color: .red)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("Wallet")
        }
    }
}

// MARK: - AI Companion Preview

struct AICompanionPreview: View {
    @State private var messageText = ""
    
    var body: some View {
        NavigationView {
            VStack {
                // Chat Messages
                ScrollView {
                    VStack(spacing: 16) {
                        // Welcome Message
                        HStack {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Image(systemName: "brain.head.profile")
                                        .foregroundColor(.white)
                                )
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Buffr AI Assistant")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Text("Hello! I'm your AI financial companion. How can I help you today?")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(16)
                        .padding(.horizontal)
                        
                        // User Message
                        HStack {
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 8) {
                                Text("Show me my spending this month")
                                    .font(.body)
                                    .foregroundColor(.white)
                            }
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(16)
                        }
                        .padding(.horizontal)
                        
                        // AI Response
                        HStack {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Image(systemName: "brain.head.profile")
                                        .foregroundColor(.white)
                                )
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Buffr AI Assistant")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Text("Your spending this month is N$2,340.00. Here's a breakdown:\n• Food & Dining: N$890\n• Transportation: N$450\n• Shopping: N$600\n• Bills: N$400")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(16)
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
                
                // Input Area
                HStack(spacing: 12) {
                    TextField("Ask me anything...", text: $messageText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button(action: {}) {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Color.blue)
                            .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("AI Companion")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Settings Preview

struct SettingsPreview: View {
    var body: some View {
        NavigationView {
            List {
                // Profile Section
                Section {
                    HStack(spacing: 16) {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 60, height: 60)
                        
                        VStack(alignment: .leading) {
                            Text("John Doe")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Text("john.doe@example.com")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 8)
                }
                
                // Account Settings
                Section("Account") {
                    SettingsRow(icon: "person.circle", title: "Personal Information", color: .blue)
                    SettingsRow(icon: "creditcard", title: "Payment Methods", color: .green)
                    SettingsRow(icon: "building.columns", title: "Bank Accounts", color: .orange)
                }
                
                // Security Settings
                Section("Security") {
                    SettingsRow(icon: "lock.shield", title: "Change Password", color: .red)
                    SettingsRow(icon: "touchid", title: "Biometric Authentication", color: .purple)
                    SettingsRow(icon: "eye.slash", title: "Privacy Settings", color: .gray)
                }
                
                // App Settings
                Section("App") {
                    SettingsRow(icon: "bell", title: "Notifications", color: .orange)
                    SettingsRow(icon: "globe", title: "Language", color: .blue)
                    SettingsRow(icon: "moon", title: "Dark Mode", color: .indigo)
                }
                
                // Support
                Section("Support") {
                    SettingsRow(icon: "questionmark.circle", title: "Help Center", color: .blue)
                    SettingsRow(icon: "envelope", title: "Contact Support", color: .green)
                    SettingsRow(icon: "info.circle", title: "About", color: .gray)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

// MARK: - Supporting Views

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct TransactionRow: View {
    let icon: String
    let title: String
    let amount: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                
                Text("2 hours ago")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(amount)
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .padding(.vertical, 4)
    }
}

struct SummaryRow: View {
    let title: String
    let amount: String
    let color: Color
    
    var body: some View {
        HStack {
            Text(title)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text(amount)
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24, height: 24)
            
            Text(title)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Preview

#Preview {
    AppPreview()
}
