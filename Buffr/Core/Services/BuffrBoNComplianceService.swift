import Foundation
import SwiftUI

// MARK: - Buffr BoN Compliance Service
class BuffrBoNComplianceService: ObservableObject {
    @Published var complianceStatus: BoNComplianceStatus = .notStarted
    @Published var licenseStatus: BoNLicenseStatus = .notApplied
    @Published var complianceChecklist: [BoNComplianceItem] = []
    @Published var requiredDocuments: [BoNRequiredDocument] = []
    @Published var capitalRequirements: BoNCapitalRequirements?
    @Published var operationalStandards: BoNOperationalStandards?
    
    private let logger: BuffrLogger
    private let apiClient: APIClient
    
    init(logger: BuffrLogger = BuffrLogger(category: "BuffrBoNCompliance"),
         apiClient: APIClient = APIClient.shared) {
        self.logger = logger
        self.apiClient = apiClient
        initializeComplianceChecklist()
        initializeRequiredDocuments()
    }
    
    // MARK: - Compliance Initialization
    
    private func initializeComplianceChecklist() {
        complianceChecklist = [
            // Corporate Requirements
            BoNComplianceItem(
                id: "corporate_registration",
                title: "Corporate Registration",
                description: "Registered corporate entity in Namibia with proper documentation",
                category: .corporate,
                isCompleted: false,
                isRequired: true,
                documents: ["Certificate of Incorporation", "Memorandum of Association", "Articles of Association"]
            ),
            
            BoNComplianceItem(
                id: "director_qualifications",
                title: "Director Qualifications",
                description: "All directors meet BoN fit and proper requirements",
                category: .corporate,
                isCompleted: false,
                isRequired: true,
                documents: ["Director CVs", "Police Clearance Certificates", "Bank References"]
            ),
            
            BoNComplianceItem(
                id: "shareholder_approval",
                title: "Shareholder Approval",
                description: "Shareholder structure approved by BoN",
                category: .corporate,
                isCompleted: false,
                isRequired: true,
                documents: ["Share Register", "Shareholder Agreements", "Beneficial Ownership Declaration"]
            ),
            
            // Financial Requirements
            BoNComplianceItem(
                id: "minimum_capital",
                title: "Minimum Capital Requirements",
                description: "Meet minimum capital requirements for PSP category",
                category: .financial,
                isCompleted: false,
                isRequired: true,
                documents: ["Bank Statements", "Audited Financial Statements", "Capital Adequacy Report"]
            ),
            
            BoNComplianceItem(
                id: "insurance_coverage",
                title: "Professional Indemnity Insurance",
                description: "Adequate insurance coverage for payment services",
                category: .financial,
                isCompleted: false,
                isRequired: true,
                documents: ["Insurance Policy", "Coverage Certificate", "Premium Payment Receipts"]
            ),
            
            BoNComplianceItem(
                id: "financial_projections",
                title: "Financial Projections",
                description: "5-year financial projections and business plan",
                category: .financial,
                isCompleted: false,
                isRequired: true,
                documents: ["Business Plan", "Financial Projections", "Market Analysis", "Revenue Model"]
            ),
            
            // Operational Requirements
            BoNComplianceItem(
                id: "risk_management",
                title: "Risk Management Framework",
                description: "Comprehensive risk management policies and procedures",
                category: .operational,
                isCompleted: false,
                isRequired: true,
                documents: ["Risk Management Policy", "Operational Risk Procedures", "Business Continuity Plan"]
            ),
            
            BoNComplianceItem(
                id: "cybersecurity",
                title: "Cybersecurity Standards",
                description: "Meet BoN cybersecurity requirements and standards",
                category: .operational,
                isCompleted: false,
                isRequired: true,
                documents: ["Cybersecurity Policy", "Penetration Test Report", "Security Audit Report"]
            ),
            
            BoNComplianceItem(
                id: "data_protection",
                title: "Data Protection Compliance",
                description: "Data protection and privacy compliance measures",
                category: .operational,
                isCompleted: false,
                isRequired: true,
                documents: ["Data Protection Policy", "Privacy Policy", "Data Processing Agreements"]
            ),
            
            BoNComplianceItem(
                id: "customer_protection",
                title: "Customer Protection Measures",
                description: "Customer fund safeguarding and protection measures",
                category: .operational,
                isCompleted: false,
                isRequired: true,
                documents: ["Customer Protection Policy", "Fund Safeguarding Procedures", "Dispute Resolution Policy"]
            ),
            
            // Technical Requirements
            BoNComplianceItem(
                id: "payment_system",
                title: "Payment System Infrastructure",
                description: "Robust and secure payment system infrastructure",
                category: .technical,
                isCompleted: false,
                isRequired: true,
                documents: ["System Architecture", "Security Certifications", "Performance Testing Report"]
            ),
            
            BoNComplianceItem(
                id: "api_documentation",
                title: "API Documentation",
                description: "Comprehensive API documentation for integration",
                category: .technical,
                isCompleted: false,
                isRequired: true,
                documents: ["API Documentation", "Integration Guide", "Testing Procedures"]
            ),
            
            BoNComplianceItem(
                id: "monitoring_systems",
                title: "Transaction Monitoring",
                description: "Real-time transaction monitoring and reporting systems",
                category: .technical,
                isCompleted: false,
                isRequired: true,
                documents: ["Monitoring System Design", "Alert Procedures", "Reporting Templates"]
            ),
            
            // Regulatory Requirements
            BoNComplianceItem(
                id: "aml_compliance",
                title: "AML/CFT Compliance",
                description: "Anti-Money Laundering and Counter-Terrorism Financing compliance",
                category: .regulatory,
                isCompleted: false,
                isRequired: true,
                documents: ["AML Policy", "CFT Procedures", "Suspicious Transaction Reporting"]
            ),
            
            BoNComplianceItem(
                id: "kyc_procedures",
                title: "KYC Procedures",
                description: "Know Your Customer procedures and verification",
                category: .regulatory,
                isCompleted: false,
                isRequired: true,
                documents: ["KYC Policy", "Customer Due Diligence Procedures", "Verification Methods"]
            ),
            
            BoNComplianceItem(
                id: "reporting_obligations",
                title: "Regulatory Reporting",
                description: "Regular reporting obligations to BoN",
                category: .regulatory,
                isCompleted: false,
                isRequired: true,
                documents: ["Reporting Procedures", "Report Templates", "Submission Schedule"]
            )
        ]
    }
    
