//
//  QRCodeService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Purpose: QR code generation and scanning service for payments and transactions
//  Location: Core/Services/QRCodeService.swift
//

import Foundation
import UIKit
import CoreImage
import AVFoundation

class QRCodeService: NSObject, ObservableObject {
    static let shared = QRCodeService()
    
    @Published var isScanning = false
    @Published var scannedCode: String?
    @Published var scanError: String?
    
    private var captureSession: AVCaptureSession?
    private var videoPreviewLayer: AVCaptureVideoPreviewLayer?
    private var metadataOutput: AVCaptureMetadataOutput?
    
    private override init() {
        super.init()
    }
    
    // MARK: - QR Code Generation
    
    /// Generate QR code image from string
    func generateQRCode(from string: String, size: CGSize = CGSize(width: 200, height: 200)) -> UIImage? {
        let data = string.data(using: String.Encoding.ascii)
        
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else {
            return nil
        }
        
        filter.setValue(data, forKey: "inputMessage")
        let transform = CGAffineTransform(scaleX: 10, y: 10)
        
        guard let output = filter.outputImage?.transformed(by: transform) else {
            return nil
        }
        
        let context = CIContext()
        guard let cgImage = context.createCGImage(output, from: output.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
    
    /// Generate payment QR code for user
    func generatePaymentQRCode(for user: User, amount: Double? = nil) -> UIImage? {
        let qrData = PaymentQRData(
            userId: user.id,
            username: user.username,
            amount: amount,
            timestamp: Date()
        )
        
        let jsonString = encodePaymentQRData(qrData)
        return generateQRCode(from: jsonString)
    }
    
    /// Generate bill payment QR code
    func generateBillPaymentQRCode(billType: String, accountNumber: String, amount: Double) -> UIImage? {
        let qrData = BillPaymentQRData(
            billType: billType,
            accountNumber: accountNumber,
            amount: amount,
            timestamp: Date()
        )
        
        let jsonString = encodeBillPaymentQRData(qrData)
        return generateQRCode(from: jsonString)
    }
    
    // MARK: - QR Code Scanning
    
    /// Start QR code scanning session
    func startScanning() -> AVCaptureSession? {
        guard let captureDevice = AVCaptureDevice.default(for: .video) else {
            scanError = "Camera not available"
            return nil
        }
        
        do {
            let input = try AVCaptureDeviceInput(device: captureDevice)
            captureSession = AVCaptureSession()
            captureSession?.addInput(input)
            
            metadataOutput = AVCaptureMetadataOutput()
            captureSession?.addOutput(metadataOutput!)
            
            metadataOutput?.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput?.metadataObjectTypes = [.qr]
            
            isScanning = true
            scanError = nil
            
            return captureSession
        } catch {
            scanError = "Failed to initialize camera: \(error.localizedDescription)"
            return nil
        }
    }
    
    /// Stop QR code scanning session
    func stopScanning() {
        captureSession?.stopRunning()
        captureSession = nil
        videoPreviewLayer = nil
        metadataOutput = nil
        isScanning = false
    }
    
    /// Process scanned QR code
    func processScannedCode(_ code: String) -> QRCodeResult {
        // Try to decode as payment QR
        if let paymentData = decodePaymentQRData(code) {
            return .payment(paymentData)
        }
        
        // Try to decode as bill payment QR
        if let billData = decodeBillPaymentQRData(code) {
            return .billPayment(billData)
        }
        
        // Try to decode as generic payment
        if let genericData = decodeGenericPaymentQR(code) {
            return .genericPayment(genericData)
        }
        
        // Return as raw string
        return .raw(code)
    }
    
    // MARK: - QR Code Validation
    
    /// Validate QR code format
    func validateQRCode(_ code: String) -> Bool {
        // Check if it's a valid JSON structure
        if let _ = try? JSONSerialization.jsonObject(with: code.data(using: .utf8) ?? Data()) {
            return true
        }
        
        // Check if it's a valid URL
        if let _ = URL(string: code) {
            return true
        }
        
        // Check if it's a valid phone number or email
        if isValidPhoneNumber(code) || isValidEmail(code) {
            return true
        }
        
        return false
    }
    
    // MARK: - Private Methods
    
    private func encodePaymentQRData(_ data: PaymentQRData) -> String {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        do {
            let jsonData = try encoder.encode(data)
            return String(data: jsonData, encoding: .utf8) ?? ""
        } catch {
            return ""
        }
    }
    
    private func encodeBillPaymentQRData(_ data: BillPaymentQRData) -> String {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        do {
            let jsonData = try encoder.encode(data)
            return String(data: jsonData, encoding: .utf8) ?? ""
        } catch {
            return ""
        }
    }
    
    private func decodePaymentQRData(_ jsonString: String) -> PaymentQRData? {
        guard let data = jsonString.data(using: .utf8) else { return nil }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            return try decoder.decode(PaymentQRData.self, from: data)
        } catch {
            return nil
        }
    }
    
    private func decodeBillPaymentQRData(_ jsonString: String) -> BillPaymentQRData? {
        guard let data = jsonString.data(using: .utf8) else { return nil }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            return try decoder.decode(BillPaymentQRData.self, from: data)
        } catch {
            return nil
        }
    }
    
