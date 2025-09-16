/**
 * Digital Receipt Service
 * Handles generation, storage, and management of digital receipts
 */

import Foundation
import CoreData
import Combine
import UIKit
import PDFKit
import Vision
import VisionKit

@MainActor
class DigitalReceiptService: ObservableObject {
    @Published var isLoading = false
    @Published var error: Error?
    @Published var receipts: [DigitalReceipt] = []
    
    private let persistenceController: PersistenceController
    private let context: NSManagedObjectContext
    private var cancellables = Set<AnyCancellable>()
    
    init(persistenceController: PersistenceController) {
        self.persistenceController = persistenceController
        self.context = persistenceController.container.viewContext
    }
    
    // MARK: - Receipt Generation
    
    /// Creates a digital receipt from a transaction
    func createReceiptFromTransaction(
        transaction: Transaction,
        merchantInfo: MerchantInfo,
        items: [ReceiptItemData],
        userInfo: UserInfo
    ) async throws -> DigitalReceipt {
        isLoading = true
        defer { isLoading = false }
        
        let receipt = DigitalReceipt(context: context)
        receipt.id = UUID()
        receipt.receiptNumber = generateReceiptNumber()
        receipt.transactionId = transaction.id
        receipt.userId = userInfo.userId
        receipt.merchantName = merchantInfo.name
        receipt.merchantAddress = merchantInfo.address
        receipt.merchantPhone = merchantInfo.phone
        receipt.merchantEmail = merchantInfo.email
        receipt.merchantVATNumber = merchantInfo.vatNumber
        receipt.transactionDate = transaction.date ?? Date()
        receipt.totalAmount = transaction.amount ?? 0
        receipt.currency = "NAD"
        receipt.paymentMethod = transaction.type ?? "buffr_wallet"
        receipt.referenceNumber = transaction.referenceNumber
        receipt.status = "completed"
        receipt.receiptType = "purchase"
        receipt.subtotal = calculateSubtotal(items: items)
        receipt.taxAmount = calculateTaxAmount(items: items)
        receipt.taxRate = 0.15 // 15% VAT in Namibia
        receipt.discountAmount = calculateDiscountAmount(items: items)
        receipt.serviceCharge = 0
        receipt.customerName = userInfo.name
        receipt.customerEmail = userInfo.email
        receipt.customerPhone = userInfo.phone
        receipt.notes = transaction.notes
        receipt.createdAt = Date()
        receipt.updatedAt = Date()
        receipt.expiresAt = Calendar.current.date(byAdding: .year, value: 7, to: Date()) // 7 years retention
        receipt.isShared = false
        receipt.shareCount = 0
        receipt.accessCount = 0
        
        // Generate QR code and verification hash
        receipt.qrCodeData = generateQRCodeData(for: receipt)
        receipt.verificationHash = generateVerificationHash(for: receipt)
        
        // Add receipt items
        for itemData in items {
            let item = ReceiptItem(context: context)
            item.id = UUID()
            item.name = itemData.name
            item.description = itemData.description
            item.sku = itemData.sku
            item.barcode = itemData.barcode
            item.category = itemData.category
            item.brand = itemData.brand
            item.unitPrice = itemData.unitPrice
            item.quantity = itemData.quantity
            item.unit = itemData.unit
            item.totalPrice = itemData.totalPrice
            item.discountAmount = itemData.discountAmount
            item.discountPercentage = itemData.discountPercentage
            item.taxAmount = itemData.taxAmount
            item.taxRate = itemData.taxRate
            item.isTaxable = itemData.isTaxable
            item.isDiscounted = itemData.discountAmount > 0
            item.productId = itemData.productId
            item.variantId = itemData.variantId
            item.weight = itemData.weight
            item.dimensions = itemData.dimensions
            item.color = itemData.color
            item.size = itemData.size
            item.material = itemData.material
            item.warrantyPeriod = itemData.warrantyPeriod
            item.returnPolicy = itemData.returnPolicy
            item.isReturnable = itemData.isReturnable
            item.returnDeadline = itemData.returnDeadline
            item.createdAt = Date()
            item.updatedAt = Date()
            item.receipt = receipt
            
            receipt.addToItems(item)
        }
        
        // Save to Core Data
        try context.save()
        
        // Add to published receipts
        receipts.append(receipt)
        
        return receipt
    }
    
