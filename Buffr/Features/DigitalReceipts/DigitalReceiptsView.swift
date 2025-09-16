/**
 * Digital Receipts View
 * Main view for displaying and managing digital receipts
 */

import SwiftUI
import CoreData

struct DigitalReceiptsView: View {
    @StateObject private var receiptService = DigitalReceiptService(persistenceController: PersistenceController.shared)
    @State private var searchText = ""
    @State private var selectedFilter: ReceiptFilter = .all
    @State private var showingReceiptDetail = false
    @State private var selectedReceipt: DigitalReceipt?
    @State private var showingScanner = false
    @State private var showingFilterSheet = false
    @State private var showingSortSheet = false
    @State private var sortOption: ReceiptSortOption = .dateDescending
    
    // Filter states
    @State private var selectedDateRange: DateRange = .all
    @State private var selectedAmountRange: AmountRange = .all
    @State private var selectedMerchants: Set<String> = []
    @State private var selectedTypes: Set<ReceiptType> = []
    
    var filteredReceipts: [DigitalReceipt] {
        var receipts = receiptService.receipts
        
        // Apply search filter
        if !searchText.isEmpty {
            receipts = receipts.filter { receipt in
                receipt.merchantName.localizedCaseInsensitiveContains(searchText) ||
                receipt.receiptNumber.localizedCaseInsensitiveContains(searchText) ||
                receipt.receiptItems.contains { $0.name.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Apply type filter
        switch selectedFilter {
        case .all:
            break
        case .purchases:
            receipts = receipts.filter { $0.receiptTypeEnum == .purchase }
        case .refunds:
            receipts = receipts.filter { $0.receiptTypeEnum == .refund }
        case .exchanges:
            receipts = receipts.filter { $0.receiptTypeEnum == .exchange }
        case .custom:
            if !selectedTypes.isEmpty {
                receipts = receipts.filter { selectedTypes.contains($0.receiptTypeEnum) }
            }
        }
        
        // Apply date range filter
        switch selectedDateRange {
        case .all:
            break
        case .today:
            receipts = receipts.filter { Calendar.current.isDateInToday($0.transactionDate) }
        case .thisWeek:
            receipts = receipts.filter { Calendar.current.isDate($0.transactionDate, equalTo: Date(), toGranularity: .weekOfYear) }
        case .thisMonth:
            receipts = receipts.filter { Calendar.current.isDate($0.transactionDate, equalTo: Date(), toGranularity: .month) }
        case .thisYear:
            receipts = receipts.filter { Calendar.current.isDate($0.transactionDate, equalTo: Date(), toGranularity: .year) }
        case .custom(let startDate, let endDate):
            receipts = receipts.filter { $0.transactionDate >= startDate && $0.transactionDate <= endDate }
        }
        
        // Apply amount range filter
        switch selectedAmountRange {
        case .all:
            break
        case .under100:
            receipts = receipts.filter { $0.totalAmount < 100 }
        case .between100and500:
            receipts = receipts.filter { $0.totalAmount >= 100 && $0.totalAmount <= 500 }
        case .between500and1000:
            receipts = receipts.filter { $0.totalAmount >= 500 && $0.totalAmount <= 1000 }
        case .over1000:
            receipts = receipts.filter { $0.totalAmount > 1000 }
        case .custom(let minAmount, let maxAmount):
            receipts = receipts.filter { $0.totalAmount >= minAmount && $0.totalAmount <= maxAmount }
        }
        
        // Apply merchant filter
        if !selectedMerchants.isEmpty {
            receipts = receipts.filter { selectedMerchants.contains($0.merchantName) }
        }
        
        // Apply sorting
        switch sortOption {
        case .dateDescending:
            receipts = receipts.sorted { $0.transactionDate > $1.transactionDate }
        case .dateAscending:
            receipts = receipts.sorted { $0.transactionDate < $1.transactionDate }
        case .amountDescending:
            receipts = receipts.sorted { $0.totalAmount > $1.totalAmount }
        case .amountAscending:
            receipts = receipts.sorted { $0.totalAmount < $1.totalAmount }
        case .merchantAscending:
            receipts = receipts.sorted { $0.merchantName < $1.merchantName }
        case .merchantDescending:
            receipts = receipts.sorted { $0.merchantName > $1.merchantName }
        }
        
        return receipts
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and Filter Bar
                VStack(spacing: 12) {
                    // Search Bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.secondary)
                        
                        TextField("Search receipts...", text: $searchText)
                            .textFieldStyle(PlainTextFieldStyle())
                        
                        if !searchText.isEmpty {
                            Button("Clear") {
                                searchText = ""
                            }
                            .foregroundColor(.blue)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    
                    // Filter and Sort Buttons
                    HStack(spacing: 12) {
                        Button(action: { showingFilterSheet = true }) {
                            HStack(spacing: 4) {
                                Image(systemName: "line.3.horizontal.decrease.circle")
                                Text("Filter")
                            }
                            .foregroundColor(.blue)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                        }
                        
                        Button(action: { showingSortSheet = true }) {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.up.arrow.down")
                                Text("Sort")
                            }
                            .foregroundColor(.blue)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)
                        }
                        
                        Spacer()
                        
                        Text("\(filteredReceipts.count) receipts")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                // Receipts List
                if receiptService.isLoading {
                    Spacer()
                    ProgressView("Loading receipts...")
                    Spacer()
                } else if filteredReceipts.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "receipt")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        
                        Text("No receipts found")
                            .font(.title2)
                            .fontWeight(.medium)
                        
                        Text(searchText.isEmpty ? "Your digital receipts will appear here" : "Try adjusting your search or filters")
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredReceipts) { receipt in
                                ReceiptCardView(receipt: receipt) {
                                    selectedReceipt = receipt
                                    showingReceiptDetail = true
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                    }
                }
            }
            .navigationTitle("Digital Receipts")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingScanner = true }) {
                        Image(systemName: "camera.viewfinder")
                    }
                }
            }
            .sheet(isPresented: $showingReceiptDetail) {
                if let receipt = selectedReceipt {
                    ReceiptDetailView(receipt: receipt)
                }
            }
            .sheet(isPresented: $showingScanner) {
                ReceiptScannerView { scannedData in
                    // Handle scanned receipt data
                    handleScannedReceipt(scannedData)
                }
            }
            .sheet(isPresented: $showingFilterSheet) {
                ReceiptFilterView(
                    selectedFilter: $selectedFilter,
                    selectedDateRange: $selectedDateRange,
                    selectedAmountRange: $selectedAmountRange,
                    selectedMerchants: $selectedMerchants,
                    selectedTypes: $selectedTypes,
                    availableMerchants: Set(receiptService.receipts.map { $0.merchantName })
                )
            }
            .sheet(isPresented: $showingSortSheet) {
                ReceiptSortView(selectedSort: $sortOption)
            }
            .onAppear {
                Task {
                    try? await receiptService.fetchReceipts(for: "current_user_id") // Replace with actual user ID
                }
            }
        }
    }
    
    private func handleScannedReceipt(_ scannedData: ScannedReceiptData) {
        // Create receipt from scanned data
        Task {
            // This would typically create a receipt from the scanned data
            // For now, just refresh the receipts list
            try? await receiptService.fetchReceipts(for: "current_user_id")
        }
    }
}

