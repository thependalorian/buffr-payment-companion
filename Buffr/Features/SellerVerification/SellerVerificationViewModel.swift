//
//  SellerVerificationViewModel.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import Combine

class SellerVerificationViewModel: ObservableObject {
    @Published var verifiedSellersCount: Int = 0
    @Published var pendingVerificationsCount: Int = 0
    @Published var rejectedVerificationsCount: Int = 0
    @Published var myVerificationStatus: VerificationStatus = .notStarted
    @Published var verifiedSellers: [VerifiedSeller] = []
    @Published var pendingVerifications: [PendingVerification] = []
    @Published var recentActivity: [VerificationActivity] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let verificationService: SellerVerificationService
    
    init(verificationService: SellerVerificationService = SellerVerificationService()) {
        self.verificationService = verificationService
    }
    
    // MARK: - Public Methods
    
    func loadVerificationData() {
        isLoading = true
        
        // Load verified sellers
        verificationService.getVerifiedSellers()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] sellers in
                    self?.verifiedSellers = sellers
                    self?.verifiedSellersCount = sellers.count
                }
            )
            .store(in: &cancellables)
        
        // Load pending verifications
        verificationService.getPendingVerifications()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] verifications in
                    self?.pendingVerifications = verifications
                    self?.pendingVerificationsCount = verifications.count
                }
            )
            .store(in: &cancellables)
        
        // Load recent activity
        verificationService.getRecentActivity()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] activity in
                    self?.recentActivity = activity
                }
            )
            .store(in: &cancellables)
        
        // Load user's verification status
        loadMyVerificationStatus()
    }
    
    func submitVerification(_ request: VerificationRequest) {
        verificationService.submitVerification(request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] verification in
                    self?.pendingVerifications.append(verification)
                    self?.pendingVerificationsCount += 1
                    self?.myVerificationStatus = .pending
                }
            )
            .store(in: &cancellables)
    }
    
    func uploadDocument(_ request: DocumentUploadRequest) {
        verificationService.uploadDocument(request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] document in
                    // Update verification status
                    self?.loadMyVerificationStatus()
                }
            )
            .store(in: &cancellables)
    }
    
    func checkVerificationStatus() {
        loadMyVerificationStatus()
    }
    
    // MARK: - Private Methods
    
    private func loadMyVerificationStatus() {
        verificationService.getMyVerificationStatus()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] status in
                    self?.myVerificationStatus = status
                }
            )
            .store(in: &cancellables)
    }
}

// MARK: - Supporting Models

struct VerifiedSeller: Codable, Identifiable {
    let id: String
    let businessName: String
    let category: String
    let location: String
    let rating: Double
    let reviewCount: Int
    let profileImageUrl: String?
    let verificationDate: Date
    let businessType: BusinessType
    let contactInfo: ContactInfo
    
    enum CodingKeys: String, CodingKey {
        case id
        case businessName = "business_name"
        case category, location, rating
        case reviewCount = "review_count"
        case profileImageUrl = "profile_image_url"
        case verificationDate = "verification_date"
        case businessType = "business_type"
        case contactInfo = "contact_info"
    }
}

struct PendingVerification: Codable, Identifiable {
    let id: String
    let businessName: String
    let submittedDate: Date
    let status: VerificationStatus
    let daysPending: Int
    let requiresAction: Bool
    let documentsSubmitted: [String]
    
    enum CodingKeys: String, CodingKey {
        case id
        case businessName = "business_name"
        case submittedDate = "submitted_date"
        case status
        case daysPending = "days_pending"
        case requiresAction = "requires_action"
        case documentsSubmitted = "documents_submitted"
    }
}

struct VerificationActivity: Codable, Identifiable {
    let id: String
    let type: ActivityType
    let description: String
    let date: Date
    let status: VerificationStatus?
    
    enum CodingKeys: String, CodingKey {
        case id, type, description, date, status
    }
}

enum VerificationStatus: String, Codable, CaseIterable {
    case notStarted = "not_started"
    case pending = "pending"
    case underReview = "under_review"
    case approved = "approved"
    case rejected = "rejected"
    case requiresDocuments = "requires_documents"
    
    var displayName: String {
        switch self {
        case .notStarted: return "Not Started"
        case .pending: return "Pending"
        case .underReview: return "Under Review"
        case .approved: return "Approved"
        case .rejected: return "Rejected"
        case .requiresDocuments: return "Requires Documents"
        }
    }
    
    var color: Color {
        switch self {
        case .notStarted: return .gray
        case .pending: return .orange
        case .underReview: return .blue
        case .approved: return .green
        case .rejected: return .red
        case .requiresDocuments: return .yellow
        }
    }
}

enum BusinessType: String, Codable, CaseIterable {
    case individual = "individual"
    case smallBusiness = "small_business"
    case mediumBusiness = "medium_business"
    case largeBusiness = "large_business"
    case cooperative = "cooperative"
    
    var displayName: String {
        switch self {
        case .individual: return "Individual"
        case .smallBusiness: return "Small Business"
        case .mediumBusiness: return "Medium Business"
        case .largeBusiness: return "Large Business"
        case .cooperative: return "Cooperative"
        }
    }
}

struct ContactInfo: Codable {
    let phone: String?
    let email: String?
    let website: String?
    let address: String?
    
