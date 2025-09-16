//
//  QRCode.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Data model for QR code generation and management
//

import Foundation
import UIKit

struct QRCode: Identifiable, Codable, Hashable {
    let id: String
    let type: QRCodeType
    let data: String
    let title: String
    let description: String?
    let amount: Double?
    let recipient: String?
    let message: String?
    let createdAt: Date
    var isActive: Bool
    var expiresAt: Date?
    var scanCount: Int
    var lastScannedAt: Date?
    
    init(
        id: String = UUID().uuidString,
        type: QRCodeType,
        data: String,
        title: String,
        description: String? = nil,
        amount: Double? = nil,
        recipient: String? = nil,
        message: String? = nil,
        createdAt: Date = Date(),
        isActive: Bool = true,
        expiresAt: Date? = nil,
        scanCount: Int = 0,
        lastScannedAt: Date? = nil
    ) {
        self.id = id
        self.type = type
        self.data = data
        self.title = title
        self.description = description
        self.amount = amount
        self.recipient = recipient
        self.message = message
        self.createdAt = createdAt
        self.isActive = isActive
        self.expiresAt = expiresAt
        self.scanCount = scanCount
        self.lastScannedAt = lastScannedAt
    }
}

enum QRCodeType: String, CaseIterable, Codable {
    case payment = "Payment"
    case receive = "Receive"
    case profile = "Profile"
    case business = "Business"
    case event = "Event"
    case wifi = "WiFi"
    case url = "URL"
    case text = "Text"
    case contact = "Contact"
    case location = "Location"
    
    var icon: String {
        switch self {
        case .payment:
            return "creditcard.fill"
        case .receive:
            return "arrow.down.circle.fill"
        case .profile:
            return "person.circle.fill"
        case .business:
            return "building.2.fill"
        case .event:
            return "calendar.circle.fill"
        case .wifi:
            return "wifi.circle.fill"
        case .url:
            return "link.circle.fill"
        case .text:
            return "text.circle.fill"
        case .contact:
            return "person.2.circle.fill"
        case .location:
            return "location.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .payment:
            return "green"
        case .receive:
            return "blue"
        case .profile:
            return "purple"
        case .business:
            return "orange"
        case .event:
            return "red"
        case .wifi:
            return "cyan"
        case .url:
            return "indigo"
        case .text:
            return "gray"
        case .contact:
            return "pink"
        case .location:
            return "yellow"
        }
    }
}

struct QRCodeTemplate: Identifiable, Codable {
    let id: String
    let name: String
    let type: QRCodeType
    let template: String
    let description: String
    let isDefault: Bool
    let createdAt: Date
    
    init(
        id: String = UUID().uuidString,
        name: String,
        type: QRCodeType,
        template: String,
        description: String,
        isDefault: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.template = template
        self.description = description
        self.isDefault = isDefault
        self.createdAt = createdAt
    }
}

struct QRCodeScan: Identifiable, Codable {
    let id: String
    let qrCodeId: String
    let scannedBy: String
    let scannedAt: Date
    let location: Location?
    let deviceInfo: String
    let success: Bool
    let errorMessage: String?
    
    init(
        id: String = UUID().uuidString,
        qrCodeId: String,
        scannedBy: String,
        scannedAt: Date = Date(),
        location: Location? = nil,
        deviceInfo: String,
        success: Bool,
        errorMessage: String? = nil
    ) {
        self.id = id
        self.qrCodeId = qrCodeId
        self.scannedBy = scannedBy
        self.scannedAt = scannedAt
        self.location = location
        self.deviceInfo = deviceInfo
        self.success = success
        self.errorMessage = errorMessage
    }
}

struct Location: Codable {
    let latitude: Double
    let longitude: Double
    let address: String?
    let city: String?
    let country: String?
    
    init(
        latitude: Double,
        longitude: Double,
        address: String? = nil,
        city: String? = nil,
        country: String? = nil
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.city = city
        self.country = country
    }
}

// MARK: - QR Code Generation

struct QRCodeGenerator {
    static func generateQRCode(from string: String, size: CGSize = CGSize(width: 200, height: 200)) -> UIImage? {
        let data = string.data(using: String.Encoding.ascii)
        
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        filter.setValue(data, forKey: "inputMessage")
        
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        guard let output = filter.outputImage?.transformed(by: transform) else { return nil }
        
        let context = CIContext()
        guard let cgImage = context.createCGImage(output, from: output.extent) else { return nil }
        
        return UIImage(cgImage: cgImage)
    }
    