    private func initializeRequiredDocuments() {
        requiredDocuments = [
            // Application Documents
            BoNRequiredDocument(
                id: "application_form",
                title: "PSP License Application Form",
                description: "Official BoN application form for payment service provider license",
                category: .application,
                isRequired: true,
                template: "BoN-PSP-Application-Form-v1.0"
            ),
            
            BoNRequiredDocument(
                id: "business_plan",
                title: "Comprehensive Business Plan",
                description: "Detailed business plan including market analysis and financial projections",
                category: .application,
                isRequired: true,
                template: "BoN-Business-Plan-Template"
            ),
            
            BoNRequiredDocument(
                id: "financial_statements",
                title: "Audited Financial Statements",
                description: "Latest audited financial statements (if applicable) or pro forma statements",
                category: .application,
                isRequired: true,
                template: "BoN-Financial-Statements-Template"
            ),
            
            // Corporate Documents
            BoNRequiredDocument(
                id: "certificate_incorporation",
                title: "Certificate of Incorporation",
                description: "Official certificate of incorporation from BIPA",
                category: .corporate,
                isRequired: true,
                template: nil
            ),
            
            BoNRequiredDocument(
                id: "memorandum_articles",
                title: "Memorandum and Articles of Association",
                description: "Company's memorandum and articles of association",
                category: .corporate,
                isRequired: true,
                template: nil
            ),
            
            BoNRequiredDocument(
                id: "director_cvs",
                title: "Director CVs and Qualifications",
                description: "Detailed CVs and qualifications of all directors",
                category: .corporate,
                isRequired: true,
                template: "BoN-Director-CV-Template"
            ),
            
            // Operational Documents
            BoNRequiredDocument(
                id: "risk_management_policy",
                title: "Risk Management Policy",
                description: "Comprehensive risk management policy and procedures",
                category: .operational,
                isRequired: true,
                template: "BoN-Risk-Management-Template"
            ),
            
            BoNRequiredDocument(
                id: "cybersecurity_policy",
                title: "Cybersecurity Policy",
                description: "Cybersecurity policy meeting BoN standards",
                category: .operational,
                isRequired: true,
                template: "BoN-Cybersecurity-Template"
            ),
            
            BoNRequiredDocument(
                id: "aml_policy",
                title: "AML/CFT Policy",
                description: "Anti-Money Laundering and Counter-Terrorism Financing policy",
                category: .operational,
                isRequired: true,
                template: "BoN-AML-Policy-Template"
            )
        ]
    }
    