    /// Creates a refund receipt
    func createRefundReceipt(
        originalReceipt: DigitalReceipt,
        refundAmount: Double,
        refundItems: [ReceiptItem]?,
        reason: String
    ) async throws -> DigitalReceipt {
        isLoading = true
        defer { isLoading = false }
        
        let refundReceipt = DigitalReceipt(context: context)
        refundReceipt.id = UUID()
        refundReceipt.receiptNumber = generateReceiptNumber()
        refundReceipt.transactionId = nil // Will be set when transaction is created
        refundReceipt.userId = originalReceipt.userId
        refundReceipt.merchantName = originalReceipt.merchantName
        refundReceipt.merchantAddress = originalReceipt.merchantAddress
        refundReceipt.merchantPhone = originalReceipt.merchantPhone
        refundReceipt.merchantEmail = originalReceipt.merchantEmail
        refundReceipt.merchantVATNumber = originalReceipt.merchantVATNumber
        refundReceipt.transactionDate = Date()
        refundReceipt.totalAmount = -refundAmount // Negative for refund
        refundReceipt.currency = originalReceipt.currency
        refundReceipt.paymentMethod = originalReceipt.paymentMethod
        refundReceipt.status = "completed"
        refundReceipt.receiptType = "refund"
        refundReceipt.originalReceiptId = originalReceipt.id
        refundReceipt.subtotal = -refundAmount
        refundReceipt.taxAmount = -calculateRefundTax(originalReceipt: originalReceipt, refundAmount: refundAmount)
        refundReceipt.taxRate = originalReceipt.taxRate
        refundReceipt.discountAmount = 0
        refundReceipt.serviceCharge = 0
        refundReceipt.customerName = originalReceipt.customerName
        refundReceipt.customerEmail = originalReceipt.customerEmail
        refundReceipt.customerPhone = originalReceipt.customerPhone
        refundReceipt.notes = "Refund: \(reason)"
        refundReceipt.createdAt = Date()
        refundReceipt.updatedAt = Date()
        refundReceipt.expiresAt = Calendar.current.date(byAdding: .year, value: 7, to: Date())
        refundReceipt.isShared = false
        refundReceipt.shareCount = 0
        refundReceipt.accessCount = 0
        
        // Generate QR code and verification hash
        refundReceipt.qrCodeData = generateQRCodeData(for: refundReceipt)
        refundReceipt.verificationHash = generateVerificationHash(for: refundReceipt)
        
        // Add refund items if specified
        if let refundItems = refundItems {
            for item in refundItems {
                let refundItem = ReceiptItem(context: context)
                refundItem.id = UUID()
                refundItem.name = item.name
                refundItem.description = item.description
                refundItem.sku = item.sku
                refundItem.barcode = item.barcode
                refundItem.category = item.category
                refundItem.brand = item.brand
                refundItem.unitPrice = -item.unitPrice // Negative for refund
                refundItem.quantity = item.quantity
                refundItem.unit = item.unit
                refundItem.totalPrice = -item.totalPrice // Negative for refund
                refundItem.discountAmount = 0
                refundItem.discountPercentage = 0
                refundItem.taxAmount = -item.taxAmount // Negative for refund
                refundItem.taxRate = item.taxRate
                refundItem.isTaxable = item.isTaxable
                refundItem.isDiscounted = false
                refundItem.productId = item.productId
                refundItem.variantId = item.variantId
                refundItem.weight = item.weight
                refundItem.dimensions = item.dimensions
                refundItem.color = item.color
                refundItem.size = item.size
                refundItem.material = item.material
                refundItem.warrantyPeriod = item.warrantyPeriod
                refundItem.returnPolicy = item.returnPolicy
                refundItem.isReturnable = item.isReturnable
                refundItem.returnDeadline = item.returnDeadline
                refundItem.createdAt = Date()
                refundItem.updatedAt = Date()
                refundItem.receipt = refundReceipt
                
                refundReceipt.addToItems(refundItem)
            }
        }
        
        // Link to original receipt
        originalReceipt.addToRelatedReceipts(refundReceipt)
        
        // Save to Core Data
        try context.save()
        
        // Add to published receipts
        receipts.append(refundReceipt)
        
        return refundReceipt
    }
    
    // MARK: - Receipt Management
    
    /// Fetches all receipts for a user
    func fetchReceipts(for userId: String) async throws -> [DigitalReceipt] {
        let request: NSFetchRequest<DigitalReceipt> = DigitalReceipt.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@", userId)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DigitalReceipt.transactionDate, ascending: false)]
        
        let fetchedReceipts = try context.fetch(request)
        receipts = fetchedReceipts
        return fetchedReceipts
    }
    
