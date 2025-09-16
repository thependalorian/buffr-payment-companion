//
//  TransactionHistoryView.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Purpose: Detailed transaction history with filtering and search
//  Location: Features/Transactions/TransactionHistoryView.swift
//

import SwiftUI

struct TransactionHistoryView: View {
    @State private var searchText = ""
    @State private var selectedFilter = "All"
    @State private var selectedTransaction: Transaction?
    @State private var showFilterSheet = false
    @State private var showTransactionDetail = false
    
    let filters = ["All", "Sent", "Received", "Bills", "Loans", "Refunds"]
    
    // Sample transaction data
    @State private var transactions: [Transaction] = [
        Transaction(
            id: "1",
            recipient: "Johannes lipinge",
            amount: 75,
            date: "28 Aug 2023",
            time: "2:30 PM",
            type: .sent,
            status: .completed,
            category: "Transfer",
            description: "Payment for lunch"
        ),
        Transaction(
            id: "2",
            recipient: "Olivia Cakeshop",
            amount: 300,
            date: "27 Aug 2023",
            time: "10:15 AM",
            type: .sent,
            status: .completed,
            category: "Food",
            description: "Birthday cake order"
        ),
        Transaction(
            id: "3",
            recipient: "Kandjimi Shapwa",
            amount: 9,
            date: "24 Aug 2023",
            time: "5:45 PM",
            type: .sent,
            status: .completed,
            category: "Transfer",
            description: "Shared taxi fare"
        ),
        Transaction(
            id: "4",
            recipient: "NAMPOWER",
            amount: 450,
            date: "22 Aug 2023",
            time: "9:00 AM",
            type: .sent,
            status: .completed,
            category: "Bills",
            description: "Electricity bill payment"
        ),
        Transaction(
            id: "5",
            recipient: "Salary Payment",
            amount: 8500,
            date: "20 Aug 2023",
            time: "8:00 AM",
            type: .received,
            status: .completed,
            category: "Salary",
            description: "Monthly salary"
        ),
        Transaction(
            id: "6",
            recipient: "Buffr Loan",
            amount: 2000,
            date: "18 Aug 2023",
            time: "11:30 AM",
            type: .received,
            status: .completed,
            category: "Loan",
            description: "Emergency loan disbursement"
        )
    ]
    
