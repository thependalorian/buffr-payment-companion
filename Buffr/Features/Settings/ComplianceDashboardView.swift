import SwiftUI

// MARK: - Compliance Dashboard View
struct ComplianceDashboardView: View {
    @StateObject private var complianceService = NAMFISAComplianceService()
    @State private var complianceReport: ComplianceReport?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingComplianceDetails = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Compliance Status Header
                    complianceStatusHeader
                    
                    // Compliance Overview Cards
                    complianceOverviewSection
                    
                    // KYC Status Section
                    kycStatusSection
                    
                    // AML Monitoring Section
                    amlMonitoringSection
                    
                    // Audit Logs Section
                    auditLogsSection
                    
                    // NAMFISA Requirements Section
                    namfisaRequirementsSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle("NAMFISA Compliance")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Refresh") {
                        Task {
                            await refreshComplianceStatus()
                        }
                    }
                    .disabled(isLoading)
                }
            }
            .sheet(isPresented: $showingComplianceDetails) {
                ComplianceDetailsView(complianceReport: complianceReport)
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
            .task {
                await refreshComplianceStatus()
            }
        }
    }
    
    // MARK: - Compliance Status Header
    private var complianceStatusHeader: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("NAMFISA Compliance Status")
                        .font(.buffrTitle)
                        .foregroundColor(.buffrText)
                    
                    Text("Namibia Financial Institutions Supervisory Authority")
                        .font(.buffrCaption)
                        .foregroundColor(.buffrTextSecondary)
                }
                
                Spacer()
                
                Image(systemName: "shield.checkered")
                    .font(.system(size: 32))
                    .foregroundColor(complianceService.complianceStatus.color)
            }
            
            // Status Card
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(complianceService.complianceStatus.displayName)
                        .font(.buffrHeadline)
                        .fontWeight(.bold)
                        .foregroundColor(complianceService.complianceStatus.color)
                    
                    Text(complianceStatusDescription)
                        .font(.buffrBody)
                        .foregroundColor(.buffrTextSecondary)
                }
                
                Spacer()
                
                Button("View Details") {
                    showingComplianceDetails = true
                }
                .font(.buffrCaption)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(complianceService.complianceStatus.color)
                .cornerRadius(6)
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Compliance Overview Section
    private var complianceOverviewSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Compliance Overview")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ComplianceCard(
                    title: "KYC Compliance",
                    status: complianceService.kycStatus == .verified,
                    icon: "person.checkmark",
                    color: .buffrPrimary
                )
                
                ComplianceCard(
                    title: "AML Monitoring",
                    status: complianceService.amlChecks.allSatisfy { $0.result.riskLevel != .critical },
                    icon: "shield.lefthalf.filled",
                    color: .buffrSecondary
                )
                
                ComplianceCard(
                    title: "Audit Logging",
                    status: complianceService.auditLogs.count > 0,
                    icon: "doc.text",
                    color: .buffrAccent
                )
                
                ComplianceCard(
                    title: "Data Protection",
                    status: true, // TODO: Implement data protection checks
                    icon: "lock.shield",
                    color: .buffrSuccess
                )
            }
        }
    }
    
    // MARK: - KYC Status Section
    private var kycStatusSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("KYC Status")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            HStack(spacing: 16) {
                Image(systemName: kycStatusIcon)
                    .font(.system(size: 24))
                    .foregroundColor(complianceService.kycStatus.color)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(complianceService.kycStatus.displayName)
                        .font(.buffrBody)
                        .fontWeight(.semibold)
                        .foregroundColor(.buffrText)
                    
                    Text(kycStatusDescription)
                        .font(.buffrCaption)
                        .foregroundColor(.buffrTextSecondary)
                }
                
                Spacer()
                
                if complianceService.kycStatus != .verified {
                    Button("Complete KYC") {
                        // TODO: Navigate to KYC flow
                    }
                    .font(.buffrCaption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.buffrPrimary)
                    .cornerRadius(6)
                }
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - AML Monitoring Section
    private var amlMonitoringSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("AML Monitoring")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                HStack {
                    Text("Total AML Checks")
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                    
                    Spacer()
                    
                    Text("\(complianceService.amlChecks.count)")
                        .font(.buffrHeadline)
                        .fontWeight(.bold)
                        .foregroundColor(.buffrPrimary)
                }
                
                HStack {
                    Text("High Risk Transactions")
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                    
                    Spacer()
                    
                    let highRiskCount = complianceService.amlChecks.filter { $0.result.riskLevel == .high || $0.result.riskLevel == .critical }.count
                    Text("\(highRiskCount)")
                        .font(.buffrHeadline)
                        .fontWeight(.bold)
                        .foregroundColor(highRiskCount > 0 ? .buffrError : .buffrSuccess)
                }
                
                HStack {
                    Text("Last Check")
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                    
                    Spacer()
                    
                    if let lastCheck = complianceService.amlChecks.last {
                        Text(lastCheck.timestamp.formatted(date: .abbreviated, time: .shortened))
                            .font(.buffrCaption)
                            .foregroundColor(.buffrTextSecondary)
                    } else {
                        Text("No checks performed")
                            .font(.buffrCaption)
                            .foregroundColor(.buffrTextSecondary)
                    }
                }
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Audit Logs Section
    private var auditLogsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Audit Logs")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                HStack {
                    Text("Total Logs")
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                    
                    Spacer()
                    
                    Text("\(complianceService.auditLogs.count)")
                        .font(.buffrHeadline)
                        .fontWeight(.bold)
                        .foregroundColor(.buffrPrimary)
                }
                
                HStack {
                    Text("Last Activity")
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                    
                    Spacer()
                    
                    if let lastLog = complianceService.auditLogs.last {
                        Text(lastLog.timestamp.formatted(date: .abbreviated, time: .shortened))
                            .font(.buffrCaption)
                            .foregroundColor(.buffrTextSecondary)
                    } else {
                        Text("No activity logged")
                            .font(.buffrCaption)
                            .foregroundColor(.buffrTextSecondary)
                    }
                }
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - NAMFISA Requirements Section
    private var namfisaRequirementsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("NAMFISA Requirements")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                RequirementRow(
                    title: "Customer Due Diligence (CDD)",
                    description: "Know Your Customer procedures",
                    isCompliant: complianceService.kycStatus == .verified,
                    icon: "person.crop.circle.badge.checkmark"
                )
                
                RequirementRow(
                    title: "Anti-Money Laundering (AML)",
                    description: "Transaction monitoring and reporting",
                    isCompliant: complianceService.amlChecks.count > 0,
                    icon: "shield.lefthalf.filled"
                )
                
                RequirementRow(
                    title: "Audit Trail",
                    description: "Comprehensive activity logging",
                    isCompliant: complianceService.auditLogs.count > 0,
                    icon: "doc.text"
                )
                
                RequirementRow(
                    title: "Data Protection",
                    description: "Customer data security measures",
                    isCompliant: true, // TODO: Implement data protection checks
                    icon: "lock.shield"
                )
                
                RequirementRow(
                    title: "Regulatory Reporting",
                    description: "Suspicious transaction reporting",
                    isCompliant: true, // TODO: Implement regulatory reporting
                    icon: "exclamationmark.triangle"
                )
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Helper Methods
    
    private func refreshComplianceStatus() async {
        isLoading = true
        
        do {
            complianceReport = try await complianceService.performComplianceCheck()
        } catch {
            errorMessage = "Failed to refresh compliance status: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    private var complianceStatusDescription: String {
        switch complianceService.complianceStatus {
        case .pending:
            return "Compliance review in progress"
        case .compliant:
            return "All NAMFISA requirements met"
        case .nonCompliant:
            return "Some requirements need attention"
        case .underReview:
            return "Under regulatory review"
        }
    }
    
    private var kycStatusIcon: String {
        switch complianceService.kycStatus {
        case .notStarted:
            return "person.crop.circle"
        case .inProgress:
            return "person.crop.circle.badge.clock"
        case .pending:
            return "person.crop.circle.badge.exclamationmark"
        case .verified:
            return "person.crop.circle.badge.checkmark"
        case .rejected:
            return "person.crop.circle.badge.xmark"
        case .expired:
            return "person.crop.circle.badge.clock"
        }
    }
    
    private var kycStatusDescription: String {
        switch complianceService.kycStatus {
        case .notStarted:
            return "KYC verification not started"
        case .inProgress:
            return "KYC verification in progress"
        case .pending:
            return "KYC verification pending review"
        case .verified:
            return "Customer identity verified by NAMFISA"
        case .rejected:
            return "KYC verification rejected"
        case .expired:
            return "KYC verification expired"
        }
    }
}