    private func decodeGenericPaymentQR(_ code: String) -> GenericPaymentData? {
        // Parse common payment QR formats
        if code.hasPrefix("upi://") {
            return parseUPIQR(code)
        } else if code.hasPrefix("https://") && code.contains("payment") {
            return parseWebPaymentQR(code)
        }
        
        return nil
    }
    
    private func parseUPIQR(_ upiString: String) -> GenericPaymentData? {
        // Parse UPI QR code format
        let components = upiString.components(separatedBy: "&")
        var data = GenericPaymentData()
        
        for component in components {
            let keyValue = component.components(separatedBy: "=")
            if keyValue.count == 2 {
                let key = keyValue[0]
                let value = keyValue[1]
                
                switch key {
                case "pa":
                    data.recipient = value
                case "pn":
                    data.recipientName = value
                case "am":
                    data.amount = Double(value)
                case "cu":
                    data.currency = value
                default:
                    break
                }
            }
        }
        
        return data.recipient != nil ? data : nil
    }
    
    private func parseWebPaymentQR(_ urlString: String) -> GenericPaymentData? {
        guard let url = URL(string: urlString),
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }
        
        var data = GenericPaymentData()
        data.url = urlString
        
        // Extract payment information from URL parameters
        if let queryItems = components.queryItems {
            for item in queryItems {
                switch item.name {
                case "amount":
                    data.amount = Double(item.value ?? "")
                case "recipient":
                    data.recipient = item.value
                case "currency":
                    data.currency = item.value ?? "NAD"
                default:
                    break
                }
            }
        }
        
        return data
    }
    
    private func isValidPhoneNumber(_ phone: String) -> Bool {
        let phoneRegex = "^[+]?[0-9]{10,15}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: phone)
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate

extension QRCodeService: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            
            scannedCode = stringValue
            stopScanning()
        }
    }
}

// MARK: - Data Models

struct PaymentQRData: Codable {
    let userId: String
    let username: String
    let amount: Double?
    let timestamp: Date
    let type: String = "payment"
}

struct BillPaymentQRData: Codable {
    let billType: String
    let accountNumber: String
    let amount: Double
    let timestamp: Date
    let type: String = "bill_payment"
}

struct GenericPaymentData {
    var recipient: String?
    var recipientName: String?
    var amount: Double?
    var currency: String?
    var url: String?
    var type: String = "generic"
}

enum QRCodeResult {
    case payment(PaymentQRData)
    case billPayment(BillPaymentQRData)
    case genericPayment(GenericPaymentData)
    case raw(String)
    
    var isValid: Bool {
        switch self {
        case .payment, .billPayment, .genericPayment:
            return true
        case .raw(let code):
            return QRCodeService.shared.validateQRCode(code)
        }
    }
    
    var displayText: String {
        switch self {
        case .payment(let data):
            return "Payment to \(data.username)"
        case .billPayment(let data):
            return "\(data.billType) bill payment"
        case .genericPayment(let data):
            return data.recipientName ?? data.recipient ?? "Payment"
        case .raw(let code):
            return code
        }
    }
}

// MARK: - User Model Extension

extension User {
    var qrCodeImage: UIImage? {
        return QRCodeService.shared.generatePaymentQRCode(for: self)
    }
}
