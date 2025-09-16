/**
 * Receipt Attachment Core Data Model
 * Represents attachments (images, documents) associated with digital receipts
 */

import Foundation
import CoreData
import UIKit

@objc(ReceiptAttachment)
public class ReceiptAttachment: NSManagedObject {
    
}

extension ReceiptAttachment {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<ReceiptAttachment> {
        return NSFetchRequest<ReceiptAttachment>(entityName: "ReceiptAttachment")
    }
    
    // MARK: - Core Properties
    @NSManaged public var id: UUID
    @NSManaged public var fileName: String
    @NSManaged public var originalFileName: String
    @NSManaged public var fileExtension: String
    @NSManaged public var mimeType: String
    @NSManaged public var fileSize: Int64
    @NSManaged public var fileData: Data?
    @NSManaged public var fileURL: String? // For cloud storage
    @NSManaged public var thumbnailData: Data?
    @NSManaged public var thumbnailURL: String?
    
    // MARK: - Attachment Metadata
    @NSManaged public var attachmentType: String // "image", "document", "pdf", "receipt_scan"
    @NSManaged public var description: String?
    @NSManaged public var tags: String? // Comma-separated tags
    @NSManaged public var isProcessed: Bool
    @NSManaged public var processingStatus: String // "pending", "processing", "completed", "failed"
    @NSManaged public var processingError: String?
    
    // MARK: - Image Specific Properties
    @NSManaged public var imageWidth: Int32
    @NSManaged public var imageHeight: Int32
    @NSManaged public var imageOrientation: Int32
    @NSManaged public var imageFormat: String? // "JPEG", "PNG", "HEIC", etc.
    @NSManaged public var imageQuality: Double
    @NSManaged public var imageCompressionRatio: Double
    
    // MARK: - Document Specific Properties
    @NSManaged public var documentType: String? // "invoice", "warranty", "manual", "receipt"
    @NSManaged public var documentVersion: String?
    @NSManaged public var documentLanguage: String?
    @NSManaged public var pageCount: Int32
    @NSManaged public var isScanned: Bool
    @NSManaged public var scanQuality: String? // "low", "medium", "high"
    
    // MARK: - OCR and Text Extraction
    @NSManaged public var extractedText: String?
    @NSManaged public var ocrConfidence: Double
    @NSManaged public var ocrLanguage: String?
    @NSManaged public var isTextExtracted: Bool
    @NSManaged public var textExtractionDate: Date?
    
    // MARK: - Security and Access
    @NSManaged public var isEncrypted: Bool
    @NSManaged public var encryptionKey: String?
    @NSManaged public var accessLevel: String // "public", "private", "restricted"
    @NSManaged public var isShared: Bool
    @NSManaged public var shareCount: Int32
    @NSManaged public var lastSharedAt: Date?
    
    // MARK: - Timestamps
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
    @NSManaged public var expiresAt: Date?
    
    // MARK: - Relationships
    @NSManaged public var receipt: DigitalReceipt?
}

// MARK: - Convenience Methods
extension ReceiptAttachment {
    
    /// Returns the full file name with extension
    public var fullFileName: String {
        return "\(fileName).\(fileExtension)"
    }
    
    /// Returns the original full file name
    public var originalFullFileName: String {
        return originalFileName
    }
    
    /// Returns formatted file size
    public var formattedFileSize: String {
        return ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
    }
    
    /// Returns the attachment type as an enum
    public var attachmentTypeEnum: AttachmentType {
        return AttachmentType(rawValue: attachmentType) ?? .image
    }
    
    /// Returns the document type as an enum
    public var documentTypeEnum: DocumentType? {
        guard let documentType = documentType else { return nil }
        return DocumentType(rawValue: documentType)
    }
    
    /// Returns the access level as an enum
    public var accessLevelEnum: AccessLevel {
        return AccessLevel(rawValue: accessLevel) ?? .private
    }
    
    /// Returns the processing status as an enum
    public var processingStatusEnum: ProcessingStatus {
        return ProcessingStatus(rawValue: processingStatus) ?? .pending
    }
    
    /// Returns the scan quality as an enum
    public var scanQualityEnum: ScanQuality? {
        guard let scanQuality = scanQuality else { return nil }
        return ScanQuality(rawValue: scanQuality)
    }
    
    /// Returns the image format as an enum
    public var imageFormatEnum: ImageFormat? {
        guard let imageFormat = imageFormat else { return nil }
        return ImageFormat(rawValue: imageFormat)
    }
    
