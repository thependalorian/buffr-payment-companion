//
//  AddExpenseView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  View for adding expenses to group wallets
//

import SwiftUI

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var groupWalletService = GroupWalletService.shared
    @StateObject private var biometricService = BiometricPaymentService.shared
    
    let group: GroupWallet
    
    @State private var title = ""
    @State private var description = ""
    @State private var amount = ""
    @State private var selectedCategory = ExpenseCategory.other
    @State private var selectedDate = Date()
    @State private var selectedPayer = ""
    @State private var splitType = ExpenseSplitType.equally
    @State private var selectedMembers: Set<String> = []
    @State private var customSplitAmounts: [String: String] = [:]
    @State private var customSplitPercentages: [String: String] = [:]
    @State private var customSplitShares: [String: String] = [:]
    @State private var tags: [String] = []
    @State private var newTag = ""
    
    @State private var showingCategoryPicker = false
    @State private var showingDatePicker = false
    @State private var showingMemberPicker = false
    @State private var showingSplitTypePicker = false
    @State private var showingBiometricConfirmation = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerView
                    
                    // Basic Information
                    basicInformationSection
                    
                    // Amount and Payer
                    amountAndPayerSection
                    
                    // Split Configuration
                    splitConfigurationSection
                    
                    // Category and Date
                    categoryAndDateSection
                    
                    // Tags
                    tagsSection
                    
                    // Add Button
                    addButton
                }
                .padding()
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingCategoryPicker) {
            CategoryPickerView(selectedCategory: $selectedCategory)
        }
        .sheet(isPresented: $showingDatePicker) {
            DatePickerView(selectedDate: $selectedDate)
        }
        .sheet(isPresented: $showingMemberPicker) {
            MemberPickerView(
                group: group,
                selectedMembers: $selectedMembers,
                selectedPayer: $selectedPayer
            )
        }
        .sheet(isPresented: $showingSplitTypePicker) {
            SplitTypePickerView(selectedSplitType: $splitType)
        }
        .fullScreenCover(isPresented: $showingBiometricConfirmation) {
            GroupPaymentConfirmationView(
                groupId: group.id,
                amount: Double(amount) ?? 0.0,
                recipient: getMemberName(userId: selectedPayer),
                onSuccess: {
                    addExpense()
                },
                onFailure: { error in
                    // Handle biometric failure
                    print("Biometric authentication failed: \(error.localizedDescription)")
                }
            )
        }
        .onAppear {
            setupInitialValues()
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: 16) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Add New Expense")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Split the cost with group members")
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
                // Title
                VStack(alignment: .leading, spacing: 8) {
                    Text("Expense Title")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    TextField("Enter expense title", text: $title)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.words)
                }
                
                // Description
                VStack(alignment: .leading, spacing: 8) {
                    Text("Description (Optional)")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    TextField("Enter description", text: $description, axis: .vertical)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .lineLimit(3...6)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Amount and Payer Section
    
    private var amountAndPayerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Amount & Payer", icon: "dollarsign.circle.fill")
            
            VStack(spacing: 16) {
                // Amount
                VStack(alignment: .leading, spacing: 8) {
                    Text("Amount")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    HStack {
                        Text("N$")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        TextField("0.00", text: $amount)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.decimalPad)
                    }
                }
                
                // Payer
                VStack(alignment: .leading, spacing: 8) {
                    Text("Paid By")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Button(action: { showingMemberPicker = true }) {
                        HStack {
                            Text(selectedPayer.isEmpty ? "Select payer" : getMemberName(userId: selectedPayer))
                                .foregroundColor(selectedPayer.isEmpty ? .secondary : .primary)
                            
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
    
    // MARK: - Split Configuration Section
    
    private var splitConfigurationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Split Configuration", icon: "person.3.fill")
            
            VStack(spacing: 16) {
                // Split Type
                VStack(alignment: .leading, spacing: 8) {
                    Text("Split Type")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Button(action: { showingSplitTypePicker = true }) {
                        HStack {
                            Text(splitType.displayName)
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
                
                // Selected Members
                VStack(alignment: .leading, spacing: 8) {
                    Text("Split Among")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Button(action: { showingMemberPicker = true }) {
                        HStack {
                            Text("\(selectedMembers.count) members selected")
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
                
                // Split Details
                if !selectedMembers.isEmpty && !amount.isEmpty {
                    splitDetailsView
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Split Details View
    
    private var splitDetailsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Split Details")
                .font(.headline)
                .fontWeight(.semibold)
            
            let totalAmount = Double(amount) ?? 0.0
            let memberCount = selectedMembers.count
            
            ForEach(Array(selectedMembers), id: \.self) { memberId in
                let memberName = getMemberName(userId: memberId)
                
                HStack {
                    Text(memberName)
                        .font(.body)
                        .fontWeight(.medium)
                    
                    Spacer()
                    
                    switch splitType {
                    case .equally:
                        Text("N$\(totalAmount / Double(memberCount), specifier: "%.2f")")
                            .font(.body)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                        
                    case .byAmount:
                        TextField("0.00", text: Binding(
                            get: { customSplitAmounts[memberId] ?? "" },
                            set: { customSplitAmounts[memberId] = $0 }
                        ))
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.decimalPad)
                        .frame(width: 80)
                        
                    case .byPercentage:
                        HStack {
                            TextField("0", text: Binding(
                                get: { customSplitPercentages[memberId] ?? "" },
                                set: { customSplitPercentages[memberId] = $0 }
                            ))
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.numberPad)
                            .frame(width: 50)
                            
                            Text("%")
                                .foregroundColor(.secondary)
                        }
                        
                    case .byShares:
                        TextField("1", text: Binding(
                            get: { customSplitShares[memberId] ?? "1" },
                            set: { customSplitShares[memberId] = $0 }
                        ))
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.numberPad)
                        .frame(width: 50)
                    }
                }
                .padding(.vertical, 4)
            }
            
            // Total validation
            if splitType != .equally {
                let totalSplit = calculateTotalSplit()
                let isValid = abs(totalSplit - totalAmount) < 0.01
                
                HStack {
                    Text("Total:")
                        .font(.body)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Text("N$\(totalSplit, specifier: "%.2f")")
                        .font(.body)
                        .fontWeight(.semibold)
                        .foregroundColor(isValid ? .green : .red)
                }
                .padding(.top, 8)
                
                if !isValid {
                    Text("Total split amount must equal expense amount")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    // MARK: - Category and Date Section
    
    private var categoryAndDateSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Category & Date", icon: "tag.fill")
            
            VStack(spacing: 16) {
                // Category
                VStack(alignment: .leading, spacing: 8) {
                    Text("Category")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Button(action: { showingCategoryPicker = true }) {
                        HStack {
                            Image(systemName: selectedCategory.icon)
                                .foregroundColor(.blue)
                            
                            Text(selectedCategory.displayName)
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
                
                // Date
                VStack(alignment: .leading, spacing: 8) {
                    Text("Date")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Button(action: { showingDatePicker = true }) {
                        HStack {
                            Text(selectedDate, style: .date)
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
    
    // MARK: - Tags Section
    
    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Tags", icon: "tag.fill")
            
            VStack(spacing: 12) {
                // Add Tag
                HStack {
                    TextField("Add tag", text: $newTag)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .onSubmit {
                            addTag()
                        }
                    
                    Button("Add") {
                        addTag()
                    }
                    .disabled(newTag.isEmpty)
                }
                
                // Tags List
                if !tags.isEmpty {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                        ForEach(tags, id: \.self) { tag in
                            HStack {
                                Text(tag)
                                    .font(.caption)
                                    .fontWeight(.medium)
                                
                                Button(action: { removeTag(tag) }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(8)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Add Button
    
    private var addButton: some View {
        Button(action: addExpense) {
            HStack {
                if groupWalletService.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: "plus.circle.fill")
                }
                
                Text("Add Expense")
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(canAddExpense ? Color.blue : Color.gray)
            )
        }
        .disabled(!canAddExpense || groupWalletService.isLoading)
        .padding(.top)
    }
    
    // MARK: - Computed Properties
    
    private var canAddExpense: Bool {
        !title.isEmpty &&
        !amount.isEmpty &&
        !selectedPayer.isEmpty &&
        !selectedMembers.isEmpty &&
        Double(amount) != nil &&
        (splitType == .equally || isSplitValid)
    }
    
    private var isSplitValid: Bool {
        let totalAmount = Double(amount) ?? 0.0
        let totalSplit = calculateTotalSplit()
        return abs(totalSplit - totalAmount) < 0.01
    }
    
    // MARK: - Helper Methods
    
    private func setupInitialValues() {
        selectedPayer = group.members.first?.userId ?? ""
        selectedMembers = Set(group.members.map { $0.userId })
    }
    
    private func getMemberName(userId: String) -> String {
        group.members.first { $0.userId == userId }?.displayName ?? "Unknown"
    }
    
    private func calculateTotalSplit() -> Double {
        let totalAmount = Double(amount) ?? 0.0
        
        switch splitType {
        case .equally:
            return totalAmount
            
        case .byAmount:
            return customSplitAmounts.values.compactMap { Double($0) }.reduce(0, +)
            
        case .byPercentage:
            let totalPercentage = customSplitPercentages.values.compactMap { Double($0) }.reduce(0, +)
            return totalAmount * (totalPercentage / 100.0)
            
        case .byShares:
            let totalShares = customSplitShares.values.compactMap { Double($0) }.reduce(0, +)
            return totalShares > 0 ? totalAmount : 0.0
        }
    }
    
    private func addTag() {
        let trimmedTag = newTag.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTag.isEmpty && !tags.contains(trimmedTag) {
            tags.append(trimmedTag)
            newTag = ""
        }
    }
    
    private func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
    }
    
    private func addExpense() {
        guard let expenseAmount = Double(amount) else { return }
        
        // Check if biometric authentication is required
        if biometricService.canUseBiometric {
            showingBiometricConfirmation = true
            return
        }
        
        // Proceed with expense creation
        createExpense(amount: expenseAmount)
    }
    
    private func createExpense(amount: Double) {
        let splitDetails = calculateSplitDetails()
        
        let expense = GroupExpense(
            title: title,
            description: description.isEmpty ? nil : description,
            amount: amount,
            currency: group.settings.defaultCurrency,
            paidBy: selectedPayer,
            splitType: splitType,
            splitDetails: splitDetails,
            category: selectedCategory,
            date: selectedDate,
            tags: tags
        )
        
        Task {
            let result = await groupWalletService.addExpense(groupId: group.id, expense: expense)
            
            await MainActor.run {
                switch result {
                case .success:
                    dismiss()
                case .failure(let error):
                    // Handle error - you might want to show an alert
                    print("Error adding expense: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func calculateSplitDetails() -> [String: Double] {
        let totalAmount = Double(amount) ?? 0.0
        var splitDetails: [String: Double] = [:]
        
        switch splitType {
        case .equally:
            let amountPerPerson = totalAmount / Double(selectedMembers.count)
            for memberId in selectedMembers {
                splitDetails[memberId] = amountPerPerson
            }
            
        case .byAmount:
            for memberId in selectedMembers {
                if let amountString = customSplitAmounts[memberId],
                   let amount = Double(amountString) {
                    splitDetails[memberId] = amount
                }
            }
            
        case .byPercentage:
            for memberId in selectedMembers {
                if let percentageString = customSplitPercentages[memberId],
                   let percentage = Double(percentageString) {
                    splitDetails[memberId] = totalAmount * (percentage / 100.0)
                }
            }
            
        case .byShares:
            let totalShares = customSplitShares.values.compactMap { Double($0) }.reduce(0, +)
            if totalShares > 0 {
                for memberId in selectedMembers {
                    if let sharesString = customSplitShares[memberId],
                       let shares = Double(sharesString) {
                        splitDetails[memberId] = totalAmount * (shares / totalShares)
                    }
                }
            }
        }
        
        return splitDetails
    }
}

// MARK: - Supporting Views

struct CategoryPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCategory: ExpenseCategory
    
    var body: some View {
        NavigationView {
            List(ExpenseCategory.allCases, id: \.self) { category in
                HStack {
                    Image(systemName: category.icon)
                        .foregroundColor(.blue)
                        .frame(width: 24, height: 24)
                    
                    Text(category.displayName)
                        .font(.body)
                    
                    Spacer()
                    
                    if category == selectedCategory {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedCategory = category
                    dismiss()
                }
            }
            .navigationTitle("Select Category")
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

struct DatePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedDate: Date
    
    var body: some View {
        NavigationView {
            VStack {
                DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(GraphicalDatePickerStyle())
                    .padding()
                
                Spacer()
            }
            .navigationTitle("Select Date")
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

struct MemberPickerView: View {
    @Environment(\.dismiss) private var dismiss
    let group: GroupWallet
    @Binding var selectedMembers: Set<String>
    @Binding var selectedPayer: String
    
    var body: some View {
        NavigationView {
            List {
                Section("Payer") {
                    ForEach(group.members) { member in
                        HStack {
                            Circle()
                                .fill(Color.blue.opacity(0.7))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Text(String(member.displayName.prefix(1)).uppercased())
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                )
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(member.displayName)
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Text("@\(member.username)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if member.userId == selectedPayer {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            selectedPayer = member.userId
                        }
                    }
                }
                
                Section("Split Among") {
                    ForEach(group.members) { member in
                        HStack {
                            Circle()
                                .fill(Color.blue.opacity(0.7))
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Text(String(member.displayName.prefix(1)).uppercased())
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                )
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(member.displayName)
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Text("@\(member.username)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if selectedMembers.contains(member.userId) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedMembers.contains(member.userId) {
                                selectedMembers.remove(member.userId)
                            } else {
                                selectedMembers.insert(member.userId)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Members")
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

struct SplitTypePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedSplitType: ExpenseSplitType
    
    var body: some View {
        NavigationView {
            List(ExpenseSplitType.allCases, id: \.self) { splitType in
                HStack {
                    Text(splitType.displayName)
                        .font(.body)
                    
                    Spacer()
                    
                    if splitType == selectedSplitType {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedSplitType = splitType
                    dismiss()
                }
            }
            .navigationTitle("Split Type")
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
    AddExpenseView(group: GroupWallet(
        name: "Trip to Cape Town",
        description: "Weekend getaway with friends",
        creatorId: "user1"
    ))
}