    var filteredTransactions: [Transaction] {
        var filtered = transactions
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { transaction in
                transaction.recipient.localizedCaseInsensitiveContains(searchText) ||
                transaction.description.localizedCaseInsensitiveContains(searchText) ||
                transaction.category.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filter by selected filter
        if selectedFilter != "All" {
            filtered = filtered.filter { transaction in
                switch selectedFilter {
                case "Sent":
                    return transaction.type == .sent
                case "Received":
                    return transaction.type == .received
                case "Bills":
                    return transaction.category == "Bills"
                case "Loans":
                    return transaction.category == "Loan"
                case "Refunds":
                    return transaction.category == "Refund"
                default:
                    return true
                }
            }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: .buffrSpacingM) {
                // Header
                headerSection
                
                // Transaction List
                if filteredTransactions.isEmpty {
                    emptyStateView
                } else {
                    transactionListView
                }
            }
            .background(Color.buffrBackground)
            .navigationTitle("Transaction History")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var headerSection: some View {
        HStack {
            Button("Back") {
                // Dismiss view
            }
            .foregroundColor(.buffrPrimary)
            
            Spacer()
            
            Text("Transaction History")
                .font(.buffrHeadline)
                .foregroundColor(.buffrText)
            
            Spacer()
            
            Button(action: {
                // Filter action
            }) {
                Image(systemName: "line.3.horizontal.decrease.circle")
                    .foregroundColor(.buffrPrimary)
            }
            
            Button(action: {
                // Search action
            }) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.buffrPrimary)
            }
        }
        .padding(.horizontal, .buffrSpacingM)
        .padding(.vertical, .buffrSpacingS)
        .background(Color.buffrSurface)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: .buffrSpacingM) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.largeTitle)
                .foregroundColor(.buffrTextSecondary)
            
            Text("No Transactions Found")
                .font(.buffrHeadline)
                .foregroundColor(.buffrText)
            
            Text("Try adjusting your search or filter criteria")
                .font(.buffrBody)
                .foregroundColor(.buffrTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.buffrBackground)
    }
    
    private var transactionListView: some View {
        ScrollView {
            LazyVStack(spacing: .buffrSpacingS) {
                ForEach(filteredTransactions) { transaction in
                    TransactionRowView(transaction: transaction)
                }
            }
            .padding(.horizontal, .buffrSpacingM)
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : Color(red: 0.0, green: 0.7, blue: 0.85))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    isSelected ? Color(red: 0.0, green: 0.7, blue: 0.85) : Color(.systemGray6)
                )
                .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TransactionCard: View {
    let transaction: Transaction
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Transaction icon
                transactionIcon
                
                // Transaction details
                VStack(alignment: .leading, spacing: 4) {
                    Text(transaction.recipient)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                    
                    Text(transaction.description)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    HStack {
                        Text(transaction.date)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                        
                        Text("•")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                        
                        Text(transaction.time)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Amount and status
                VStack(alignment: .trailing, spacing: 4) {
                    Text("N$\(Int(transaction.amount))")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(transaction.type == .sent ? .red : .green)
                    
                    HStack(spacing: 4) {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 6, height: 6)
                        
                        Text(transaction.status.rawValue.capitalized)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var transactionIcon: some View {
        ZStack {
            Circle()
                .fill(iconBackgroundColor)
                .frame(width: 44, height: 44)
            
            Image(systemName: iconName)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(iconColor)
        }
    }
    
    private var iconName: String {
        switch transaction.category {
        case "Bills":
            return "doc.text.fill"
        case "Food":
            return "fork.knife"
        case "Transfer":
            return "arrow.left.arrow.right"
        case "Salary":
            return "dollarsign.circle.fill"
        case "Loan":
            return "banknote.fill"
        case "Refund":
            return "arrow.uturn.backward.circle.fill"
        default:
            return "creditcard.fill"
        }
    }
    
    private var iconColor: Color {
        switch transaction.type {
        case .sent:
            return .red
        case .received:
            return .green
        }
    }
    
    private var iconBackgroundColor: Color {
        switch transaction.type {
        case .sent:
            return Color.red.opacity(0.1)
        case .received:
            return Color.green.opacity(0.1)
        }
    }
    
    private var statusColor: Color {
        switch transaction.status {
        case .completed:
            return .green
        case .pending:
            return .orange
        case .failed:
            return .red
        }
    }
}

struct FilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedFilter: String
    let filters: [String]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Filter Transactions")
                    .font(.system(size: 20, weight: .bold))
                    .padding(.top, 20)
                
                LazyVStack(spacing: 12) {
                    ForEach(filters, id: \.self) { filter in
                        FilterOptionRow(
                            title: filter,
                            isSelected: selectedFilter == filter
                        ) {
                            selectedFilter = filter
                            dismiss()
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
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

struct FilterOptionRow: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                }
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background(Color(.systemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TransactionDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let transaction: Transaction
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Transaction header
                    VStack(spacing: 16) {
                        // Icon
                        ZStack {
                            Circle()
                                .fill(Color(.systemGray6))
                                .frame(width: 80, height: 80)
                            
                            Image(systemName: "creditcard.fill")
                                .font(.system(size: 32))
                                .foregroundColor(Color(red: 0.0, green: 0.7, blue: 0.85))
                        }
                        
                        VStack(spacing: 8) {
                            Text(transaction.recipient)
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.primary)
                            
                            Text("N$\(Int(transaction.amount))")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(transaction.type == .sent ? .red : .green)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Transaction details
                    VStack(spacing: 16) {
                        DetailRow(title: "Date", value: transaction.date)
                        DetailRow(title: "Time", value: transaction.time)
                        DetailRow(title: "Type", value: transaction.type.rawValue.capitalized)
                        DetailRow(title: "Status", value: transaction.status.rawValue.capitalized)
                        DetailRow(title: "Category", value: transaction.category)
                        DetailRow(title: "Description", value: transaction.description)
                        DetailRow(title: "Transaction ID", value: transaction.id)
                    }
                    .padding(20)
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
            }
            .navigationTitle("Transaction Details")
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

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)
        }
        .padding(.vertical, 8)
    }
}

// Extended Transaction Model
extension Transaction {
    var time: String { "2:30 PM" } // This would come from actual data
    var category: String { "Transfer" } // This would come from actual data
    var description: String { "Payment description" } // This would come from actual data
}

#Preview {
    TransactionHistoryView()
}
