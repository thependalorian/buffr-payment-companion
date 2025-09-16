//
//  BillPaymentView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Purpose: Bill payment interface for utility bills and services
//  Location: Features/Payments/BillPaymentView.swift
//

import SwiftUI

struct BillPaymentView: View {
    @State private var selectedBillType = "Electricity"
    @State private var accountNumber = ""
    @State private var amount = ""
    @State private var reference = ""
    @State private var showPaymentConfirmation = false
    @State private var showBillHistory = false
    @State private var isLoading = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    let billTypes = [
        BillType(id: "electricity", name: "Electricity", icon: "bolt.fill", color: Color.yellow),
        BillType(id: "water", name: "Water", icon: "drop.fill", color: Color.blue),
        BillType(id: "internet", name: "Internet", icon: "wifi", color: Color.green),
        BillType(id: "mobile", name: "Mobile", icon: "phone.fill", color: Color.purple),
        BillType(id: "tv", name: "TV", icon: "tv.fill", color: Color.red),
        BillType(id: "insurance", name: "Insurance", icon: "shield.fill", color: Color.orange)
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Bill Type Selection
                    billTypeSection
                    
                    // Payment Form
                    paymentFormSection
                    
                    // Recent Bills
                    recentBillsSection
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100) // Space for tab bar
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Pay Bills")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("History") {
                        showBillHistory = true
                    }
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                }
            }
        }
        .sheet(isPresented: $showPaymentConfirmation) {
            PaymentConfirmationView(
                billType: selectedBillType,
                accountNumber: accountNumber,
                amount: amount,
                reference: reference
            )
        }
        .sheet(isPresented: $showBillHistory) {
            BillHistoryView()
        }
        .alert("Error", isPresented: $showError) {
            Button("OK") {
                showError = false
            }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var billTypeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Select Bill Type")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 16) {
                ForEach(billTypes, id: \.id) { billType in
                    BillTypeCard(
                        billType: billType,
                        isSelected: selectedBillType == billType.name
                    ) {
                        selectedBillType = billType.name
                    }
                }
            }
        }
    }
    
    private var paymentFormSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Payment Details")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.primary)
            
            VStack(spacing: 16) {
                // Account Number
                VStack(alignment: .leading, spacing: 8) {
                    Text("Account Number")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    TextField("Enter account number", text: $accountNumber)
                        .textFieldStyle(CustomTextFieldStyle())
                        .keyboardType(.numberPad)
                }
                
                // Amount
                VStack(alignment: .leading, spacing: 8) {
                    Text("Amount (N$)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    TextField("0.00", text: $amount)
                        .textFieldStyle(CustomTextFieldStyle())
                        .keyboardType(.decimalPad)
                }
                
                // Reference (Optional)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Reference (Optional)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    TextField("Enter reference", text: $reference)
                        .textFieldStyle(CustomTextFieldStyle())
                }
                
                // Pay Now Button
                Button(action: {
                    validateAndProceed()
                }) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(0.8)
                        } else {
                            Text("Pay Now")
                                .font(.system(size: 18, weight: .semibold))
                        }
                    }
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
                .disabled(isLoading || !isFormValid)
                .opacity(isFormValid ? 1.0 : 0.6)
            }
            .padding(20)
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        }
    }
    
    private var recentBillsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Bills")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button("View All") {
                    showBillHistory = true
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
            }
            
            VStack(spacing: 12) {
                ForEach(recentBills) { bill in
                    RecentBillCard(bill: bill) {
                        // Fill form with bill data
                        selectedBillType = bill.type
                        accountNumber = bill.accountNumber
                        amount = String(bill.amount)
                        reference = bill.reference
                    }
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !accountNumber.isEmpty && !amount.isEmpty && Double(amount) != nil
    }
    
    private func validateAndProceed() {
        guard isFormValid else {
            errorMessage = "Please fill in all required fields"
            showError = true
            return
        }
        
        guard let amountValue = Double(amount), amountValue > 0 else {
            errorMessage = "Please enter a valid amount"
            showError = true
            return
        }
        
        showPaymentConfirmation = true
    }
}

struct BillType: Identifiable {
    let id: String
    let name: String
    let icon: String
    let color: Color
}

struct BillTypeCard: View {
    let billType: BillType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isSelected ? billType.color.opacity(0.2) : Color(.systemGray6))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: billType.icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(isSelected ? billType.color : .secondary)
                }
                
                Text(billType.name)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .background(
                isSelected ? billType.color.opacity(0.1) : Color(.systemBackground)
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? billType.color : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .font(.system(size: 16))
    }
}

struct RecentBillCard: View {
    let bill: RecentBill
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Bill icon
                ZStack {
                    Circle()
                        .fill(bill.color.opacity(0.1))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: bill.icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(bill.color)
                }
                
                // Bill details
                VStack(alignment: .leading, spacing: 4) {
                    Text(bill.type)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text("Account: \(bill.accountNumber)")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    
                    Text(bill.date)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Amount
                VStack(alignment: .trailing, spacing: 4) {
                    Text("N$\(Int(bill.amount))")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text(bill.status)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(bill.status == "Paid" ? .green : .orange)
                }
            }
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// Sample data
let recentBills: [RecentBill] = [
    RecentBill(
        id: "1",
        type: "Electricity",
        accountNumber: "123456789",
        amount: 450,
        date: "22 Aug 2023",
        status: "Paid",
        reference: "ELEC001",
        icon: "bolt.fill",
        color: Color.yellow
    ),
    RecentBill(
        id: "2",
        type: "Water",
        accountNumber: "987654321",
        amount: 180,
        date: "15 Aug 2023",
        status: "Paid",
        reference: "WATER001",
        icon: "drop.fill",
        color: Color.blue
    ),
    RecentBill(
        id: "3",
        type: "Internet",
        accountNumber: "555666777",
        amount: 320,
        date: "10 Aug 2023",
        status: "Pending",
        reference: "NET001",
        icon: "wifi",
        color: Color.green
    )
]

struct RecentBill: Identifiable {
    let id: String
    let type: String
    let accountNumber: String
    let amount: Double
    let date: String
    let status: String
    let reference: String
    let icon: String
    let color: Color
}

struct BillHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(recentBills) { bill in
                    RecentBillCard(bill: bill) {
                        // Handle bill selection
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(PlainListStyle())
            .navigationTitle("Bill History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                }
            }
        }
    }
}

#Preview {
    BillPaymentView()
}
