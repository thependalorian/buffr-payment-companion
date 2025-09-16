/**
 * Receipt Image Generator
 * Generates image representations of digital receipts
 */

import Foundation
import UIKit

class ReceiptImageGenerator {
    
    func generateImage(for receipt: DigitalReceipt, style: ReceiptImageStyle = .modern) async throws -> UIImage {
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let image = try self.createReceiptImage(for: receipt, style: style)
                    continuation.resume(returning: image)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    private func createReceiptImage(for receipt: DigitalReceipt, style: ReceiptImageStyle) throws -> UIImage {
        let size = CGSize(width: 400, height: 600) // Standard receipt size
        let renderer = UIGraphicsImageRenderer(size: size)
        
        let image = renderer.image { context in
            let cgContext = context.cgContext
            
            // Set background
            cgContext.setFillColor(style.backgroundColor.cgColor)
            cgContext.fill(CGRect(origin: .zero, size: size))
            
            // Draw receipt content
            drawReceiptContent(receipt: receipt, in: cgContext, size: size, style: style)
        }
        
        return image
    }
    
    private func drawReceiptContent(receipt: DigitalReceipt, in context: CGContext, size: CGSize, style: ReceiptImageStyle) {
        let margin: CGFloat = 20
        let contentWidth = size.width - (margin * 2)
        var currentY: CGFloat = margin
        
        // Set up text attributes
        let titleFont = UIFont.boldSystemFont(ofSize: 20)
        let headerFont = UIFont.boldSystemFont(ofSize: 14)
        let bodyFont = UIFont.systemFont(ofSize: 12)
        let smallFont = UIFont.systemFont(ofSize: 10)
        
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: titleFont,
            .foregroundColor: style.textColor
        ]
        
        let headerAttributes: [NSAttributedString.Key: Any] = [
            .font: headerFont,
            .foregroundColor: style.textColor
        ]
        
        let bodyAttributes: [NSAttributedString.Key: Any] = [
            .font: bodyFont,
            .foregroundColor: style.textColor
        ]
        
        let smallAttributes: [NSAttributedString.Key: Any] = [
            .font: smallFont,
            .foregroundColor: style.secondaryTextColor
        ]
        
        // Draw header
        currentY = drawHeader(receipt: receipt, y: currentY, width: contentWidth, attributes: titleAttributes, style: style, context: context)
        currentY += 15
        
        // Draw merchant information
        currentY = drawMerchantInfo(receipt: receipt, y: currentY, width: contentWidth, attributes: bodyAttributes, context: context)
        currentY += 15
        
        // Draw receipt details
        currentY = drawReceiptDetails(receipt: receipt, y: currentY, width: contentWidth, attributes: bodyAttributes, context: context)
        currentY += 15
        
        // Draw items
        currentY = drawItems(receipt: receipt, y: currentY, width: contentWidth, attributes: bodyAttributes, style: style, context: context)
        currentY += 15
        
        // Draw totals
        currentY = drawTotals(receipt: receipt, y: currentY, width: contentWidth, attributes: bodyAttributes, style: style, context: context)
        currentY += 15
        
        // Draw footer
        currentY = drawFooter(receipt: receipt, y: currentY, width: contentWidth, attributes: smallAttributes, context: context)
    }
    
