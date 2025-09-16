/**
 * Receipt PDF Generator
 * Generates PDF documents from digital receipts
 */

import Foundation
import PDFKit
import UIKit

class ReceiptPDFGenerator {
    
    func generatePDF(for receipt: DigitalReceipt) async throws -> Data {
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let pdfData = try self.createPDFData(for: receipt)
                    continuation.resume(returning: pdfData)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    private func createPDFData(for receipt: DigitalReceipt) throws -> Data {
        let pdfMetaData = [
            kCGPDFContextCreator: "Buffr Payment Companion",
            kCGPDFContextAuthor: "Buffr",
            kCGPDFContextTitle: "Receipt \(receipt.receiptNumber)",
            kCGPDFContextSubject: "Digital Receipt"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 8.5 * 72.0 // 8.5 inches in points
        let pageHeight = 11.0 * 72.0 // 11 inches in points
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            let cgContext = context.cgContext
            drawReceiptContent(receipt: receipt, in: cgContext, pageRect: pageRect)
        }
        
        return data
    }
    
    private func drawReceiptContent(receipt: DigitalReceipt, in context: CGContext, pageRect: CGRect) {
        let margin: CGFloat = 40
        let contentWidth = pageRect.width - (margin * 2)
        var currentY: CGFloat = margin
        
        // Set up text attributes
        let titleFont = UIFont.boldSystemFont(ofSize: 24)
        let headerFont = UIFont.boldSystemFont(ofSize: 16)
        let bodyFont = UIFont.systemFont(ofSize: 14)
        let smallFont = UIFont.systemFont(ofSize: 12)
        
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: titleFont,
            .foregroundColor: UIColor.black
        ]
        
        let headerAttributes: [NSAttributedString.Key: Any] = [
            .font: headerFont,
            .foregroundColor: UIColor.black
        ]
        
        let bodyAttributes: [NSAttributedString.Key: Any] = [
            .font: bodyFont,
            .foregroundColor: UIColor.black
        ]
        
        let smallAttributes: [NSAttributedString.Key: Any] = [
            .font: smallFont,
            .foregroundColor: UIColor.gray
        ]
        
        // Draw header
        currentY = drawHeader(receipt: receipt, y: currentY, width: contentWidth, attributes: titleAttributes, context: context)
        currentY += 20
        
        // Draw merchant information
        currentY = drawMerchantInfo(receipt: receipt, y: currentY, width: contentWidth, attributes: bodyAttributes, context: context)
        currentY += 20
        
        // Draw receipt details
        currentY = drawReceiptDetails(receipt: receipt, y: currentY, width: contentWidth, attributes: bodyAttributes, context: context)
        currentY += 20
        
        // Draw items
        currentY = drawItems(receipt: receipt, y: currentY, width: contentWidth, attributes: bodyAttributes, context: context)
        currentY += 20
        
        // Draw totals
        currentY = drawTotals(receipt: receipt, y: currentY, width: contentWidth, attributes: bodyAttributes, context: context)
        currentY += 20
        
        // Draw footer
        currentY = drawFooter(receipt: receipt, y: currentY, width: contentWidth, attributes: smallAttributes, context: context)
    }
    
    private func drawHeader(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        let title = "DIGITAL RECEIPT"
        let titleSize = title.size(withAttributes: attributes)
        let titleX = (width - titleSize.width) / 2
        
        title.draw(at: CGPoint(x: titleX, y: y), withAttributes: attributes)
        
        let receiptNumber = "Receipt #: \(receipt.receiptNumber)"
        let numberAttributes = attributes.merging([.font: UIFont.systemFont(ofSize: 16)]) { _, new in new }
        let numberSize = receiptNumber.size(withAttributes: numberAttributes)
        let numberX = (width - numberSize.width) / 2
        
        receiptNumber.draw(at: CGPoint(x: numberX, y: y + titleSize.height + 10), withAttributes: numberAttributes)
        
        return y + titleSize.height + numberSize.height + 20
    }
    
