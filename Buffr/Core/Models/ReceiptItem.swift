/**
 * Receipt Item Core Data Model
 * Represents individual items on a digital receipt
 */

import Foundation
import CoreData

@objc(ReceiptItem)
public class ReceiptItem: NSManagedObject {
    
}

extension ReceiptItem {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ReceiptItem> {
        return NSFetchRequest<ReceiptItem>(entityName: "ReceiptItem")
    }
    
    // MARK: - Core Properties
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var description: String?
    @NSManaged public var sku: String?
    @NSManaged public var barcode: String?
    @NSManaged public var category: String?
    @NSManaged public var brand: String?
    @NSManaged public var unitPrice: Double
    @NSManaged public var quantity: Double
    @NSManaged public var unit: String // "piece", "kg", "liter", "meter", etc.
    @NSManaged public var totalPrice: Double
    @NSManaged public var discountAmount: Double
    @NSManaged public var discountPercentage: Double
    @NSManaged public var taxAmount: Double
    @NSManaged public var taxRate: Double
    @NSManaged public var isTaxable: Bool
    @NSManaged public var isDiscounted: Bool
    
    // MARK: - Product Information
    @NSManaged public var productId: String?
    @NSManaged public var variantId: String?
    @NSManaged public var weight: Double
    @NSManaged public var dimensions: String? // "length x width x height"
    @NSManaged public var color: String?
    @NSManaged public var size: String?
    @NSManaged public var material: String?
    
    // MARK: - Warranty and Return Information
    @NSManaged public var warrantyPeriod: String?
    @NSManaged public var returnPolicy: String?
    @NSManaged public var isReturnable: Bool
    @NSManaged public var returnDeadline: Date?
    
    // MARK: - Timestamps
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
    
    // MARK: - Relationships
    @NSManaged public var receipt: DigitalReceipt?
}

// MARK: - Convenience Methods
extension ReceiptItem {
    
    /// Returns formatted unit price
    public var formattedUnitPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = receipt?.currency ?? "NAD"
        return formatter.string(from: NSNumber(value: unitPrice)) ?? "N$\(String(format: "%.2f", unitPrice))"
    }
    
    /// Returns formatted total price
    public var formattedTotalPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = receipt?.currency ?? "NAD"
        return formatter.string(from: NSNumber(value: totalPrice)) ?? "N$\(String(format: "%.2f", totalPrice))"
    }
    
    /// Returns formatted discount amount
    public var formattedDiscountAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = receipt?.currency ?? "NAD"
        return formatter.string(from: NSNumber(value: discountAmount)) ?? "N$\(String(format: "%.2f", discountAmount))"
    }
    
    /// Returns formatted tax amount
    public var formattedTaxAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = receipt?.currency ?? "NAD"
        return formatter.string(from: NSNumber(value: taxAmount)) ?? "N$\(String(format: "%.2f", taxAmount))"
    }
    
    /// Returns formatted quantity with unit
    public var formattedQuantity: String {
        if quantity == floor(quantity) {
            return "\(Int(quantity)) \(unit)"
        } else {
            return "\(String(format: "%.2f", quantity)) \(unit)"
        }
    }
    
    /// Returns the unit as a display string
    public var unitDisplayName: String {
        switch unit.lowercased() {
        case "piece", "pcs":
            return "piece"
        case "kg", "kilogram":
            return "kg"
        case "liter", "l":
            return "L"
        case "meter", "m":
            return "m"
        case "gram", "g":
            return "g"
        case "hour", "hr":
            return "hour"
        case "day":
            return "day"
        case "month":
            return "month"
        case "year":
            return "year"
        default:
            return unit
        }
    }
    
    /// Returns the category as a display string
    public var categoryDisplayName: String {
        switch category?.lowercased() {
        case "food", "groceries":
            return "Food & Groceries"
        case "clothing", "apparel":
            return "Clothing"
        case "electronics":
            return "Electronics"
        case "health", "medical":
            return "Health & Medical"
        case "transport", "transportation":
            return "Transportation"
        case "entertainment":
            return "Entertainment"
        case "utilities":
            return "Utilities"
        case "education":
            return "Education"
        case "services":
            return "Services"
        default:
            return category ?? "Other"
        }
    }
    
    /// Returns the category icon
    public var categoryIcon: String {
        switch category?.lowercased() {
        case "food", "groceries":
            return "cart.fill"
        case "clothing", "apparel":
            return "tshirt.fill"
        case "electronics":
            return "laptopcomputer"
        case "health", "medical":
            return "cross.case.fill"
        case "transport", "transportation":
            return "car.fill"
        case "entertainment":
            return "tv.fill"
        case "utilities":
            return "bolt.fill"
        case "education":
            return "book.fill"
        case "services":
            return "wrench.and.screwdriver.fill"
        default:
            return "tag.fill"
        }
    }
    
    /// Calculates the price before discount
    public var priceBeforeDiscount: Double {
        return totalPrice + discountAmount
    }
    
    /// Returns formatted price before discount
    public var formattedPriceBeforeDiscount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = receipt?.currency ?? "NAD"
        return formatter.string(from: NSNumber(value: priceBeforeDiscount)) ?? "N$\(String(format: "%.2f", priceBeforeDiscount))"
    }
    
    /// Checks if the item is on sale
    public var isOnSale: Bool {
        return discountAmount > 0 || discountPercentage > 0
    }
    
    /// Returns the effective discount percentage
    public var effectiveDiscountPercentage: Double {
        if discountPercentage > 0 {
            return discountPercentage
        } else if discountAmount > 0 && priceBeforeDiscount > 0 {
            return (discountAmount / priceBeforeDiscount) * 100
        }
        return 0
    }
    
    /// Returns formatted discount percentage
    public var formattedDiscountPercentage: String {
        return "\(String(format: "%.1f", effectiveDiscountPercentage))%"
    }
    
    /// Checks if the item can be returned
    public var canBeReturned: Bool {
        guard let returnDeadline = returnDeadline else {
            return isReturnable
        }
        return isReturnable && Date() <= returnDeadline
    }
    
    /// Returns formatted return deadline
    public var formattedReturnDeadline: String? {
        guard let returnDeadline = returnDeadline else { return nil }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: returnDeadline)
    }
    
    /// Returns formatted warranty period
    public var formattedWarrantyPeriod: String? {
        return warrantyPeriod
    }
    
    /// Returns the item summary for display
    public var itemSummary: String {
        var summary = name
        if let description = description, !description.isEmpty {
            summary += " - \(description)"
        }
        return summary
    }
    
    /// Returns the item details for display
    public var itemDetails: String {
        var details: [String] = []
        
        if let brand = brand, !brand.isEmpty {
            details.append("Brand: \(brand)")
        }
        
        if let sku = sku, !sku.isEmpty {
            details.append("SKU: \(sku)")
        }
        
        if let color = color, !color.isEmpty {
            details.append("Color: \(color)")
        }
        
        if let size = size, !size.isEmpty {
            details.append("Size: \(size)")
        }
        
        if let material = material, !material.isEmpty {
            details.append("Material: \(material)")
        }
        
        return details.joined(separator: " • ")
    }
}

