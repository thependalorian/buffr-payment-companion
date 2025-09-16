import SwiftUI

// MARK: - Data Export View
struct DataExportView: View {
    @StateObject private var dataPrivacyService = DataPrivacyService()
    @State private var exportRequest = DataExportRequest(userId: UUID()) // TODO: Get actual user ID
    @State private var exportHistory: [DataExportResponse] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingSuccessAlert = false
    @State private var showingDateRangePicker = false
    @State private var selectedDateRange: DateRange?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Export Options Section
                    exportOptionsSection
                    
                    // Custom Export Section
                    customExportSection
                    
                    // Export History Section
                    if !exportHistory.isEmpty {
                        exportHistorySection
                    }
                    
                    // Data Rights Information
                    dataRightsSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .navigationTitle("Data Export")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Export") {
                        requestDataExport()
                    }
                    .disabled(isLoading)
                }
            }
            .sheet(isPresented: $showingDateRangePicker) {
                DateRangePickerView(
                    selectedRange: $selectedDateRange,
                    onConfirm: { range in
                        selectedDateRange = range
                        exportRequest.dateRange = range
                    }
                )
            }
            .alert("Success", isPresented: $showingSuccessAlert) {
                Button("OK") { }
            } message: {
                Text("Data export request submitted successfully. You'll receive an email when it's ready for download.")
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") {
                    errorMessage = nil
                }
            } message: {
                Text(errorMessage ?? "")
            }
            .task {
                await loadExportHistory()
            }
        }
    }
    
    // MARK: - Export Options Section
    private var exportOptionsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Export Options")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                ExportOptionCard(
                    title: "Complete Data Export",
                    description: "All your data including transactions, profile, and settings",
                    icon: "doc.text.fill",
                    isSelected: exportRequest.exportType == .complete,
                    onTap: {
                        exportRequest.exportType = .complete
                    }
                )
                
                ExportOptionCard(
                    title: "Personal Data Only",
                    description: "Your profile information and account details",
                    icon: "person.fill",
                    isSelected: exportRequest.exportType == .personalData,
                    onTap: {
                        exportRequest.exportType = .personalData
                    }
                )
                
                ExportOptionCard(
                    title: "Transaction Data Only",
                    description: "Your transaction history and financial records",
                    icon: "list.bullet.rectangle.fill",
                    isSelected: exportRequest.exportType == .transactionData,
                    onTap: {
                        exportRequest.exportType = .transactionData
                    }
                )
                
                ExportOptionCard(
                    title: "Analytics Data Only",
                    description: "Usage analytics and app interaction data",
                    icon: "chart.bar.fill",
                    isSelected: exportRequest.exportType == .analyticsData,
                    onTap: {
                        exportRequest.exportType = .analyticsData
                    }
                )
            }
        }
    }
    
    // MARK: - Custom Export Section
    private var customExportSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Custom Export")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                // Date Range Selection
                HStack {
                    Text("Date Range")
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                    
                    Spacer()
                    
                    Button(selectedDateRange != nil ? 
                           "\(selectedDateRange!.startDate.formatted(date: .abbreviated, time: .omitted)) - \(selectedDateRange!.endDate.formatted(date: .abbreviated, time: .omitted))" :
                           "Select Date Range") {
                        showingDateRangePicker = true
                    }
                    .font(.buffrCaption)
                    .foregroundColor(.buffrPrimary)
                }
                .padding(.vertical, 8)
                
                Divider()
                
                // Data Type Selection
                VStack(alignment: .leading, spacing: 8) {
                    Text("Include Data Types")
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                    
                    VStack(spacing: 8) {
                        DataTypeToggle(
                            title: "Personal Data",
                            isOn: $exportRequest.includePersonalData
                        )
                        
                        DataTypeToggle(
                            title: "Transaction Data",
                            isOn: $exportRequest.includeTransactionData
                        )
                        
                        DataTypeToggle(
                            title: "Analytics Data",
                            isOn: $exportRequest.includeAnalyticsData
                        )
                    }
                }
                .padding(.vertical, 8)
                
                Divider()
                
                // Export Format Selection
                VStack(alignment: .leading, spacing: 8) {
                    Text("Export Format")
                        .font(.buffrBody)
                        .foregroundColor(.buffrText)
                    
                    HStack(spacing: 12) {
                        ForEach(DataExportFormat.allCases, id: \.self) { format in
                            FormatButton(
                                format: format,
                                isSelected: exportRequest.format == format,
                                onTap: {
                                    exportRequest.format = format
                                }
                            )
                        }
                    }
                }
                .padding(.vertical, 8)
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Export History Section
    private var exportHistorySection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Export History")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 8) {
                ForEach(exportHistory, id: \.exportId) { export in
                    ExportHistoryRow(export: export)
                }
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Data Rights Section
    private var dataRightsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Your Data Rights")
                    .font(.buffrHeadline)
                    .foregroundColor(.buffrText)
                Spacer()
            }
            
            VStack(spacing: 12) {
                DataRightCard(
                    title: "Right to Access",
                    description: "You have the right to access all personal data we hold about you",
                    icon: "eye.fill"
                )
                
                DataRightCard(
                    title: "Right to Portability",
                    description: "You can request your data in a machine-readable format",
                    icon: "arrow.up.doc.fill"
                )
                
                DataRightCard(
                    title: "Right to Deletion",
                    description: "You can request deletion of your personal data",
                    icon: "trash.fill"
                )
                
                DataRightCard(
                    title: "Right to Rectification",
                    description: "You can request correction of inaccurate personal data",
                    icon: "pencil.circle.fill"
                )
            }
            .padding(16)
            .background(Color.buffrSurface)
            .cornerRadius(12)
        }
    }
    
    // MARK: - Helper Methods
    private func requestDataExport() {
        isLoading = true
        
        Task {
            do {
                let response = try await dataPrivacyService.requestDataExport(exportRequest)
                await MainActor.run {
                    self.exportHistory.insert(response, at: 0)
                    self.isLoading = false
                    self.showingSuccessAlert = true
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "Failed to request data export: \(error.localizedDescription)"
                    self.isLoading = false
                }
            }
        }
    }
    
    private func loadExportHistory() async {
        // TODO: Implement loading export history from server
        // For now, using mock data
        exportHistory = []
    }
}