    /// Returns the tags as an array
    public var tagsArray: [String] {
        return tags?.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) } ?? []
    }
    
    /// Sets the tags from an array
    public func setTagsArray(_ tags: [String]) {
        self.tags = tags.joined(separator: ", ")
    }
    
    /// Returns the image size as a string
    public var imageSizeString: String {
        return "\(imageWidth) × \(imageHeight)"
    }
    
    /// Returns the aspect ratio
    public var aspectRatio: Double {
        guard imageHeight > 0 else { return 1.0 }
        return Double(imageWidth) / Double(imageHeight)
    }
    
    /// Returns whether the image is landscape
    public var isLandscape: Bool {
        return imageWidth > imageHeight
    }
    
    /// Returns whether the image is portrait
    public var isPortrait: Bool {
        return imageHeight > imageWidth
    }
    
    /// Returns whether the image is square
    public var isSquare: Bool {
        return imageWidth == imageHeight
    }
    
    /// Returns the image orientation as UIImage.Orientation
    public var uiImageOrientation: UIImage.Orientation {
        return UIImage.Orientation(rawValue: Int(imageOrientation)) ?? .up
    }
    
    /// Returns formatted creation date
    public var formattedCreatedAt: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: createdAt)
    }
    
    /// Returns formatted file size with unit
    public var fileSizeWithUnit: String {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: fileSize)
    }
    
    /// Returns the file icon based on type
    public var fileIcon: String {
        switch attachmentTypeEnum {
        case .image:
            return "photo.fill"
        case .document:
            return "doc.fill"
        case .pdf:
            return "doc.richtext.fill"
        case .receiptScan:
            return "doc.text.viewfinder.fill"
        case .video:
            return "video.fill"
        case .audio:
            return "music.note"
        case .archive:
            return "archivebox.fill"
        case .other:
            return "doc.fill"
        }
    }
    
    /// Returns the file color based on type
    public var fileColor: String {
        switch attachmentTypeEnum {
        case .image:
            return "blue"
        case .document:
            return "orange"
        case .pdf:
            return "red"
        case .receiptScan:
            return "green"
        case .video:
            return "purple"
        case .audio:
            return "pink"
        case .archive:
            return "brown"
        case .other:
            return "gray"
        }
    }
    
    /// Checks if the attachment is expired
    public var isExpired: Bool {
        guard let expiresAt = expiresAt else { return false }
        return Date() > expiresAt
    }
    
    /// Checks if the attachment can be shared
    public var canBeShared: Bool {
        return accessLevelEnum != .restricted && !isExpired
    }
    
    /// Returns the OCR confidence as a percentage string
    public var formattedOCRConfidence: String {
        return "\(Int(ocrConfidence * 100))%"
    }
    
    /// Returns whether the attachment has been processed successfully
    public var isProcessedSuccessfully: Bool {
        return isProcessed && processingStatusEnum == .completed
    }
    
    /// Returns whether the attachment is currently being processed
    public var isProcessing: Bool {
        return processingStatusEnum == .processing
    }
    
    /// Returns whether the attachment processing failed
    public var hasProcessingFailed: Bool {
        return processingStatusEnum == .failed
    }
    
    /// Returns the extracted text preview (first 100 characters)
    public var extractedTextPreview: String? {
        guard let text = extractedText, !text.isEmpty else { return nil }
        if text.count <= 100 {
            return text
        } else {
            return String(text.prefix(100)) + "..."
        }
    }
    
    /// Returns whether the attachment has extracted text
    public var hasExtractedText: Bool {
        return isTextExtracted && !(extractedText?.isEmpty ?? true)
    }
    
    /// Returns the attachment summary for display
    public var attachmentSummary: String {
        var summary = originalFileName
        if let description = description, !description.isEmpty {
            summary += " - \(description)"
        }
        return summary
    }
    
    /// Returns the attachment details for display
    public var attachmentDetails: String {
        var details: [String] = []
        
        details.append("Size: \(formattedFileSize)")
        
        if attachmentTypeEnum == .image {
            details.append("Dimensions: \(imageSizeString)")
            if let format = imageFormat {
                details.append("Format: \(format)")
            }
        }
        
        if let documentType = documentType {
            details.append("Type: \(documentType)")
        }
        
        if pageCount > 0 {
            details.append("Pages: \(pageCount)")
        }
        
        if hasExtractedText {
            details.append("Text extracted")
        }
        
        return details.joined(separator: " • ")
    }
}

// MARK: - Supporting Enums
public enum AttachmentType: String, CaseIterable, Codable {
    case image = "image"
    case document = "document"
    case pdf = "pdf"
    case receiptScan = "receipt_scan"
    case video = "video"
    case audio = "audio"
    case archive = "archive"
    case other = "other"
    
    public var displayName: String {
        switch self {
        case .image:
            return "Image"
        case .document:
            return "Document"
        case .pdf:
            return "PDF"
        case .receiptScan:
            return "Receipt Scan"
        case .video:
            return "Video"
        case .audio:
            return "Audio"
        case .archive:
            return "Archive"
        case .other:
            return "Other"
        }
    }
    
