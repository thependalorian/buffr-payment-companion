//
//  CreateGroupView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  View for creating new group wallets
//

import SwiftUI

struct CreateGroupView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var groupWalletService = GroupWalletService.shared
    
    @State private var groupName = ""
    @State private var groupDescription = ""
    @State private var allowMemberInvites = true
    @State private var requireApprovalForExpenses = false
    @State private var defaultCurrency = "NAD"
    @State private var isPublic = false
    @State private var allowSearch = false
    @State private var showMemberList = true
    
    @State private var showingCurrencyPicker = false
    @State private var showingPrivacySettings = false
    
    private let currencies = ["NAD", "USD", "EUR", "ZAR", "BWP"]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerView
                    
                    // Basic Information
                    basicInformationSection
                    
                    // Group Settings
                    groupSettingsSection
                    
                    // Privacy Settings
                    privacySettingsSection
                    
                    // Create Button
                    createButton
                }
                .padding()
            }
            .navigationTitle("Create Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingCurrencyPicker) {
            CurrencyPickerView(selectedCurrency: $defaultCurrency, currencies: currencies)
        }
        .sheet(isPresented: $showingPrivacySettings) {
            PrivacySettingsView(
                isPublic: $isPublic,
                allowSearch: $allowSearch,
                showMemberList: $showMemberList
            )
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.3.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Create a Group Wallet")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Start splitting bills and sharing expenses with friends, family, or colleagues")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical)
    }
    
    // MARK: - Basic Information Section
    
    private var basicInformationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Basic Information", icon: "info.circle.fill")
            
            VStack(spacing: 16) {
                // Group Name
                VStack(alignment: .leading, spacing: 8) {
                    Text("Group Name")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    TextField("Enter group name", text: $groupName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.words)
                }
                
                // Group Description
                VStack(alignment: .leading, spacing: 8) {
                    Text("Description (Optional)")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    TextField("Enter group description", text: $groupDescription, axis: .vertical)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .lineLimit(3...6)
                }
                
                // Default Currency
                VStack(alignment: .leading, spacing: 8) {
                    Text("Default Currency")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Button(action: { showingCurrencyPicker = true }) {
                        HStack {
                            Text(defaultCurrency)
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Group Settings Section
    
    private var groupSettingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Group Settings", icon: "gearshape.fill")
            
            VStack(spacing: 16) {
                // Allow Member Invites
                ToggleRow(
                    title: "Allow Member Invites",
                    description: "Let members invite others to the group",
                    isOn: $allowMemberInvites,
                    icon: "person.badge.plus"
                )
                
                // Require Approval for Expenses
                ToggleRow(
                    title: "Require Approval for Expenses",
                    description: "All expenses need approval before being added",
                    isOn: $requireApprovalForExpenses,
                    icon: "checkmark.shield"
                )
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Privacy Settings Section
    
    private var privacySettingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Privacy Settings", icon: "lock.fill")
            
            VStack(spacing: 16) {
                // Public Group
                ToggleRow(
                    title: "Public Group",
                    description: "Make this group discoverable by others",
                    isOn: $isPublic,
                    icon: "globe"
                )
                
                if isPublic {
                    // Allow Search
                    ToggleRow(
                        title: "Allow Search",
                        description: "Let others find this group through search",
                        isOn: $allowSearch,
                        icon: "magnifyingglass"
                    )
                }
                
                // Show Member List
                ToggleRow(
                    title: "Show Member List",
                    description: "Display group members to other members",
                    isOn: $showMemberList,
                    icon: "person.2"
                )
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Create Button
    
    private var createButton: some View {
        Button(action: createGroup) {
            HStack {
                if groupWalletService.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: "plus.circle.fill")
                }
                
                Text("Create Group")
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(groupName.isEmpty ? Color.gray : Color.blue)
            )
        }
        .disabled(groupName.isEmpty || groupWalletService.isLoading)
        .padding(.top)
    }
    
    // MARK: - Actions
    
    private func createGroup() {
        let settings = GroupSettings(
            allowMemberInvites: allowMemberInvites,
            requireApprovalForExpenses: requireApprovalForExpenses,
            defaultCurrency: defaultCurrency,
            notificationSettings: GroupNotificationSettings(),
            privacySettings: GroupPrivacySettings(
                isPublic: isPublic,
                allowSearch: allowSearch,
                showMemberList: showMemberList
            )
        )
        
        Task {
            let result = await groupWalletService.createGroup(
                name: groupName,
                description: groupDescription.isEmpty ? nil : groupDescription,
                settings: settings
            )
            
            await MainActor.run {
                switch result {
                case .success:
                    dismiss()
                case .failure(let error):
                    // Handle error - you might want to show an alert
                    print("Error creating group: \(error.localizedDescription)")
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct SectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.blue)
            
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
        }
    }
}

struct ToggleRow: View {
    let title: String
    let description: String
    @Binding var isOn: Bool
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
    }
}

struct CurrencyPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCurrency: String
    let currencies: [String]
    
    var body: some View {
        NavigationView {
            List(currencies, id: \.self) { currency in
                HStack {
                    Text(currency)
                        .font(.headline)
                    
                    Spacer()
                    
                    if currency == selectedCurrency {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedCurrency = currency
                    dismiss()
                }
            }
            .navigationTitle("Select Currency")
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

struct PrivacySettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var isPublic: Bool
    @Binding var allowSearch: Bool
    @Binding var showMemberList: Bool
    
    var body: some View {
        NavigationView {
            List {
                Section {
                    Toggle("Public Group", isOn: $isPublic)
                    
                    if isPublic {
                        Toggle("Allow Search", isOn: $allowSearch)
                    }
                    
                    Toggle("Show Member List", isOn: $showMemberList)
                } header: {
                    Text("Privacy Options")
                } footer: {
                    Text("Public groups can be discovered by other users. Private groups are only accessible by invitation.")
                }
            }
            .navigationTitle("Privacy Settings")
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

#Preview {
    CreateGroupView()
}