    // MARK: - Compliance Management
    
    func updateComplianceItem(_ itemId: String, isCompleted: Bool, notes: String? = nil) {
        if let index = complianceChecklist.firstIndex(where: { $0.id == itemId }) {
            complianceChecklist[index].isCompleted = isCompleted
            complianceChecklist[index].completionNotes = notes
            complianceChecklist[index].completedAt = isCompleted ? Date() : nil
            
            logger.info("Compliance item updated", metadata: [
                "itemId": itemId,
                "isCompleted": "\(isCompleted)",
                "notes": notes ?? "No notes"
            ])
        }
        
        updateOverallComplianceStatus()
    }
    
    func generateComplianceReport() -> BoNComplianceReport {
        let totalItems = complianceChecklist.count
        let completedItems = complianceChecklist.filter { $0.isCompleted }.count
        let requiredItems = complianceChecklist.filter { $0.isRequired }.count
        let completedRequiredItems = complianceChecklist.filter { $0.isRequired && $0.isCompleted }.count
        
        let completionPercentage = totalItems > 0 ? Double(completedItems) / Double(totalItems) * 100 : 0
        let requiredCompletionPercentage = requiredItems > 0 ? Double(completedRequiredItems) / Double(requiredItems) * 100 : 0
        
        return BoNComplianceReport(
            id: UUID(),
            generatedAt: Date(),
            totalItems: totalItems,
            completedItems: completedItems,
            requiredItems: requiredItems,
            completedRequiredItems: completedRequiredItems,
            completionPercentage: completionPercentage,
            requiredCompletionPercentage: requiredCompletionPercentage,
            complianceStatus: determineComplianceStatus(requiredCompletionPercentage),
            items: complianceChecklist,
            recommendations: generateRecommendations()
        )
    }
    
    func submitLicenseApplication() async throws -> BoNLicenseApplicationResponse {
        logger.info("Submitting BoN license application")
        
        let application = BoNLicenseApplication(
            applicantName: "Buffr Financial Services cc",
            applicationType: .paymentServiceProvider,
            services: [.paymentInstrumentIssuer, .paymentIntermediation, .eMoneyIssuer],
            complianceReport: generateComplianceReport(),
            documents: requiredDocuments,
            submittedAt: Date()
        )
        
        let response: BoNLicenseApplicationResponse = try await apiClient.post(
            endpoint: "/api/bon/license-application",
            body: application
        )
        
        await MainActor.run {
            self.licenseStatus = .submitted
        }
        
        logger.info("BoN license application submitted", metadata: [
            "applicationId": response.applicationId,
            "referenceNumber": response.referenceNumber
        ])
        
        return response
    }
    