    private func drawHeader(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], style: ReceiptImageStyle, context: CGContext) -> CGFloat {
        let title = "DIGITAL RECEIPT"
        let titleSize = title.size(withAttributes: attributes)
        let titleX = (width - titleSize.width) / 2
        
        title.draw(at: CGPoint(x: titleX, y: y), withAttributes: attributes)
        
        let receiptNumber = "Receipt #: \(receipt.receiptNumber)"
        let numberAttributes = attributes.merging([.font: UIFont.systemFont(ofSize: 14)]) { _, new in new }
        let numberSize = receiptNumber.size(withAttributes: numberAttributes)
        let numberX = (width - numberSize.width) / 2
        
        receiptNumber.draw(at: CGPoint(x: numberX, y: y + titleSize.height + 8), withAttributes: numberAttributes)
        
        return y + titleSize.height + numberSize.height + 15
    }
    
    private func drawMerchantInfo(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        var currentY = y
        
        // Merchant name
        let merchantName = receipt.merchantName
        merchantName.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        currentY += 15
        
        // Merchant address
        if let address = receipt.merchantAddress, !address.isEmpty {
            address.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 15
        }
        
        // Merchant phone
        if let phone = receipt.merchantPhone, !phone.isEmpty {
            let phoneText = "Phone: \(phone)"
            phoneText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 15
        }
        
        return currentY
    }
    
    private func drawReceiptDetails(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        var currentY = y
        
        // Transaction date
        let dateText = "Date: \(receipt.formattedTransactionDate)"
        dateText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        currentY += 15
        
        // Payment method
        let paymentText = "Payment: \(receipt.paymentMethodEnum.displayName)"
        paymentText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        currentY += 15
        
        return currentY
    }
    
    private func drawItems(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], style: ReceiptImageStyle, context: CGContext) -> CGFloat {
        var currentY = y
        
        // Items header
        let itemsHeader = "ITEMS"
        let headerAttributes = attributes.merging([.font: UIFont.boldSystemFont(ofSize: 14)]) { _, new in new }
        itemsHeader.draw(at: CGPoint(x: 0, y: currentY), withAttributes: headerAttributes)
        currentY += 20
        
        // Draw line separator
        context.setStrokeColor(style.separatorColor.cgColor)
        context.setLineWidth(1.0)
        context.move(to: CGPoint(x: 0, y: currentY))
        context.addLine(to: CGPoint(x: width, y: currentY))
        context.strokePath()
        currentY += 8
        
        // Draw items (limit to first 5 items for image)
        let itemsToShow = Array(receipt.receiptItems.prefix(5))
        for item in itemsToShow {
            currentY = drawItem(item: item, y: currentY, width: width, attributes: attributes, context: context)
            currentY += 8
        }
        
        // Show "..." if there are more items
        if receipt.receiptItems.count > 5 {
            let moreText = "... and \(receipt.receiptItems.count - 5) more items"
            moreText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            currentY += 15
        }
        
        // Draw line separator
        context.setStrokeColor(style.separatorColor.cgColor)
        context.setLineWidth(1.0)
        context.move(to: CGPoint(x: 0, y: currentY))
        context.addLine(to: CGPoint(x: width, y: currentY))
        context.strokePath()
        currentY += 8
        
        return currentY
    }
    
    private func drawItem(item: ReceiptItem, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        var currentY = y
        
        // Item name and price
        let itemName = item.name
        let priceText = item.formattedTotalPrice
        
        let nameSize = itemName.size(withAttributes: attributes)
        let priceSize = priceText.size(withAttributes: attributes)
        
        // Truncate name if too long
        let maxNameWidth = width - priceSize.width - 10
        let displayName = nameSize.width > maxNameWidth ? 
            String(itemName.prefix(Int(maxNameWidth / 8))) + "..." : itemName
        
        displayName.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        priceText.draw(at: CGPoint(x: width - priceSize.width, y: currentY), withAttributes: attributes)
        currentY += 15
        
        // Quantity
        let quantityText = "Qty: \(item.formattedQuantity)"
        quantityText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        currentY += 12
        
        return currentY
    }
    
    private func drawTotals(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], style: ReceiptImageStyle, context: CGContext) -> CGFloat {
        var currentY = y
        
        // Subtotal
        let subtotalText = "Subtotal:"
        let subtotalAmount = receipt.formattedSubtotal
        
        let subtotalSize = subtotalText.size(withAttributes: attributes)
        let amountSize = subtotalAmount.size(withAttributes: attributes)
        
        subtotalText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
        subtotalAmount.draw(at: CGPoint(x: width - amountSize.width, y: currentY), withAttributes: attributes)
        currentY += 15
        
        // Tax
        if receipt.taxAmount > 0 {
            let taxText = "Tax (\(Int(receipt.taxRate * 100))%):"
            let taxAmount = receipt.formattedTaxAmount
            
            let taxSize = taxText.size(withAttributes: attributes)
            let taxAmountSize = taxAmount.size(withAttributes: attributes)
            
            taxText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: attributes)
            taxAmount.draw(at: CGPoint(x: width - taxAmountSize.width, y: currentY), withAttributes: attributes)
            currentY += 15
        }
        
        // Total
        let totalAttributes = attributes.merging([.font: UIFont.boldSystemFont(ofSize: 14)]) { _, new in new }
        let totalText = "TOTAL:"
        let totalAmount = receipt.formattedTotalAmount
        
        let totalSize = totalText.size(withAttributes: totalAttributes)
        let totalAmountSize = totalAmount.size(withAttributes: totalAttributes)
        
        totalText.draw(at: CGPoint(x: 0, y: currentY), withAttributes: totalAttributes)
        totalAmount.draw(at: CGPoint(x: width - totalAmountSize.width, y: currentY), withAttributes: totalAttributes)
        currentY += 20
        
        return currentY
    }
    
    private func drawFooter(receipt: DigitalReceipt, y: CGFloat, width: CGFloat, attributes: [NSAttributedString.Key: Any], context: CGContext) -> CGFloat {
        var currentY = y
        
        // Thank you message
        let thankYouText = "Thank you for your business!"
        let thankYouSize = thankYouText.size(withAttributes: attributes)
        let thankYouX = (width - thankYouSize.width) / 2
        
        thankYouText.draw(at: CGPoint(x: thankYouX, y: currentY), withAttributes: attributes)
        currentY += 20
        
        // Buffr branding
        let brandingText = "Buffr Payment Companion"
        let brandingSize = brandingText.size(withAttributes: attributes)
        let brandingX = (width - brandingSize.width) / 2
        
        brandingText.draw(at: CGPoint(x: brandingX, y: currentY), withAttributes: attributes)
        
        return currentY + 20
    }
}

// MARK: - Supporting Types

enum ReceiptImageStyle {
    case modern
    case classic
    case minimal
    case colorful
    
    var backgroundColor: UIColor {
        switch self {
        case .modern:
            return UIColor.systemBackground
        case .classic:
            return UIColor.white
        case .minimal:
            return UIColor.systemGray6
        case .colorful:
            return UIColor.systemBlue.withAlphaComponent(0.1)
        }
    }
    
    var textColor: UIColor {
        switch self {
        case .modern:
            return UIColor.label
        case .classic:
            return UIColor.black
        case .minimal:
            return UIColor.systemGray
        case .colorful:
            return UIColor.systemBlue
        }
    }
    
    var secondaryTextColor: UIColor {
        switch self {
        case .modern:
            return UIColor.secondaryLabel
        case .classic:
            return UIColor.gray
        case .minimal:
            return UIColor.systemGray2
        case .colorful:
            return UIColor.systemBlue.withAlphaComponent(0.7)
        }
    }
    
    var separatorColor: UIColor {
        switch self {
        case .modern:
            return UIColor.separator
        case .classic:
            return UIColor.black
        case .minimal:
            return UIColor.systemGray3
        case .colorful:
            return UIColor.systemBlue.withAlphaComponent(0.3)
        }
    }
}