    enum CodingKeys: String, CodingKey {
        case phone, email, website, address
    }
}

enum ActivityType: String, Codable, CaseIterable {
    case verificationSubmitted = "verification_submitted"
    case documentUploaded = "document_uploaded"
    case statusChanged = "status_changed"
    case reviewStarted = "review_started"
    case reviewCompleted = "review_completed"
    case verificationApproved = "verification_approved"
    case verificationRejected = "verification_rejected"
    
    var displayName: String {
        switch self {
        case .verificationSubmitted: return "Verification Submitted"
        case .documentUploaded: return "Document Uploaded"
        case .statusChanged: return "Status Changed"
        case .reviewStarted: return "Review Started"
        case .reviewCompleted: return "Review Completed"
        case .verificationApproved: return "Verification Approved"
        case .verificationRejected: return "Verification Rejected"
        }
    }
    
    var icon: String {
        switch self {
        case .verificationSubmitted: return "paperplane.fill"
        case .documentUploaded: return "doc.fill"
        case .statusChanged: return "arrow.clockwise"
        case .reviewStarted: return "magnifyingglass"
        case .reviewCompleted: return "checkmark.circle.fill"
        case .verificationApproved: return "checkmark.circle.fill"
        case .verificationRejected: return "xmark.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .verificationSubmitted: return .blue
        case .documentUploaded: return .green
        case .statusChanged: return .orange
        case .reviewStarted: return .blue
        case .reviewCompleted: return .green
        case .verificationApproved: return .green
        case .verificationRejected: return .red
        }
    }
}

struct VerificationRequest: Codable {
    let businessName: String
    let businessType: BusinessType
    let category: String
    let location: String
    let description: String
    let contactInfo: ContactInfo
    let documents: [DocumentInfo]
    
    enum CodingKeys: String, CodingKey {
        case businessName = "business_name"
        case businessType = "business_type"
        case category, location, description
        case contactInfo = "contact_info"
        case documents
    }
}

struct DocumentInfo: Codable {
    let type: DocumentType
    let fileName: String
    let fileSize: Int
    let uploadedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case type
        case fileName = "file_name"
        case fileSize = "file_size"
        case uploadedAt = "uploaded_at"
    }
}

enum DocumentType: String, Codable, CaseIterable {
    case businessLicense = "business_license"
    case taxCertificate = "tax_certificate"
    case bankStatement = "bank_statement"
    case identityDocument = "identity_document"
    case proofOfAddress = "proof_of_address"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .businessLicense: return "Business License"
        case .taxCertificate: return "Tax Certificate"
        case .bankStatement: return "Bank Statement"
        case .identityDocument: return "Identity Document"
        case .proofOfAddress: return "Proof of Address"
        case .other: return "Other"
        }
    }
}

struct DocumentUploadRequest: Codable {
    let verificationId: String
    let documentType: DocumentType
    let fileName: String
    let fileData: Data
    let description: String?
    
    enum CodingKeys: String, CodingKey {
        case verificationId = "verification_id"
        case documentType = "document_type"
        case fileName = "file_name"
        case fileData = "file_data"
        case description
    }
}

// MARK: - Seller Verification Service

class SellerVerificationService: ObservableObject {
    private let apiClient: APIClient
    private var cancellables = Set<AnyCancellable>()
    
    init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }
    
    func getVerifiedSellers() -> AnyPublisher<[VerifiedSeller], Error> {
        return apiClient.request(endpoint: .verifiedSellers, method: .GET)
            .decode(type: [VerifiedSeller].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func getPendingVerifications() -> AnyPublisher<[PendingVerification], Error> {
        return apiClient.request(endpoint: .pendingVerifications, method: .GET)
            .decode(type: [PendingVerification].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func getMyVerificationStatus() -> AnyPublisher<VerificationStatus, Error> {
        return apiClient.request(endpoint: .myVerificationStatus, method: .GET)
            .decode(type: VerificationStatus.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func submitVerification(_ request: VerificationRequest) -> AnyPublisher<PendingVerification, Error> {
        return apiClient.request(endpoint: .submitVerification, method: .POST, body: request)
            .decode(type: PendingVerification.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func uploadDocument(_ request: DocumentUploadRequest) -> AnyPublisher<DocumentInfo, Error> {
        return apiClient.request(endpoint: .uploadDocument, method: .POST, body: request)
            .decode(type: DocumentInfo.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func getRecentActivity() -> AnyPublisher<[VerificationActivity], Error> {
        return apiClient.request(endpoint: .verificationActivity, method: .GET)
            .decode(type: [VerificationActivity].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
}

// MARK: - API Endpoints Extension

extension APIEndpoint {
    static let verifiedSellers = APIEndpoint(path: "/api/v1/seller-verification/verified")
    static let pendingVerifications = APIEndpoint(path: "/api/v1/seller-verification/pending")
    static let myVerificationStatus = APIEndpoint(path: "/api/v1/seller-verification/status")
    static let submitVerification = APIEndpoint(path: "/api/v1/seller-verification/submit")
    static let uploadDocument = APIEndpoint(path: "/api/v1/seller-verification/upload")
    static let verificationActivity = APIEndpoint(path: "/api/v1/seller-verification/activity")
}