    /// Fetches a specific receipt by ID
    func fetchReceipt(by id: UUID) async throws -> DigitalReceipt? {
        let request: NSFetchRequest<DigitalReceipt> = DigitalReceipt.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        
        let receipts = try context.fetch(request)
        return receipts.first
    }
    
    /// Updates receipt access count
    func updateAccessCount(for receipt: DigitalReceipt) async throws {
        receipt.accessCount += 1
        receipt.lastAccessedAt = Date()
        receipt.updatedAt = Date()
        
        try context.save()
    }
    
    /// Updates receipt share count
    func updateShareCount(for receipt: DigitalReceipt) async throws {
        receipt.shareCount += 1
        receipt.lastSharedAt = Date()
        receipt.isShared = true
        receipt.updatedAt = Date()
        
        try context.save()
    }
    
    /// Deletes a receipt
    func deleteReceipt(_ receipt: DigitalReceipt) async throws {
        context.delete(receipt)
        try context.save()
        
        receipts.removeAll { $0.id == receipt.id }
    }
    
    // MARK: - Receipt Search and Filtering
    
    /// Searches receipts by merchant name
    func searchReceipts(by merchantName: String, userId: String) async throws -> [DigitalReceipt] {
        let request: NSFetchRequest<DigitalReceipt> = DigitalReceipt.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@ AND merchantName CONTAINS[cd] %@", userId, merchantName)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DigitalReceipt.transactionDate, ascending: false)]
        
        return try context.fetch(request)
    }
    
    /// Searches receipts by date range
    func searchReceipts(from startDate: Date, to endDate: Date, userId: String) async throws -> [DigitalReceipt] {
        let request: NSFetchRequest<DigitalReceipt> = DigitalReceipt.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@ AND transactionDate >= %@ AND transactionDate <= %@", userId, startDate as CVarArg, endDate as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DigitalReceipt.transactionDate, ascending: false)]
        
        return try context.fetch(request)
    }
    
    /// Searches receipts by amount range
    func searchReceipts(minAmount: Double, maxAmount: Double, userId: String) async throws -> [DigitalReceipt] {
        let request: NSFetchRequest<DigitalReceipt> = DigitalReceipt.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@ AND totalAmount >= %f AND totalAmount <= %f", userId, minAmount, maxAmount)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DigitalReceipt.transactionDate, ascending: false)]
        
        return try context.fetch(request)
    }
    
    /// Searches receipts by receipt type
    func searchReceipts(by type: ReceiptType, userId: String) async throws -> [DigitalReceipt] {
        let request: NSFetchRequest<DigitalReceipt> = DigitalReceipt.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@ AND receiptType == %@", userId, type.rawValue)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DigitalReceipt.transactionDate, ascending: false)]
        
        return try context.fetch(request)
    }
    
    // MARK: - Receipt Statistics
    
    /// Gets receipt statistics for a user
    func getReceiptStatistics(for userId: String) async throws -> ReceiptStatistics {
        let request: NSFetchRequest<DigitalReceipt> = DigitalReceipt.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@", userId)
        
        let receipts = try context.fetch(request)
        
        let totalReceipts = receipts.count
        let totalAmount = receipts.reduce(0) { $0 + $1.totalAmount }
        let averageAmount = totalReceipts > 0 ? totalAmount / Double(totalReceipts) : 0
        
        let receiptsByType = Dictionary(grouping: receipts) { $0.receiptTypeEnum }
        let receiptsByMonth = Dictionary(grouping: receipts) { receipt in
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM"
            return formatter.string(from: receipt.transactionDate)
        }
        
        let topMerchants = Dictionary(grouping: receipts) { $0.merchantName }
            .mapValues { $0.count }
            .sorted { $0.value > $1.value }
            .prefix(5)
            .map { (merchant: $0.key, count: $0.value) }
        
        return ReceiptStatistics(
            totalReceipts: totalReceipts,
            totalAmount: totalAmount,
            averageAmount: averageAmount,
            receiptsByType: receiptsByType.mapValues { $0.count },
            receiptsByMonth: receiptsByMonth.mapValues { $0.count },
            topMerchants: topMerchants
        )
    }
    
    // MARK: - Receipt Export and Sharing
    
    /// Exports receipt as PDF
    func exportReceiptAsPDF(_ receipt: DigitalReceipt) async throws -> Data {
        let pdfGenerator = ReceiptPDFGenerator()
        return try await pdfGenerator.generatePDF(for: receipt)
    }
    
    /// Exports receipt as image
    func exportReceiptAsImage(_ receipt: DigitalReceipt) async throws -> UIImage {
        let imageGenerator = ReceiptImageGenerator()
        return try await imageGenerator.generateImage(for: receipt)
    }
    
