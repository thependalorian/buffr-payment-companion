//
//  FineractModels.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Production-ready Fineract data models
//

import Foundation

// MARK: - Client Models
struct ClientData: Codable {
    let id: Int64
    let accountNo: String
    let externalId: String?
    let status: EnumOptionData
    let subStatus: CodeValueData?
    let active: Bool
    let activationDate: String?
    let firstname: String?
    let lastname: String?
    let fullname: String
    let mobileNo: String?
    let emailAddress: String?
    let dateOfBirth: String?
    let gender: CodeValueData?
    let clientType: CodeValueData?
    let officeId: Int64
    let officeName: String
    let staffId: Int64?
    let staffName: String?
    let timeline: ClientTimelineData?
    let groups: [GroupGeneralData]?
    let savingsAccountOptions: [SavingsAccountData]?
}

struct EnumOptionData: Codable {
    let id: Int
    let code: String
    let value: String
}

struct CodeValueData: Codable {
    let id: Int
    let name: String
    let position: Int
}

struct ClientTimelineData: Codable {
    let submittedOnDate: String?
    let submittedByUsername: String?
    let submittedByFirstname: String?
    let submittedByLastname: String?
    let activatedOnDate: String?
    let activatedByUsername: String?
    let activatedByFirstname: String?
    let activatedByLastname: String?
}

struct GroupGeneralData: Codable {
    let id: Int64
    let name: String
    let externalId: String?
    let status: EnumOptionData
    let active: Bool
    let activationDate: String?
    let officeId: Int64
    let officeName: String
    let staffId: Int64?
    let staffName: String?
    let hierarchy: String?
    let groupLevel: Int?
    let groupMembers: [ClientData]?
}

// MARK: - Savings Account Models
struct FineractSavingsAccount: Codable {
    let id: Int64
    let accountNo: String
    let clientId: Int64
    let clientName: String
    let savingsProductId: Int64
    let savingsProductName: String
    let fieldOfficerId: Int64?
    let fieldOfficerName: String?
    let status: SavingsAccountStatus
    let currency: Currency
    let accountBalance: Double
    let availableBalance: Double
    let totalDeposits: Double
    let totalWithdrawals: Double
    let totalInterestEarned: Double
    let totalInterestPosted: Double
    let totalWithdrawalFees: Double
    let totalAnnualFees: Double
    let totalPenaltyCharges: Double
    let isDormant: Bool
    let dormantOnDate: String?
    let timeline: SavingsAccountTimeline?
}

struct SavingsAccountStatus: Codable {
    let id: Int64
    let code: String
    let value: String
    let submittedAndPendingApproval: Bool
    let approved: Bool
    let rejected: Bool
    let withdrawnByApplicant: Bool
    let active: Bool
    let closed: Bool
    let prematureClosed: Bool
    let transferInProgress: Bool
    let transferOnHold: Bool
    let matured: Bool
}

struct Currency: Codable {
    let code: String
    let name: String
    let decimalPlaces: Int
    let inMultiplesOf: Int
    let displaySymbol: String?
    let nameCode: String
    let displayLabel: String
}

struct SavingsAccountTimeline: Codable {
    let submittedOnDate: String?
    let submittedByUsername: String?
    let approvedOnDate: String?
    let approvedByUsername: String?
    let activatedOnDate: String?
    let activatedByUsername: String?
}

struct SavingsAccountData: Codable {
    let id: Int64
    let accountNo: String
    let productId: Int64
    let productName: String
    let status: SavingsAccountStatus
    let currency: Currency
    let accountBalance: Double
    let availableBalance: Double
}

// MARK: - Request Models
struct FineractClientCreateRequest: Codable {
    let officeId: Int64
    let firstname: String
    let lastname: String
    let mobileNo: String?
    let emailAddress: String?
    let dateOfBirth: String?
    let genderId: Int64?
    let clientTypeId: Int64?
    let clientClassificationId: Int64?
    let submittedOnDate: String
    let active: Bool?
    let activationDate: String?
    let externalId: String?
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
}

struct FineractSavingsCreateRequest: Codable {
    let clientId: Int64
    let productId: Int64
    let submittedOnDate: String
    let nominalAnnualInterestRate: Double?
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
    let externalId: String?
}

struct FineractApprovalRequest: Codable {
    let approvedOnDate: String
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
    let note: String?
}

struct FineractActivationRequest: Codable {
    let activatedOnDate: String
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
    let note: String?
}

struct FineractSavingsTransactionRequest: Codable {
    let transactionDate: String
    let transactionAmount: Double
    let paymentTypeId: Int64?
    let note: String?
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
    let referenceNumber: String?
    let externalId: String?
}

// MARK: - Response Models
struct FineractCommandResponse: Codable {
    let officeId: Int64?
    let clientId: Int64?
    let groupId: Int64?
    let loanId: Int64?
    let savingsId: Int64?
    let resourceId: Int64?
    let subResourceId: Int64?
    let transactionId: String?
    let resourceIdentifier: String?
    let subResourceIdentifier: String?
    let changes: [String: Any]?
    
    enum CodingKeys: String, CodingKey {
        case officeId, clientId, groupId, loanId, savingsId, resourceId, subResourceId
        case transactionId, resourceIdentifier, subResourceIdentifier, changes
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        officeId = try container.decodeIfPresent(Int64.self, forKey: .officeId)
        clientId = try container.decodeIfPresent(Int64.self, forKey: .clientId)
        groupId = try container.decodeIfPresent(Int64.self, forKey: .groupId)
        loanId = try container.decodeIfPresent(Int64.self, forKey: .loanId)
        savingsId = try container.decodeIfPresent(Int64.self, forKey: .savingsId)
        resourceId = try container.decodeIfPresent(Int64.self, forKey: .resourceId)
        subResourceId = try container.decodeIfPresent(Int64.self, forKey: .subResourceId)
        transactionId = try container.decodeIfPresent(String.self, forKey: .transactionId)
        resourceIdentifier = try container.decodeIfPresent(String.self, forKey: .resourceIdentifier)
        subResourceIdentifier = try container.decodeIfPresent(String.self, forKey: .subResourceIdentifier)
        
        // Handle changes as a flexible dictionary
        if let changesData = try container.decodeIfPresent(Data.self, forKey: .changes) {
            changes = try JSONSerialization.jsonObject(with: changesData) as? [String: Any]
        } else {
            changes = nil
        }
    }
}

// MARK: - Payment and Charge Models
struct FineractCharge: Codable {
    let id: Int64
    let name: String
    let amount: Double
    let currency: Currency
    let chargeTimeType: EnumOptionData
    let chargeCalculationType: EnumOptionData
    let chargePaymentMode: EnumOptionData
    let penalty: Bool
    let active: Bool
    let taxGroup: CodeValueData?
}