// MARK: - Export Option Card
struct ExportOptionCard: View {
    let title: String
    let description: String
    let icon: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? .buffrPrimary : .buffrTextSecondary)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.buffrBody)
                        .fontWeight(.medium)
                        .foregroundColor(.buffrText)
                    
                    Text(description)
                        .font(.buffrCaption)
                        .foregroundColor(.buffrTextSecondary)
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? .buffrPrimary : .buffrTextSecondary)
            }
            .padding(16)
            .background(isSelected ? Color.buffrPrimary.opacity(0.1) : Color.buffrSurface)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.buffrPrimary : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Data Type Toggle
struct DataTypeToggle: View {
    let title: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack {
            Text(title)
                .font(.buffrBody)
                .foregroundColor(.buffrText)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: .buffrPrimary))
        }
    }
}

// MARK: - Format Button
struct FormatButton: View {
    let format: DataExportFormat
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(format.displayName)
                .font(.buffrCaption)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : .buffrPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.buffrPrimary : Color.buffrPrimary.opacity(0.1))
                .cornerRadius(6)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Export History Row
struct ExportHistoryRow: View {
    let export: DataExportResponse
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: statusIcon(export.status))
                .font(.system(size: 16))
                .foregroundColor(statusColor(export.status))
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Export #\(export.exportId.uuidString.prefix(8))")
                    .font(.buffrBody)
                    .fontWeight(.medium)
                    .foregroundColor(.buffrText)
                
                Text(export.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.buffrCaption)
                    .foregroundColor(.buffrTextSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(export.status.displayName)
                    .font(.buffrCaption)
                    .fontWeight(.medium)
                    .foregroundColor(statusColor(export.status))
                
                if let fileSize = export.fileSize {
                    Text(formatFileSize(fileSize))
                        .font(.buffrCaption)
                        .foregroundColor(.buffrTextSecondary)
                }
            }
            
            if export.status == .completed {
                Button("Download") {
                    // TODO: Implement download
                }
                .font(.buffrCaption)
                .foregroundColor(.buffrPrimary)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func statusIcon(_ status: DataExportStatus) -> String {
        switch status {
        case .pending:
            return "clock"
        case .processing:
            return "gear"
        case .completed:
            return "checkmark.circle"
        case .failed:
            return "xmark.circle"
        case .expired:
            return "clock.badge.exclamationmark"
        }
    }
    
    private func statusColor(_ status: DataExportStatus) -> Color {
        switch status {
        case .pending:
            return .buffrWarning
        case .processing:
            return .buffrPrimary
        case .completed:
            return .buffrSuccess
        case .failed:
            return .buffrError
        case .expired:
            return .buffrTextSecondary
        }
    }
    
    private func formatFileSize(_ bytes: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }
}

// MARK: - Data Right Card
struct DataRightCard: View {
    let title: String
    let description: String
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
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Date Range Picker View
struct DateRangePickerView: View {
    @Binding var selectedRange: DateRange?
    @Environment(\.dismiss) private var dismiss
    @State private var startDate = Date()
    @State private var endDate = Date()
    
    let onConfirm: (DateRange) -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Select Date Range")
                    .font(.buffrTitle)
                    .foregroundColor(.buffrText)
                
                VStack(spacing: 16) {
                    DatePicker(
                        "Start Date",
                        selection: $startDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(CompactDatePickerStyle())
                    
                    DatePicker(
                        "End Date",
                        selection: $endDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(CompactDatePickerStyle())
                }
                .padding()
                .background(Color.buffrSurface)
                .cornerRadius(12)
                
                Spacer()
            }
            .padding(20)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Confirm") {
                        let range = DateRange(startDate: startDate, endDate: endDate)
                        onConfirm(range)
                        dismiss()
                    }
                    .disabled(startDate > endDate)
                }
            }
        }
    }
}

#Preview {
    DataExportView()
}