    /// Shares receipt via system share sheet
    func shareReceipt(_ receipt: DigitalReceipt, from viewController: UIViewController) async throws {
        let pdfData = try await exportReceiptAsPDF(receipt)
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(receipt.receiptNumber).pdf")
        
        try pdfData.write(to: tempURL)
        
        let activityViewController = UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)
        
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceView = viewController.view
            popover.sourceRect = CGRect(x: viewController.view.bounds.midX, y: viewController.view.bounds.midY, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        viewController.present(activityViewController, animated: true)
        
        // Update share count
        try await updateShareCount(for: receipt)
    }
    
    // MARK: - Receipt Verification
    
    /// Verifies receipt authenticity
    func verifyReceipt(_ receipt: DigitalReceipt) async throws -> ReceiptVerificationResult {
        let expectedHash = generateVerificationHash(for: receipt)
        let isValid = receipt.verificationHash == expectedHash
        
        return ReceiptVerificationResult(
            isValid: isValid,
            verificationDate: Date(),
            hashMatch: isValid,
            receiptIntegrity: isValid ? .valid : .invalid
        )
    }
    
    // MARK: - Receipt Scanning
    
    /// Scans receipt from image using Vision framework
    func scanReceiptFromImage(_ image: UIImage) async throws -> ScannedReceiptData {
        let textRecognizer = VNRecognizeTextRequest()
        textRecognizer.recognitionLevel = .accurate
        textRecognizer.usesLanguageCorrection = true
        
        guard let cgImage = image.cgImage else {
            throw ReceiptError.invalidImage
        }
        
        let requestHandler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        return try await withCheckedThrowingContinuation { continuation in
            do {
                try requestHandler.perform([textRecognizer])
                
                guard let observations = textRecognizer.results else {
                    continuation.resume(throwing: ReceiptError.textRecognitionFailed)
                    return
                }
                
                let extractedText = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
                
                let scannedData = parseScannedReceiptText(extractedText)
                continuation.resume(returning: scannedData)
                
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    // MARK: - Private Helper Methods
    
    private func generateReceiptNumber() -> String {
        let timestamp = Int(Date().timeIntervalSince1970)
        let random = Int.random(in: 1000...9999)
        return "BR\(timestamp)\(random)"
    }
    
    private func generateQRCodeData(for receipt: DigitalReceipt) -> String {
        let data = [
            "receiptId": receipt.id.uuidString,
            "receiptNumber": receipt.receiptNumber,
            "merchantName": receipt.merchantName,
            "amount": String(receipt.totalAmount),
            "date": ISO8601DateFormatter().string(from: receipt.transactionDate),
            "hash": receipt.verificationHash ?? ""
        ]
        
        if let jsonData = try? JSONSerialization.data(withJSONObject: data),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            return jsonString
        }
        
        return ""
    }
    
    private func generateVerificationHash(for receipt: DigitalReceipt) -> String {
        let data = "\(receipt.id.uuidString)\(receipt.receiptNumber)\(receipt.merchantName)\(receipt.totalAmount)\(receipt.transactionDate.timeIntervalSince1970)"
        return data.sha256
    }
    
    private func calculateSubtotal(items: [ReceiptItemData]) -> Double {
        return items.reduce(0) { $0 + $1.totalPrice }
    }
    
    private func calculateTaxAmount(items: [ReceiptItemData]) -> Double {
        return items.reduce(0) { $0 + $1.taxAmount }
    }
    
    private func calculateDiscountAmount(items: [ReceiptItemData]) -> Double {
        return items.reduce(0) { $0 + $1.discountAmount }
    }
    
    private func calculateRefundTax(originalReceipt: DigitalReceipt, refundAmount: Double) -> Double {
        let refundRatio = refundAmount / originalReceipt.totalAmount
        return originalReceipt.taxAmount * refundRatio
    }
    
    private func parseScannedReceiptText(_ text: String) -> ScannedReceiptData {
        // Simple parsing logic - in production, this would be more sophisticated
        let lines = text.components(separatedBy: .newlines)
        
        var merchantName = ""
        var totalAmount = 0.0
        var transactionDate = Date()
        var items: [ScannedReceiptItem] = []
        
        for line in lines {
            let trimmedLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Extract merchant name (usually first line or contains business keywords)
            if merchantName.isEmpty && (trimmedLine.contains("LTD") || trimmedLine.contains("PTY") || trimmedLine.contains("CC")) {
                merchantName = trimmedLine
            }
            
            // Extract total amount (look for currency symbols and numbers)
            if let amount = extractAmount(from: trimmedLine) {
                totalAmount = amount
            }
            
            // Extract date
            if let date = extractDate(from: trimmedLine) {
                transactionDate = date
            }
            
            // Extract items (lines with prices)
            if let item = extractItem(from: trimmedLine) {
                items.append(item)
            }
        }
        
        return ScannedReceiptData(
            merchantName: merchantName,
            totalAmount: totalAmount,
            transactionDate: transactionDate,
            items: items,
            rawText: text
        )
    }
    
    private func extractAmount(from text: String) -> Double? {
        let regex = try? NSRegularExpression(pattern: #"N?\$?(\d+\.?\d*)"#)
        let range = NSRange(location: 0, length: text.utf16.count)
        
        if let match = regex?.firstMatch(in: text, options: [], range: range) {
            let amountString = (text as NSString).substring(with: match.range(at: 1))
            return Double(amountString)
        }
        
        return nil
    }
    
    private func extractDate(from text: String) -> Date? {
        let formatters = [
            DateFormatter.dateFormatter(format: "dd/MM/yyyy"),
            DateFormatter.dateFormatter(format: "dd-MM-yyyy"),
            DateFormatter.dateFormatter(format: "yyyy-MM-dd"),
            DateFormatter.dateFormatter(format: "dd MMM yyyy")
        ]
        
        for formatter in formatters {
            if let date = formatter.date(from: text) {
                return date
            }
        }
        
        return nil
    }
    
    private func extractItem(from text: String) -> ScannedReceiptItem? {
        // Simple item extraction - look for lines with prices
        if let amount = extractAmount(from: text), amount > 0 {
            let parts = text.components(separatedBy: .whitespaces)
            if parts.count >= 2 {
                let name = parts.dropLast().joined(separator: " ")
                return ScannedReceiptItem(name: name, price: amount, quantity: 1)
            }
        }
        
        return nil
    }
}

// MARK: - Supporting Types

struct MerchantInfo {
    let name: String
    let address: String?
    let phone: String?
    let email: String?
    let vatNumber: String?
}

struct UserInfo {
    let userId: String
    let name: String?
    let email: String?
    let phone: String?
}

struct ReceiptItemData {
    let name: String
    let description: String?
    let sku: String?
    let barcode: String?
    let category: String?
    let brand: String?
    let unitPrice: Double
    let quantity: Double
    let unit: String
    let totalPrice: Double
    let discountAmount: Double
    let discountPercentage: Double
    let taxAmount: Double
    let taxRate: Double
    let isTaxable: Bool
    let productId: String?
    let variantId: String?
    let weight: Double
    let dimensions: String?
    let color: String?
    let size: String?
    let material: String?
    let warrantyPeriod: String?
    let returnPolicy: String?
    let isReturnable: Bool
    let returnDeadline: Date?
}

struct ReceiptStatistics {
    let totalReceipts: Int
    let totalAmount: Double
    let averageAmount: Double
    let receiptsByType: [ReceiptType: Int]
    let receiptsByMonth: [String: Int]
    let topMerchants: [(merchant: String, count: Int)]
}

struct ReceiptVerificationResult {
    let isValid: Bool
    let verificationDate: Date
    let hashMatch: Bool
    let receiptIntegrity: ReceiptIntegrity
}

enum ReceiptIntegrity {
    case valid
    case invalid
    case tampered
    case expired
}

struct ScannedReceiptData {
    let merchantName: String
    let totalAmount: Double
    let transactionDate: Date
    let items: [ScannedReceiptItem]
    let rawText: String
}

struct ScannedReceiptItem {
    let name: String
    let price: Double
    let quantity: Double
}

enum ReceiptError: Error, LocalizedError {
    case invalidImage
    case textRecognitionFailed
    case parsingFailed
    case exportFailed
    case verificationFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Invalid image provided"
        case .textRecognitionFailed:
            return "Failed to recognize text in image"
        case .parsingFailed:
            return "Failed to parse receipt data"
        case .exportFailed:
            return "Failed to export receipt"
        case .verificationFailed:
            return "Failed to verify receipt"
        }
    }
}

// MARK: - Extensions

extension String {
    var sha256: String {
        let data = Data(self.utf8)
        let hash = data.withUnsafeBytes { bytes in
            return bytes.bindMemory(to: UInt8.self)
        }
        return hash.map { String(format: "%02x", $0) }.joined()
    }
}

extension DateFormatter {
    static func dateFormatter(format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter
    }
}