    // MARK: - Helper Methods
    
    private func updateOverallComplianceStatus() {
        let requiredItems = complianceChecklist.filter { $0.isRequired }
        let completedRequiredItems = requiredItems.filter { $0.isCompleted }
        
        let completionPercentage = requiredItems.count > 0 ? Double(completedRequiredItems.count) / Double(requiredItems.count) * 100 : 0
        
        if completionPercentage >= 100 {
            complianceStatus = .compliant
        } else if completionPercentage >= 80 {
            complianceStatus = .mostlyCompliant
        } else if completionPercentage >= 50 {
            complianceStatus = .partiallyCompliant
        } else {
            complianceStatus = .notCompliant
        }
    }
    
    private func determineComplianceStatus(_ requiredCompletionPercentage: Double) -> BoNComplianceStatus {
        if requiredCompletionPercentage >= 100 {
            return .compliant
        } else if requiredCompletionPercentage >= 80 {
            return .mostlyCompliant
        } else if requiredCompletionPercentage >= 50 {
            return .partiallyCompliant
        } else {
            return .notCompliant
        }
    }
    
    private func generateRecommendations() -> [String] {
        var recommendations: [String] = []
        
        let incompleteRequiredItems = complianceChecklist.filter { $0.isRequired && !$0.isCompleted }
        
        for item in incompleteRequiredItems {
            recommendations.append("Complete \(item.title): \(item.description)")
        }
        
        if incompleteRequiredItems.isEmpty {
            recommendations.append("All required compliance items completed. Ready to submit license application.")
        }
        
        return recommendations
    }
}

// MARK: - BoN Compliance Models

enum BoNComplianceStatus: String, CaseIterable, Codable {
    case notStarted = "not_started"
    case notCompliant = "not_compliant"
    case partiallyCompliant = "partially_compliant"
    case mostlyCompliant = "mostly_compliant"
    case compliant = "compliant"
    
    var displayName: String {
        switch self {
        case .notStarted:
            return "Not Started"
        case .notCompliant:
            return "Not Compliant"
        case .partiallyCompliant:
            return "Partially Compliant"
        case .mostlyCompliant:
            return "Mostly Compliant"
        case .compliant:
            return "BoN Compliant"
        }
    }
    
    var color: Color {
        switch self {
        case .notStarted:
            return .buffrTextSecondary
        case .notCompliant:
            return .buffrError
        case .partiallyCompliant:
            return .orange
        case .mostlyCompliant:
            return .buffrWarning
        case .compliant:
            return .buffrSuccess
        }
    }
}

enum BoNLicenseStatus: String, CaseIterable, Codable {
    case notApplied = "not_applied"
    case submitted = "submitted"
    case underReview = "under_review"
    case provisional = "provisional"
    case approved = "approved"
    case rejected = "rejected"
    case expired = "expired"
    
    var displayName: String {
        switch self {
        case .notApplied:
            return "Not Applied"
        case .submitted:
            return "Application Submitted"
        case .underReview:
            return "Under Review"
        case .provisional:
            return "Provisional License"
        case .approved:
            return "License Approved"
        case .rejected:
            return "Application Rejected"
        case .expired:
            return "License Expired"
        }
    }
    
    var color: Color {
        switch self {
        case .notApplied:
            return .buffrTextSecondary
        case .submitted:
            return .buffrPrimary
        case .underReview:
            return .buffrWarning
        case .provisional:
            return .buffrAccent
        case .approved:
            return .buffrSuccess
        case .rejected:
            return .buffrError
        case .expired:
            return .buffrWarning
        }
    }
}

enum BoNComplianceCategory: String, CaseIterable, Codable {
    case corporate = "corporate"
    case financial = "financial"
    case operational = "operational"
    case technical = "technical"
    case regulatory = "regulatory"
    
