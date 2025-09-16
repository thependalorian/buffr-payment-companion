import SwiftUI

// MARK: - Privacy Settings View
struct PrivacySettingsView: View {
    @StateObject private var dataPrivacyService = DataPrivacyService()
    @State private var privacySettings: PrivacySettings
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingSuccessAlert = false
    @State private var showingDataSharingAlert = false
    
    init(privacySettings: PrivacySettings) {
        self._privacySettings = State(initialValue: privacySettings)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Financial Data Privacy Section
                    financialDataSection
                    
                    // Device Access Section
                    deviceAccessSection
                    
                    // Transaction Privacy Section
                    transactionPrivacySection
                    
                    // Data Sharing Summary
                    dataSharingSummarySection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle("Privacy Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        savePrivacySettings()
                    }
                    .disabled(isLoading)
                }
            }
            .alert("Success", isPresented: $showingSuccessAlert) {
                Button("OK") { }
            } message: {
                Text("Privacy settings updated successfully")
            }
            .alert("Data Sharing", isPresented: $showingDataSharingAlert) {
                Button("OK") { }
            } message: {
                Text("Your data sharing preferences have been updated. This helps us improve Buffr's services while protecting your privacy.")
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }
    
    // MARK: - Financial Data Privacy Section
    private var financialDataSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Financial Data Privacy")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                PrivacyToggleRow(
                    title: "Show Transaction History",
                    description: "Allow viewing of your transaction history in the app",
                    isOn: $privacySettings.showTransactionHistory,
                    icon: "list.bullet.rectangle"
                )
                
                PrivacyToggleRow(
                    title: "Show Savings Goals",
                    description: "Display your savings goals and progress",
                    isOn: $privacySettings.showSavingsGoals,
                    icon: "target"
                )
                
                PrivacyToggleRow(
                    title: "Show Loan Status",
                    description: "Display your loan information and status",
                    isOn: $privacySettings.showLoanStatus,
                    icon: "doc.text"
                )
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Device Access Section
    private var deviceAccessSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Device Access")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                PrivacyToggleRow(
                    title: "Biometric Access",
                    description: "Use fingerprint or face ID for secure access",
                    isOn: $privacySettings.allowBiometricAccess,
                    icon: "touchid"
                )
                
                PrivacyToggleRow(
                    title: "Location for Transactions",
                    description: "Use location data to enhance transaction security",
                    isOn: $privacySettings.allowLocationForTransactions,
                    icon: "location"
                )
                
                PrivacyToggleRow(
                    title: "Contact Access",
                    description: "Access contacts to find friends for money transfers",
                    isOn: $privacySettings.allowContactAccess,
                    icon: "person.2"
                )
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Transaction Privacy Section
    private var transactionPrivacySection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Transaction Privacy")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                PrivacyInfoCard(
                    title: "Transaction Encryption",
                    description: "All transactions are encrypted end-to-end",
                    status: "Active",
                    statusColor: .buffrSuccess,
                    icon: "lock.shield"
                )
                
                PrivacyInfoCard(
                    title: "Data Storage",
                    description: "Your financial data is stored securely in Namibia",
                    status: "Secure",
                    statusColor: .buffrSuccess,
                    icon: "server.rack"
                )
                
                PrivacyInfoCard(
                    title: "Regulatory Compliance",
                    description: "Fully compliant with Namibian financial regulations",
                    status: "Compliant",
                    statusColor: .buffrSuccess,
                    icon: "checkmark.seal"
                )
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Data Sharing Summary Section
    private var dataSharingSummarySection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Data Sharing Summary")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            let summary = dataPrivacyService.getDataSharingSummary()
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "chart.pie")
                        .font(.system(size: 20))
                        .foregroundColor(.buffrPrimary)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Data Sharing Level")
                            .font(.buffrBody)
                            .fontWeight(.semibold)
                            .foregroundColor(.buffrText)
                        
                        Text("\(summary.enabledSettings) of \(summary.totalSettings) settings enabled")
                            .font(.buffrCaption)
                            .foregroundColor(.buffrTextSecondary)
                    }
                    
                    Spacer()
                    
                    Text("\(Int(summary.percentage))%")
                        .font(.buffrHeadline)
                        .fontWeight(.bold)
                        .foregroundColor(sharingLevelColor(summary))
                }
                
                // Progress Bar
                ProgressView(value: summary.percentage, total: 100)
                    .progressViewStyle(LinearProgressViewStyle(tint: sharingLevelColor(summary)))
                    .scaleEffect(x: 1, y: 2, anchor: .center)
                
                // Sharing Level Description
                HStack {
                    Image(systemName: sharingLevelIcon(summary))
                        .foregroundColor(sharingLevelColor(summary))
                    
                    Text(sharingLevelDescription(summary))
                        .font(.buffrCaption)
                        .foregroundColor(.buffrTextSecondary)
                    
                    Spacer()
                }
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Helper Methods
    private func savePrivacySettings() {
        isLoading = true
        
        Task {
            do {
                try await dataPrivacyService.updatePrivacySettings(privacySettings, userId: UUID()) // TODO: Get actual user ID
                await MainActor.run {
                    self.isLoading = false
                    self.showingSuccessAlert = true
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to update privacy settings: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    private func sharingLevelColor(_ summary: DataSharingSummary) -> Color {
        if summary.isMinimalSharing {
            return .buffrSuccess
        } else if summary.isModerateSharing {
            return .buffrWarning
        } else {
            return .buffrError
        }
    }
    
    private func sharingLevelIcon(_ summary: DataSharingSummary) -> String {
        if summary.isMinimalSharing {
            return "shield.checkered"
        } else if summary.isModerateSharing {
            return "shield.lefthalf.filled"
        } else {
            return "shield.lefthalf.filled.badge.checkmark"
        }
    }
    
    private func sharingLevelDescription(_ summary: DataSharingSummary) -> String {
        if summary.isMinimalSharing {
            return "Minimal data sharing - Maximum privacy"
        } else if summary.isModerateSharing {
            return "Moderate data sharing - Balanced approach"
        } else {
            return "Full data sharing - Enhanced features"
        }
    }
}

// MARK: - Privacy Toggle Row
struct PrivacyToggleRow: View {
    let title: String
    let description: String
    @Binding var isOn: Bool
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.buffrPrimary)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.buffrBody)
                    .fontWeight(.medium)
                    .foregroundColor(.buffrText)
                
                Text(description)
                    .font(.buffrCaption)
                    .foregroundColor(.buffrTextSecondary)
            }
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: .buffrPrimary))
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Privacy Info Card
struct PrivacyInfoCard: View {
    let title: String
    let description: String
    let status: String
    let statusColor: Color
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.buffrPrimary)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.buffrBody)
                    .fontWeight(.medium)
                    .foregroundColor(.buffrText)
                
                Text(description)
                    .font(.buffrCaption)
                    .foregroundColor(.buffrTextSecondary)
            }
            
            Spacer()
            
            Text(status)
                .font(.buffrCaption)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(statusColor)
                .cornerRadius(6)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    PrivacySettingsView(
        privacySettings: PrivacySettings()
    )
}