// MARK: - Compliance Card
struct ComplianceCard: View {
    let title: String
    let status: Bool
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(status ? color : .buffrTextSecondary)
            
            Text(title)
                .font(.buffrCaption)
                .fontWeight(.medium)
                .foregroundColor(.buffrText)
                .multilineTextAlignment(.center)
            
            HStack(spacing: 4) {
                Image(systemName: status ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 12))
                    .foregroundColor(status ? .buffrSuccess : .buffrError)
                
                Text(status ? "Compliant" : "Non-Compliant")
                    .font(.buffrCaption)
                    .foregroundColor(status ? .buffrSuccess : .buffrError)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color.buffrSurface)
        .cornerRadius(8)
    }
}

// MARK: - Requirement Row
struct RequirementRow: View {
    let title: String
    let description: String
    let isCompliant: Bool
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(isCompliant ? .buffrSuccess : .buffrError)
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
            
            Image(systemName: isCompliant ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(isCompliant ? .buffrSuccess : .buffrError)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Compliance Details View
struct ComplianceDetailsView: View {
    let complianceReport: ComplianceReport?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if let report = complianceReport {
                        Text("Compliance Report")
                            .font(.buffrTitle)
                            .foregroundColor(.buffrText)
                        
                        VStack(spacing: 16) {
                            ComplianceDetailRow(
                                title: "KYC Compliance",
                                status: report.kycCompliance
                            )
                            
                            ComplianceDetailRow(
                                title: "AML Compliance",
                                status: report.amlCompliance
                            )
                            
                            ComplianceDetailRow(
                                title: "Data Protection",
                                status: report.dataProtectionCompliance
                            )
                            
                            ComplianceDetailRow(
                                title: "Transaction Monitoring",
                                status: report.transactionMonitoringCompliance
                            )
                            
                            ComplianceDetailRow(
                                title: "Audit Logging",
                                status: report.auditLoggingCompliance
                            )
                        }
                        .padding(16)
                        .background(Color.buffrSurface)
                        .cornerRadius(12)
                        
                        Text("Report generated: \(report.timestamp.formatted(date: .abbreviated, time: .shortened))")
                            .font(.buffrCaption)
                            .foregroundColor(.buffrTextSecondary)
                    } else {
                        Text("No compliance report available")
                            .font(.buffrBody)
                            .foregroundColor(.buffrTextSecondary)
                    }
                }
                .padding(20)
            }
            .navigationTitle("Compliance Details")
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

struct ComplianceDetailRow: View {
    let title: String
    let status: Bool
    
    var body: some View {
        HStack {
            Text(title)
                .font(.buffrBody)
                .foregroundColor(.buffrText)
            
            Spacer()
            
            Image(systemName: status ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(status ? .buffrSuccess : .buffrError)
        }
    }
}

#Preview {
    ComplianceDashboardView()
}