    var displayName: String {
        switch self {
        case .corporate:
            return "Corporate"
        case .financial:
            return "Financial"
        case .operational:
            return "Operational"
        case .technical:
            return "Technical"
        case .regulatory:
            return "Regulatory"
        }
    }
    
    var icon: String {
        switch self {
        case .corporate:
            return "building.2"
        case .financial:
            return "dollarsign.circle"
        case .operational:
            return "gearshape"
        case .technical:
            return "laptopcomputer"
        case .regulatory:
            return "doc.text"
        }
    }
}

struct BoNComplianceItem: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let category: BoNComplianceCategory
    var isCompleted: Bool
    let isRequired: Bool
    let documents: [String]
    var completionNotes: String?
    var completedAt: Date?
    
    init(id: String, title: String, description: String, category: BoNComplianceCategory, isCompleted: Bool = false, isRequired: Bool = true, documents: [String] = [], completionNotes: String? = nil, completedAt: Date? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.isCompleted = isCompleted
        self.isRequired = isRequired
        self.documents = documents
        self.completionNotes = completionNotes
        self.completedAt = completedAt
    }
}

struct BoNRequiredDocument: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let category: BoNComplianceCategory
    let isRequired: Bool
    let template: String?
    
    init(id: String, title: String, description: String, category: BoNComplianceCategory, isRequired: Bool = true, template: String? = nil) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.isRequired = isRequired
        self.template = template
    }
}

struct BoNCapitalRequirements: Codable {
    let minimumCapital: Double
    let currency: String
    let category: String
    let requirements: [String]
    let lastUpdated: Date
}

struct BoNOperationalStandards: Codable {
    let cybersecurityStandards: [String]
    let dataProtectionRequirements: [String]
    let customerProtectionMeasures: [String]
    let reportingObligations: [String]
    let lastUpdated: Date
}

struct BoNComplianceReport: Codable, Identifiable {
    let id: UUID
    let generatedAt: Date
    let totalItems: Int
    let completedItems: Int
    let requiredItems: Int
    let completedRequiredItems: Int
    let completionPercentage: Double
    let requiredCompletionPercentage: Double
    let complianceStatus: BoNComplianceStatus
    let items: [BoNComplianceItem]
    let recommendations: [String]
}

struct BoNLicenseApplication: Codable {
    let applicantName: String
    let applicationType: BoNApplicationType
    let services: [BoNServiceType]
    let complianceReport: BoNComplianceReport
    let documents: [BoNRequiredDocument]
    let submittedAt: Date
}

enum BoNApplicationType: String, CaseIterable, Codable {
    case paymentServiceProvider = "payment_service_provider"
    case eMoneyIssuer = "e_money_issuer"
    case paymentInstrumentIssuer = "payment_instrument_issuer"
    
    var displayName: String {
        switch self {
        case .paymentServiceProvider:
            return "Payment Service Provider"
        case .eMoneyIssuer:
            return "E-Money Issuer"
        case .paymentInstrumentIssuer:
            return "Payment Instrument Issuer"
        }
    }
}

enum BoNServiceType: String, CaseIterable, Codable {
    case paymentInstrumentIssuer = "payment_instrument_issuer"
    case paymentIntermediation = "payment_intermediation"
    case eMoneyIssuer = "e_money_issuer"
    case paymentProcessor = "payment_processor"
    
    var displayName: String {
        switch self {
        case .paymentInstrumentIssuer:
            return "Payment Instrument Issuer"
        case .paymentIntermediation:
            return "Payment Intermediation"
        case .eMoneyIssuer:
            return "E-Money Issuer"
        case .paymentProcessor:
            return "Payment Processor"
        }
    }
}

struct BoNLicenseApplicationResponse: Codable {
    let applicationId: String
    let referenceNumber: String
    let status: BoNLicenseStatus
    let submittedAt: Date
    let estimatedReviewTime: String
    let nextSteps: [String]
}
