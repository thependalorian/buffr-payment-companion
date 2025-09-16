//
//  AddSavingsGoalView.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import SwiftUI

struct AddSavingsGoalView: View {
    @ObservedObject var viewModel: SavingsViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var goalName = ""
    @State private var targetAmount = ""
    @State private var targetDate = Date().addingTimeInterval(30 * 24 * 60 * 60) // 30 days from now
    @State private var selectedCategory = "General"
    @State private var selectedPriority = Priority.medium
    @State private var description = ""
    @State private var isCreating = false
    
    private let categories = ["General", "Emergency Fund", "Vacation", "Education", "Home", "Car", "Wedding", "Retirement", "Business", "Other"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Goal Details")) {
                    TextField("Goal Name", text: $goalName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    TextField("Target Amount (N$)", text: $targetAmount)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.decimalPad)
                    
                    DatePicker("Target Date", selection: $targetDate, in: Date()..., displayedComponents: .date)
                }
                
                Section(header: Text("Category")) {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section(header: Text("Priority")) {
                    Picker("Priority", selection: $selectedPriority) {
                        ForEach(Priority.allCases, id: \.self) { priority in
                            Text(priority.displayName).tag(priority)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Section(header: Text("Description (Optional)")) {
                    TextField("Add a description...", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section {
                    Button(action: createGoal) {
                        HStack {
                            if isCreating {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isCreating ? "Creating..." : "Create Goal")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(!isFormValid || isCreating)
                    .buttonStyle(.borderedProminent)
                }
            }
            .navigationTitle("New Savings Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !goalName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !targetAmount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        Double(targetAmount) != nil &&
        Double(targetAmount)! > 0
    }
    
    private func createGoal() {
        guard let amount = Double(targetAmount) else { return }
        
        isCreating = true
        
        let request = SavingsGoalRequest(
            name: goalName.trimmingCharacters(in: .whitespacesAndNewlines),
            targetAmount: amount,
            targetDate: targetDate,
            category: selectedCategory,
            priority: selectedPriority,
            description: description.isEmpty ? nil : description.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        viewModel.createSavingsGoal(request)
        
        // Dismiss after a short delay to show the creating state
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            dismiss()
        }
    }
}

struct SavingsGoalDetailView: View {
    let goal: SavingsGoal
    @ObservedObject var viewModel: SavingsViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var showingEditGoal = false
    @State private var showingAddMoney = false
    @State private var amountToAdd = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Goal Header
                    goalHeaderSection
                    
                    // Progress Section
                    progressSection
                    
                    // Quick Actions
                    quickActionsSection
                    
                    // Recent Transactions for this goal
                    transactionsSection
                    
                    // AI Recommendations
                    aiRecommendationsSection
                }
                .padding()
            }
            .navigationTitle(goal.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Edit") {
                        showingEditGoal = true
                    }
                }
            }
            .sheet(isPresented: $showingEditGoal) {
                EditSavingsGoalView(goal: goal, viewModel: viewModel)
            }
            .sheet(isPresented: $showingAddMoney) {
                AddMoneyToGoalView(goal: goal, viewModel: viewModel)
            }
        }
    }
    
    private var goalHeaderSection: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(goal.name)
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text(goal.category)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color(.systemGray5))
                        .cornerRadius(8)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("N$\(goal.currentAmount, specifier: "%.2f")")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("of N$\(goal.targetAmount, specifier: "%.2f")")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            if let description = goal.description, !description.isEmpty {
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var progressSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Progress")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(Int(goal.progress * 100))%")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }
            
            ProgressView(value: goal.progress, total: 1.0)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                .scaleEffect(x: 1, y: 3, anchor: .center)
            
            HStack {
                Text("Remaining: N$\(goal.targetAmount - goal.currentAmount, specifier: "%.2f")")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("Due: \(goal.targetDate, formatter: dateFormatter)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack(spacing: 16) {
                Button(action: { showingAddMoney = true }) {
                    VStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.green)
                        
                        Text("Add Money")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                
                Button(action: { /* Share goal */ }) {
                    VStack(spacing: 8) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.title2)
                            .foregroundColor(.blue)
                        
                        Text("Share")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
                
                Button(action: { /* Set reminder */ }) {
                    VStack(spacing: 8) {
                        Image(systemName: "bell")
                            .font(.title2)
                            .foregroundColor(.orange)
                        
                        Text("Reminder")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
        }
    }
    
    private var transactionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Transactions")
                .font(.headline)
                .fontWeight(.semibold)
            
            // This would show transactions specific to this goal
            // For now, showing a placeholder
            VStack(spacing: 8) {
                ForEach(0..<3) { _ in
                    HStack {
                        Image(systemName: "arrow.down.circle.fill")
                            .foregroundColor(.green)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Deposit")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            
                            Text("2 days ago")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Text("+N$100.00")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
    
    private var aiRecommendationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("AI Recommendations")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "brain.head.profile")
                        .foregroundColor(.blue)
                    
                    Text("Smart Tip")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                Text("Based on your goal timeline, consider setting up automatic weekly deposits of N$\(calculateWeeklyAmount(), specifier: "%.2f") to reach your target on time.")
                    .font(.subheadline)
                    .foregroundColor(.primary)
                
                Button("Set Up Auto-Save") {
                    // Handle auto-save setup
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
    
    private func calculateWeeklyAmount() -> Double {
        let daysRemaining = Calendar.current.dateComponents([.day], from: Date(), to: goal.targetDate).day ?? 1
        let weeksRemaining = max(1, daysRemaining / 7)
        let remainingAmount = goal.targetAmount - goal.currentAmount
        return remainingAmount / Double(weeksRemaining)
    }
}

struct EditSavingsGoalView: View {
    let goal: SavingsGoal
    @ObservedObject var viewModel: SavingsViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var goalName: String
    @State private var targetAmount: String
    @State private var targetDate: Date
    @State private var selectedCategory: String
    @State private var selectedPriority: Priority
    @State private var description: String
    @State private var isUpdating = false
    
    private let categories = ["General", "Emergency Fund", "Vacation", "Education", "Home", "Car", "Wedding", "Retirement", "Business", "Other"]
    
    init(goal: SavingsGoal, viewModel: SavingsViewModel) {
        self.goal = goal
        self.viewModel = viewModel
        self._goalName = State(initialValue: goal.name)
        self._targetAmount = State(initialValue: String(goal.targetAmount))
        self._targetDate = State(initialValue: goal.targetDate)
        self._selectedCategory = State(initialValue: goal.category)
        self._selectedPriority = State(initialValue: goal.priority)
        self._description = State(initialValue: goal.description ?? "")
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Goal Details")) {
                    TextField("Goal Name", text: $goalName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    TextField("Target Amount (N$)", text: $targetAmount)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.decimalPad)
                    
                    DatePicker("Target Date", selection: $targetDate, in: Date()..., displayedComponents: .date)
                }
                
                Section(header: Text("Category")) {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(categories, id: \.self) { category in
                            Text(category).tag(category)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section(header: Text("Priority")) {
                    Picker("Priority", selection: $selectedPriority) {
                        ForEach(Priority.allCases, id: \.self) { priority in
                            Text(priority.displayName).tag(priority)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Section(header: Text("Description (Optional)")) {
                    TextField("Add a description...", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section {
                    Button(action: updateGoal) {
                        HStack {
                            if isUpdating {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isUpdating ? "Updating..." : "Update Goal")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(!isFormValid || isUpdating)
                    .buttonStyle(.borderedProminent)
                }
            }
            .navigationTitle("Edit Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !goalName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !targetAmount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        Double(targetAmount) != nil &&
        Double(targetAmount)! > 0
    }
    
    private func updateGoal() {
        guard let amount = Double(targetAmount) else { return }
        
        isUpdating = true
        
        let updatedGoal = SavingsGoal(
            id: goal.id,
            name: goalName.trimmingCharacters(in: .whitespacesAndNewlines),
            targetAmount: amount,
            currentAmount: goal.currentAmount,
            targetDate: targetDate,
            category: selectedCategory,
            priority: selectedPriority,
            status: goal.status,
            description: description.isEmpty ? nil : description.trimmingCharacters(in: .whitespacesAndNewlines),
            createdAt: goal.createdAt,
            updatedAt: Date()
        )
        
        viewModel.updateSavingsGoal(updatedGoal)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            dismiss()
        }
    }
}

struct AddMoneyToGoalView: View {
    let goal: SavingsGoal
    @ObservedObject var viewModel: SavingsViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var amount = ""
    @State private var description = ""
    @State private var isAdding = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Add Money to \(goal.name)")) {
                    TextField("Amount (N$)", text: $amount)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.decimalPad)
                    
                    TextField("Description (Optional)", text: $description)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                Section {
                    Button(action: addMoney) {
                        HStack {
                            if isAdding {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isAdding ? "Adding..." : "Add Money")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(!isAmountValid || isAdding)
                    .buttonStyle(.borderedProminent)
                }
            }
            .navigationTitle("Add Money")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var isAmountValid: Bool {
        guard let amountValue = Double(amount) else { return false }
        return amountValue > 0
    }
    
    private func addMoney() {
        guard let amountValue = Double(amount) else { return }
        
        isAdding = true
        
        let request = SavingsTransactionRequest(
            amount: amountValue,
            type: .deposit,
            description: description.isEmpty ? "Deposit to \(goal.name)" : description,
            goalId: goal.id
        )
        
        viewModel.addTransaction(request)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            dismiss()
        }
    }
}

// MARK: - Date Formatter

private let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .medium
    return formatter
}()

// MARK: - Preview

struct AddSavingsGoalView_Previews: PreviewProvider {
    static var previews: some View {
        AddSavingsGoalView(viewModel: SavingsViewModel())
    }
}