// MARK: - Supporting Types
public enum ItemUnit: String, CaseIterable, Codable {
    case piece = "piece"
    case kilogram = "kg"
    case gram = "g"
    case liter = "L"
    case milliliter = "mL"
    case meter = "m"
    case centimeter = "cm"
    case hour = "hour"
    case day = "day"
    case month = "month"
    case year = "year"
    case service = "service"
    
    public var displayName: String {
        switch self {
        case .piece:
            return "Piece"
        case .kilogram:
            return "Kilogram"
        case .gram:
            return "Gram"
        case .liter:
            return "Liter"
        case .milliliter:
            return "Milliliter"
        case .meter:
            return "Meter"
        case .centimeter:
            return "Centimeter"
        case .hour:
            return "Hour"
        case .day:
            return "Day"
        case .month:
            return "Month"
        case .year:
            return "Year"
        case .service:
            return "Service"
        }
    }
    
    public var abbreviation: String {
        return rawValue
    }
}

public enum ItemCategory: String, CaseIterable, Codable {
    case food = "food"
    case clothing = "clothing"
    case electronics = "electronics"
    case health = "health"
    case transport = "transport"
    case entertainment = "entertainment"
    case utilities = "utilities"
    case education = "education"
    case services = "services"
    case other = "other"
    
    public var displayName: String {
        switch self {
        case .food:
            return "Food & Groceries"
        case .clothing:
            return "Clothing"
        case .electronics:
            return "Electronics"
        case .health:
            return "Health & Medical"
        case .transport:
            return "Transportation"
        case .entertainment:
            return "Entertainment"
        case .utilities:
            return "Utilities"
        case .education:
            return "Education"
        case .services:
            return "Services"
        case .other:
            return "Other"
        }
    }
    
    public var icon: String {
        switch self {
        case .food:
            return "cart.fill"
        case .clothing:
            return "tshirt.fill"
        case .electronics:
            return "laptopcomputer"
        case .health:
            return "cross.case.fill"
        case .transport:
            return "car.fill"
        case .entertainment:
            return "tv.fill"
        case .utilities:
            return "bolt.fill"
        case .education:
            return "book.fill"
        case .services:
            return "wrench.and.screwdriver.fill"
        case .other:
            return "tag.fill"
        }
    }
}