    private func drawMerchantInfo(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        var currentY = y
        
        // Merchant name
        let merchantName = receipt.merchantName
        merchantName.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        currentY += 20
        
        // Merchant address
        if let address = receipt.merchantAddress, !address.isEmpty {
            address.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Merchant phone
        if let phone = receipt.merchantPhone, !phone.isEmpty {
            let phoneText = "Phone: \(phone)"
            phoneText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Merchant email
        if let email = receipt.merchantEmail, !email.isEmpty {
            let emailText = "Email: \(email)"
            emailText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // VAT number
        if let vatNumber = receipt.merchantVATNumber, !vatNumber.isEmpty {
            let vatText = "VAT Number: \(vatNumber)"
            vatText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        return currentY
    }
    
    private func drawReceiptDetails(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        var currentY = y
        
        // Transaction date
        let dateText = "Date: \(receipt.formattedTransactionDate)"
        dateText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        currentY += 20
        
        // Payment method
        let paymentText = "Payment Method: \(receipt.paymentMethodEnum.displayName)"
        paymentText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        currentY += 20
        
        // Reference number
        if let referenceNumber = receipt.referenceNumber, !referenceNumber.isEmpty {
            let refText = "Reference: \(referenceNumber)"
            refText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Customer information
        if let customerName = receipt.customerName, !customerName.isEmpty {
            let customerText = "Customer: \(customerName)"
            customerText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        return currentY
    }
    
    private func drawItems(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        var currentY = y
        
        // Items header
        let itemsHeader = "ITEMS"
        let headerAttributes = attributes.merging([.font: UIFont.boldSystemFont(ofSize: 16)]) { _, new in new }
        itemsHeader.draw(at: CGPoint(x: 0, y: currentY), withAttributes: headerAttributes)
        currentY += 30
        
        // Draw line separator
        context.setStrokeColor(UIColor.black.cgColor)
        context.setLineWidth(1.0)
        context.move(to: CGPoint(x: 0, y: currentY))
        context.addLine(to: CGPoint(x: width, y: currentY))
        context.strokePath()
        currentY += 10
        
        // Draw items
        for item in receipt.receiptItems {
            currentY = drawItem(item: item, y: currentY, width: width, attributes: attributes, context: context)
            currentY += 10
        }
        
        // Draw line separator
        context.setStrokeColor(UIColor.black.cgColor)
        context.setLineWidth(1.0)
        context.move(to: CGPoint(x: 0, y: currentY))
        context.addLine(to: CGPoint(x: width, y: currentY))
        context.strokePath()
        currentY += 10
        
        return currentY
    }
    
    private func drawItem(item: ReceiptItem, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        var currentY = y
        
        // Item name
        let itemName = item.name
        itemName.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        currentY += 20
        
        // Item details
        if let description = item.description, !description.isEmpty {
            let descText = "  \(description)"
            descText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Quantity and price
        let quantityText = "Qty: \(item.formattedQuantity)"
        let priceText = item.formattedTotalPrice
        
        let quantitySize = quantityText.size(withAttributes: attributes)
        let priceSize = priceText.size(withAttributes: attributes)
        
        quantityText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        priceText.draw(at: CGPoint(x: width - priceSize.width, y: currentY), withAttributes: attributes)
        currentY += 20
        
        // Unit price
        let unitPriceText = "Unit Price: \(item.formattedUnitPrice)"
        unitPriceText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        currentY += 20
        
        // Discount if applicable
        if item.isOnSale {
            let discountText = "Discount: -\(item.formattedDiscountAmount) (\(item.formattedDiscountPercentage))"
            discountText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Tax if applicable
        if item.isTaxable && item.taxAmount > 0 {
            let taxText = "Tax: \(item.formattedTaxAmount)"
            taxText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        return currentY
    }
    
    private func drawTotals(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        var currentY = y
        
        // Subtotal
        let subtotalText = "Subtotal:"
        let subtotalAmount = receipt.formattedSubtotal
        
        let subtotalSize = subtotalText.size(withAttributes: attributes)
        let amountSize = subtotalAmount.size(withAttributes: attributes)
        
        subtotalText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        subtotalAmount.draw(at: CGPoint(x: width - amountSize.width, y: currentY), withAttributes: attributes)
        currentY += 20
        
        // Discount
        if receipt.discountAmount > 0 {
            let discountText = "Discount:"
            let discountAmount = "-\(receipt.formattedDiscountAmount)"
            
            let discountSize = discountText.size(withAttributes: attributes)
            let discountAmountSize = discountAmount.size(withAttributes: attributes)
            
            discountText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            discountAmount.draw(at: CGPoint(x: width - discountAmountSize.width, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Tax
        if receipt.taxAmount > 0 {
            let taxText = "Tax (\(Int(receipt.taxRate * 100))%):"
            let taxAmount = receipt.formattedTaxAmount
            
            let taxSize = taxText.size(withAttributes: attributes)
            let taxAmountSize = taxAmount.size(withAttributes: attributes)
            
            taxText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            taxAmount.draw(at: CGPoint(x: width - taxAmountSize.width, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Service charge
        if receipt.serviceCharge > 0 {
            let serviceText = "Service Charge:"
            let serviceAmount = String(format: "N$%.2f", receipt.serviceCharge)
            
            let serviceSize = serviceText.size(withAttributes: attributes)
            let serviceAmountSize = serviceAmount.size(withAttributes: attributes)
            
            serviceText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            serviceAmount.draw(at: CGPoint(x: width - serviceAmountSize.width, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Total
        let totalAttributes = attributes.merging([.font: UIFont.boldSystemFont(ofSize: 16)]) { _, new in new }
        let totalText = "TOTAL:"
        let totalAmount = receipt.formattedTotalAmount
        
        let totalSize = totalText.size(withAttributes: totalAttributes)
        let totalAmountSize = totalAmount.size(withAttributes: totalAttributes)
        
        totalText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: totalAttributes)
        totalAmount.draw(at: CGPoint(x: width - totalAmountSize.width, y: currentY), withAttributes: totalAttributes)
        currentY += 30
        
        return currentY
    }
    
    private func drawFooter(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        var currentY = y
        
        // Thank you message
        let thankYouText = "Thank you for your business!"
        let thankYouSize = thankYouText.size(withAttributes: attributes)
        let thankYouX = (width - thankYouSize.width) / 2
        
        thankYouText.draw(at: CGPoint(x: thankYouX, y: currentY), withAttributes: attributes)
        currentY += 30
        
        // Notes
        if let notes = receipt.notes, !notes.isEmpty {
            let notesText = "Notes: \(notes)"
            notesText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Terms and conditions
        if let terms = receipt.termsAndConditions, !terms.isEmpty {
            let termsText = "Terms: \(terms)"
            termsText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Return policy
        if let returnPolicy = receipt.returnPolicy, !returnPolicy.isEmpty {
            let returnText = "Return Policy: \(returnPolicy)"
            returnText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Warranty info
        if let warranty = receipt.warrantyInfo, !warranty.isEmpty {
            let warrantyText = "Warranty: \(warranty)"
            warrantyText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Verification hash
        if let hash = receipt.verificationHash {
            let hashText = "Verification: \(hash)"
            hashText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 20
        }
        
        // Generated timestamp
        let timestampText = "Generated: \(Date().formatted())"
        timestampText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        currentY += 20
        
        // Buffr branding
        let brandingText = "Generated by Buffr Payment Companion"
        let brandingSize = brandingText.size(withAttributes: attributes)
        let brandingX = (width - brandingSize.width) / 2
        
        brandingText.draw(at: CGPoint(x: brandingX, y: currentY), withAttributes: attributes)
        
        return currentY + 30
    }
}