    public var icon: String {
        switch self {
        case .image:
            return "photo.fill"
        case .document:
            return "doc.fill"
        case .pdf:
            return "doc.richtext.fill"
        case .receiptScan:
            return "doc.text.viewfinder.fill"
        case .video:
            return "video.fill"
        case .audio:
            return "music.note"
        case .archive:
            return "archivebox.fill"
        case .other:
            return "doc.fill"
        }
    }
    
    public var supportedMimeTypes: [String] {
        switch self {
        case .image:
            return ["image/jpeg", "image/png", "image/heic", "image/heif", "image/gif", "image/webp"]
        case .document:
            return ["application/msword", "application/vnd.openxmlformats-officedocument.wordprocessingml.document", "text/plain", "text/rtf"]
        case .pdf:
            return ["application/pdf"]
        case .receiptScan:
            return ["image/jpeg", "image/png", "image/heic", "image/heif", "application/pdf"]
        case .video:
            return ["video/mp4", "video/quicktime", "video/x-msvideo", "video/3gpp"]
        case .audio:
            return ["audio/mpeg", "audio/wav", "audio/aac", "audio/m4a"]
        case .archive:
            return ["application/zip", "application/x-rar-compressed", "application/x-7z-compressed"]
        case .other:
            return []
        }
    }
}

public enum DocumentType: String, CaseIterable, Codable {
    case invoice = "invoice"
    case warranty = "warranty"
    case manual = "manual"
    case receipt = "receipt"
    case contract = "contract"
    case certificate = "certificate"
    case license = "license"
    case permit = "permit"
    case other = "other"
    
    public var displayName: String {
        switch self {
        case .invoice:
            return "Invoice"
        case .warranty:
            return "Warranty"
        case .manual:
            return "Manual"
        case .receipt:
            return "Receipt"
        case .contract:
            return "Contract"
        case .certificate:
            return "Certificate"
        case .license:
            return "License"
        case .permit:
            return "Permit"
        case .other:
            return "Other"
        }
    }
    
    public var icon: String {
        switch self {
        case .invoice:
            return "doc.text.fill"
        case .warranty:
            return "shield.fill"
        case .manual:
            return "book.fill"
        case .receipt:
            return "receipt.fill"
        case .contract:
            return "signature"
        case .certificate:
            return "award.fill"
        case .license:
            return "checkmark.seal.fill"
        case .permit:
            return "checkmark.circle.fill"
        case .other:
            return "doc.fill"
        }
    }
}

public enum AccessLevel: String, CaseIterable, Codable {
    case `public` = "public"
    case `private` = "private"
    case restricted = "restricted"
    
    public var displayName: String {
        switch self {
        case .`public`:
            return "Public"
        case .`private`:
            return "Private"
        case .restricted:
            return "Restricted"
        }
    }
    
    public var icon: String {
        switch self {
        case .`public`:
            return "globe"
        case .`private`:
            return "lock.fill"
        case .restricted:
            return "lock.triangle.fill"
        }
    }
}

public enum ProcessingStatus: String, CaseIterable, Codable {
    case pending = "pending"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
    
    public var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .processing:
            return "Processing"
        case .completed:
            return "Completed"
        case .failed:
            return "Failed"
        }
    }
    
    public var color: String {
        switch self {
        case .pending:
            return "orange"
        case .processing:
            return "blue"
        case .completed:
            return "green"
        case .failed:
            return "red"
        }
    }
}

public enum ScanQuality: String, CaseIterable, Codable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    public var displayName: String {
        switch self {
        case .low:
            return "Low"
        case .medium:
            return "Medium"
        case .high:
            return "High"
        }
    }
    
    public var icon: String {
        switch self {
        case .low:
            return "1.circle.fill"
        case .medium:
            return "2.circle.fill"
        case .high:
            return "3.circle.fill"
        }
    }
}

public enum ImageFormat: String, CaseIterable, Codable {
    case jpeg = "JPEG"
    case png = "PNG"
    case heic = "HEIC"
    case heif = "HEIF"
    case gif = "GIF"
    case webp = "WebP"
    case tiff = "TIFF"
    case bmp = "BMP"
    
    public var displayName: String {
        return rawValue
    }
    
    public var mimeType: String {
        switch self {
        case .jpeg:
            return "image/jpeg"
        case .png:
            return "image/png"
        case .heic:
            return "image/heic"
        case .heif:
            return "image/heif"
        case .gif:
            return "image/gif"
        case .webp:
            return "image/webp"
        case .tiff:
            return "image/tiff"
        case .bmp:
            return "image/bmp"
        }
    }
}