// MARK: - Receipt Card View

struct ReceiptCardView: View {
    let receipt: DigitalReceipt
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(receipt.merchantName)
                            .font(.headline)
                            .foregroundColor(.primary)
                            .lineLimit(1)
                        
                        Text(receipt.receiptNumber)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(receipt.formattedTotalAmount)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text(receipt.formattedTransactionDate)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Receipt Type and Status
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: receipt.receiptTypeEnum.icon)
                            .foregroundColor(receipt.receiptTypeEnum == .purchase ? .green : .orange)
                        Text(receipt.receiptTypeEnum.displayName)
                            .font(.caption)
                            .foregroundColor(receipt.receiptTypeEnum == .purchase ? .green : .orange)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Circle()
                            .fill(receipt.receiptStatus.color == "green" ? Color.green : Color.orange)
                            .frame(width: 8, height: 8)
                        Text(receipt.receiptStatus.displayName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // Items Summary
                if !receipt.receiptItems.isEmpty {
                    HStack {
                        Text("\(receipt.totalItems) items")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        if receipt.receiptItems.count > 3 {
                            Text("+ \(receipt.receiptItems.count - 3) more")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                // Payment Method
                HStack {
                    Image(systemName: receipt.paymentMethodEnum.icon)
                        .foregroundColor(.blue)
                    Text(receipt.paymentMethodEnum.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if receipt.isShared {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.blue)
                    }
                }
            }
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Supporting Types

enum ReceiptFilter: String, CaseIterable {
    case all = "all"
    case purchases = "purchases"
    case refunds = "refunds"
    case exchanges = "exchanges"
    case custom = "custom"
    
    var displayName: String {
        switch self {
        case .all:
            return "All Receipts"
        case .purchases:
            return "Purchases"
        case .refunds:
            return "Refunds"
        case .exchanges:
            return "Exchanges"
        case .custom:
            return "Custom"
        }
    }
}

enum ReceiptSortOption: String, CaseIterable {
    case dateDescending = "date_desc"
    case dateAscending = "date_asc"
    case amountDescending = "amount_desc"
    case amountAscending = "amount_asc"
    case merchantAscending = "merchant_asc"
    case merchantDescending = "merchant_desc"
    
    var displayName: String {
        switch self {
        case .dateDescending:
            return "Date (Newest First)"
        case .dateAscending:
            return "Date (Oldest First)"
        case .amountDescending:
            return "Amount (Highest First)"
        case .amountAscending:
            return "Amount (Lowest First)"
        case .merchantAscending:
            return "Merchant (A-Z)"
        case .merchantDescending:
            return "Merchant (Z-A)"
        }
    }
}

enum DateRange {
    case all
    case today
    case thisWeek
    case thisMonth
    case thisYear
    case custom(Date, Date)
}

enum AmountRange {
    case all
    case under100
    case between100and500
    case between500and1000
    case over1000
    case custom(Double, Double)
}

// MARK: - Preview

struct DigitalReceiptsView_Previews: PreviewProvider {
    static var previews: some View {
        DigitalReceiptsView()
    }
}
