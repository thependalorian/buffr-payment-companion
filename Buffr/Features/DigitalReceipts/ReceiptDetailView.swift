/**
 * Receipt Detail View
 * Detailed view for displaying individual digital receipts
 */

import SwiftUI
import PDFKit

struct ReceiptDetailView: View {
    let receipt: DigitalReceipt
    @StateObject private var receiptService = DigitalReceiptService(persistenceController: PersistenceController.shared)
    @State private var showingShareSheet = false
    @State private var showingPDFViewer = false
    @State private var showingImagePreview = false
    @State private var pdfData: Data?
    @State private var receiptImage: UIImage?
    @State private var showingVerification = false
    @State private var verificationResult: ReceiptVerificationResult?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header Section
                    headerSection
                    
                    // Merchant Information
                    merchantSection
                    
                    // Receipt Details
                    detailsSection
                    
                    // Items Section
                    itemsSection
                    
                    // Totals Section
                    totalsSection
                    
                    // Footer Section
                    footerSection
                    
                    // Actions Section
                    actionsSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .navigationTitle("Receipt Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { generateAndShowPDF() }) {
                            Label("Export as PDF", systemImage: "doc.richtext")
                        }
                        
                        Button(action: { generateAndShowImage() }) {
                            Label("Export as Image", systemImage: "photo")
                        }
                        
                        Button(action: { verifyReceipt() }) {
                            Label("Verify Receipt", systemImage: "checkmark.shield")
                        }
                        
                        Button(action: { showingShareSheet = true }) {
                            Label("Share Receipt", systemImage: "square.and.arrow.up")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showingPDFViewer) {
                if let pdfData = pdfData {
                    PDFViewerView(pdfData: pdfData)
                }
            }
            .sheet(isPresented: $showingImagePreview) {
                if let image = receiptImage {
                    ImagePreviewView(image: image)
                }
            }
            .sheet(isPresented: $showingVerification) {
                if let result = verificationResult {
                    ReceiptVerificationView(result: result)
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(items: [receipt.receiptNumber])
            }
            .onAppear {
                Task {
                    try? await receiptService.updateAccessCount(for: receipt)
                }
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            // Receipt Number
            Text("DIGITAL RECEIPT")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(receipt.receiptNumber)
                .font(.headline)
                .foregroundColor(.secondary)
            
            // Status Badge
            HStack(spacing: 8) {
                Circle()
                    .fill(receipt.receiptStatus.color == "green" ? Color.green : Color.orange)
                    .frame(width: 8, height: 8)
                
                Text(receipt.receiptStatus.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(receipt.receiptStatus.color == "green" ? .green : .orange)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                (receipt.receiptStatus.color == "green" ? Color.green : Color.orange).opacity(0.1)
            )
            .cornerRadius(12)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Merchant Section
    
    private var merchantSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Merchant Information")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(receipt.merchantName)
                    .font(.title3)
                    .fontWeight(.medium)
                
                if let address = receipt.merchantAddress, !address.isEmpty {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "location")
                            .foregroundColor(.secondary)
                            .frame(width: 16)
                        Text(address)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let phone = receipt.merchantPhone, !phone.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "phone")
                            .foregroundColor(.secondary)
                            .frame(width: 16)
                        Text(phone)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let email = receipt.merchantEmail, !email.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "envelope")
                            .foregroundColor(.secondary)
                            .frame(width: 16)
                        Text(email)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let vatNumber = receipt.merchantVATNumber, !vatNumber.isEmpty {
                    HStack(spacing: 8) {
                        Image(systemName: "doc.text")
                            .foregroundColor(.secondary)
                            .frame(width: 16)
                        Text("VAT: \(vatNumber)")
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Details Section
    
    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Transaction Details")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                DetailRowView(
                    title: "Date & Time",
                    value: receipt.formattedTransactionDate,
                    icon: "calendar"
                )
                
                DetailRowView(
                    title: "Payment Method",
                    value: receipt.paymentMethodEnum.displayName,
                    icon: receipt.paymentMethodEnum.icon
                )
                
                if let referenceNumber = receipt.referenceNumber, !referenceNumber.isEmpty {
                    DetailRowView(
                        title: "Reference Number",
                        value: referenceNumber,
                        icon: "number"
                    )
                }
                
                if let customerName = receipt.customerName, !customerName.isEmpty {
                    DetailRowView(
                        title: "Customer",
                        value: customerName,
                        icon: "person"
                    )
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Items Section
    
    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Items (\(receipt.totalItems))")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                ForEach(receipt.receiptItems, id: \.id) { item in
                    ReceiptItemRowView(item: item)
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Totals Section
    
    private var totalsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Summary")
                .font(.headline)
                .fontWeight(.semibold)
            
            VStack(spacing: 8) {
                TotalRowView(
                    title: "Subtotal",
                    amount: receipt.formattedSubtotal,
                    isHighlighted: false
                )
                
                if receipt.discountAmount > 0 {
                    TotalRowView(
                        title: "Discount",
                        amount: "-\(receipt.formattedDiscountAmount)",
                        isHighlighted: false
                    )
                }
                
                if receipt.taxAmount > 0 {
                    TotalRowView(
                        title: "Tax (\(Int(receipt.taxRate * 100))%)",
                        amount: receipt.formattedTaxAmount,
                        isHighlighted: false
                    )
                }
                
                if receipt.serviceCharge > 0 {
                    TotalRowView(
                        title: "Service Charge",
                        amount: String(format: "N$%.2f", receipt.serviceCharge),
                        isHighlighted: false
                    )
                }
                
                Divider()
                
                TotalRowView(
                    title: "Total",
                    amount: receipt.formattedTotalAmount,
                    isHighlighted: true
                )
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Footer Section
    
    private var footerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let notes = receipt.notes, !notes.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(notes)
                        .foregroundColor(.secondary)
                }
            }
            
            if let terms = receipt.termsAndConditions, !terms.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Terms & Conditions")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(terms)
                        .foregroundColor(.secondary)
                }
            }
            