    static func generatePaymentQRCode(
        amount: Double,
        recipient: String,
        message: String? = nil
    ) -> String {
        var components = URLComponents()
        components.scheme = "buffr"
        components.host = "payment"
        
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "amount", value: String(amount)),
            URLQueryItem(name: "recipient", value: recipient)
        ]
        
        if let message = message {
            queryItems.append(URLQueryItem(name: "message", value: message))
        }
        
        components.queryItems = queryItems
        return components.url?.absoluteString ?? ""
    }
    
    static func generateReceiveQRCode(
        amount: Double? = nil,
        message: String? = nil
    ) -> String {
        var components = URLComponents()
        components.scheme = "buffr"
        components.host = "receive"
        
        var queryItems: [URLQueryItem] = []
        
        if let amount = amount {
            queryItems.append(URLQueryItem(name: "amount", value: String(amount)))
        }
        
        if let message = message {
            queryItems.append(URLQueryItem(name: "message", value: message))
        }
        
        components.queryItems = queryItems
        return components.url?.absoluteString ?? ""
    }
    
    static func generateProfileQRCode(userId: String) -> String {
        var components = URLComponents()
        components.scheme = "buffr"
        components.host = "profile"
        components.queryItems = [URLQueryItem(name: "id", value: userId)]
        
        return components.url?.absoluteString ?? ""
    }
}

// MARK: - QR Code Validation

struct QRCodeValidator {
    static func validateQRCode(_ data: String) -> QRCodeValidationResult {
        guard let url = URL(string: data) else {
            return .invalid("Invalid URL format")
        }
        
        guard let components = URLComponents(url: url, resolvingAgainstBasePath: false) else {
            return .invalid("Invalid URL components")
        }
        
        switch components.scheme {
        case "buffr":
            return validateBuffrQRCode(components)
        case "upi":
            return validateUPIQRCode(components)
        case "tel":
            return .valid(.contact, data)
        case "mailto":
            return .valid(.contact, data)
        case "http", "https":
            return .valid(.url, data)
        default:
            return .valid(.text, data)
        }
    }
    
    private static func validateBuffrQRCode(_ components: URLComponents) -> QRCodeValidationResult {
        guard let host = components.host else {
            return .invalid("Missing host in Buffr QR code")
        }
        
        switch host {
        case "payment":
            return validatePaymentQRCode(components)
        case "receive":
            return validateReceiveQRCode(components)
        case "profile":
            return validateProfileQRCode(components)
        default:
            return .invalid("Unknown Buffr QR code type")
        }
    }
    
    private static func validatePaymentQRCode(_ components: URLComponents) -> QRCodeValidationResult {
        guard let queryItems = components.queryItems else {
            return .invalid("Missing query parameters")
        }
        
        let amount = queryItems.first { $0.name == "amount" }?.value
        let recipient = queryItems.first { $0.name == "recipient" }?.value
        
        guard let amountString = amount, let _ = Double(amountString) else {
            return .invalid("Invalid or missing amount")
        }
        
        guard let recipient = recipient, !recipient.isEmpty else {
            return .invalid("Invalid or missing recipient")
        }
        
        return .valid(.payment, components.url?.absoluteString ?? "")
    }
    
    private static func validateReceiveQRCode(_ components: URLComponents) -> QRCodeValidationResult {
        return .valid(.receive, components.url?.absoluteString ?? "")
    }
    
    private static func validateProfileQRCode(_ components: URLComponents) -> QRCodeValidationResult {
        guard let queryItems = components.queryItems,
              let userId = queryItems.first(where: { $0.name == "id" })?.value,
              !userId.isEmpty else {
            return .invalid("Invalid or missing user ID")
        }
        
        return .valid(.profile, components.url?.absoluteString ?? "")
    }
    
    private static func validateUPIQRCode(_ components: URLComponents) -> QRCodeValidationResult {
        guard let queryItems = components.queryItems,
              let pa = queryItems.first(where: { $0.name == "pa" })?.value,
              !pa.isEmpty else {
            return .invalid("Invalid UPI QR code")
        }
        
        return .valid(.payment, components.url?.absoluteString ?? "")
    }
}

enum QRCodeValidationResult {
    case valid(QRCodeType, String)
    case invalid(String)
    
    var isValid: Bool {
        switch self {
        case .valid:
            return true
        case .invalid:
            return false
        }
    }
    
    var errorMessage: String? {
        switch self {
        case .valid:
            return nil
        case .invalid(let message):
            return message
        }
    }
}