            if let returnPolicy = receipt.returnPolicy, !returnPolicy.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Return Policy")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(returnPolicy)
                        .foregroundColor(.secondary)
                }
            }
            
            if let warranty = receipt.warrantyInfo, !warranty.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Warranty")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(warranty)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }
    
    // MARK: - Actions Section
    
    private var actionsSection: some View {
        VStack(spacing: 12) {
            // Primary Actions
            HStack(spacing: 12) {
                Button(action: { generateAndShowPDF() }) {
                    HStack {
                        Image(systemName: "doc.richtext")
                        Text("Export PDF")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                
                Button(action: { generateAndShowImage() }) {
                    HStack {
                        Image(systemName: "photo")
                        Text("Export Image")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
            }
            
            // Secondary Actions
            HStack(spacing: 12) {
                Button(action: { verifyReceipt() }) {
                    HStack {
                        Image(systemName: "checkmark.shield")
                        Text("Verify")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                
                Button(action: { showingShareSheet = true }) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share")
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.purple)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func generateAndShowPDF() {
        Task {
            do {
                let data = try await receiptService.exportReceiptAsPDF(receipt)
                await MainActor.run {
                    pdfData = data
                    showingPDFViewer = true
                }
            } catch {
                // Handle error
            }
        }
    }
    
    private func generateAndShowImage() {
        Task {
            do {
                let image = try await receiptService.exportReceiptAsImage(receipt)
                await MainActor.run {
                    receiptImage = image
                    showingImagePreview = true
                }
            } catch {
                // Handle error
            }
        }
    }
    
    private func verifyReceipt() {
        Task {
            do {
                let result = try await receiptService.verifyReceipt(receipt)
                await MainActor.run {
                    verificationResult = result
                    showingVerification = true
                }
            } catch {
                // Handle error
            }
        }
    }
}

// MARK: - Supporting Views

struct DetailRowView: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.secondary)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            
            Spacer()
        }
    }
}

struct ReceiptItemRowView: View {
    let item: ReceiptItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    if let description = item.description, !description.isEmpty {
                        Text(description)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(item.formattedTotalPrice)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    Text("Qty: \(item.formattedQuantity)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if item.isOnSale {
                HStack {
                    Text("Discount: -\(item.formattedDiscountAmount) (\(item.formattedDiscountPercentage))")
                        .font(.caption)
                        .foregroundColor(.green)
                    Spacer()
                }
            }
        }
        .padding(.vertical, 4)
    }
}

struct TotalRowView: View {
    let title: String
    let amount: String
    let isHighlighted: Bool
    
    var body: some View {
        HStack {
            Text(title)
                .font(isHighlighted ? .headline : .subheadline)
                .fontWeight(isHighlighted ? .bold : .medium)
            
            Spacer()
            
            Text(amount)
                .font(isHighlighted ? .headline : .subheadline)
                .fontWeight(isHighlighted ? .bold : .medium)
        }
    }
}

// MARK: - Preview

struct ReceiptDetailView_Previews: PreviewProvider {
    static var previews: some View {
        // This would need a sample receipt for preview
        Text("Receipt Detail Preview")
    }
}
