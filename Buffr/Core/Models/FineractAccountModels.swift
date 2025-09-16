//
//  FineractAccountModels.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Fineract account and transaction models
//

import Foundation

// MARK: - Savings Account

struct FineractSavingsAccount: Codable, Identifiable {
    let id: Int64?
    let accountNo: String?
    let externalId: String?
    let clientId: Int64
    let clientName: String?
    let productId: Int64
    let productName: String?
    let status: EnumOptionData?
    let currency: CurrencyData?
    let accountBalance: Double?
    let availableBalance: Double?
    let withdrawalFeeForTransfers: Bool?
    let allowOverdraft: Bool?
    let overdraftLimit: Double?
    let minRequiredOpeningBalance: Double?
    let lockinPeriodFrequency: Int?
    let lockinPeriodFrequencyType: EnumOptionData?
    let withdrawalFeeApplicableForTransfer: Bool?
    let timeline: Timeline?
    let summary: SavingsAccountSummary?
    let transactions: [FineractTransaction]?
    let charges: [SavingsAccountCharge]?
    let interestCalculationDaysInYearType: EnumOptionData?
    let interestCalculationType: EnumOptionData?
    let interestCompoundingPeriodType: EnumOptionData?
    let interestPostingPeriodType: EnumOptionData?
    
    init(
        id: Int64? = nil,
        accountNo: String? = nil,
        externalId: String? = nil,
        clientId: Int64,
        clientName: String? = nil,
        productId: Int64,
        productName: String? = nil,
        status: EnumOptionData? = nil,
        currency: CurrencyData? = nil,
        accountBalance: Double? = nil,
        availableBalance: Double? = nil,
        withdrawalFeeForTransfers: Bool? = nil,
        allowOverdraft: Bool? = nil,
        overdraftLimit: Double? = nil,
        minRequiredOpeningBalance: Double? = nil,
        lockinPeriodFrequency: Int? = nil,
        lockinPeriodFrequencyType: EnumOptionData? = nil,
        withdrawalFeeApplicableForTransfer: Bool? = nil,
        timeline: Timeline? = nil,
        summary: SavingsAccountSummary? = nil,
        transactions: [FineractTransaction]? = nil,
        charges: [SavingsAccountCharge]? = nil,
        interestCalculationDaysInYearType: EnumOptionData? = nil,
        interestCalculationType: EnumOptionData? = nil,
        interestCompoundingPeriodType: EnumOptionData? = nil,
        interestPostingPeriodType: EnumOptionData? = nil
    ) {
        self.id = id
        self.accountNo = accountNo
        self.externalId = externalId
        self.clientId = clientId
        self.clientName = clientName
        self.productId = productId
        self.productName = productName
        self.status = status
        self.currency = currency
        self.accountBalance = accountBalance
        self.availableBalance = availableBalance
        self.withdrawalFeeForTransfers = withdrawalFeeForTransfers
        self.allowOverdraft = allowOverdraft
        self.overdraftLimit = overdraftLimit
        self.minRequiredOpeningBalance = minRequiredOpeningBalance
        self.lockinPeriodFrequency = lockinPeriodFrequency
        self.lockinPeriodFrequencyType = lockinPeriodFrequencyType
        self.withdrawalFeeApplicableForTransfer = withdrawalFeeApplicableForTransfer
        self.timeline = timeline
        self.summary = summary
        self.transactions = transactions
        self.charges = charges
        self.interestCalculationDaysInYearType = interestCalculationDaysInYearType
        self.interestCalculationType = interestCalculationType
        self.interestCompoundingPeriodType = interestCompoundingPeriodType
        self.interestPostingPeriodType = interestPostingPeriodType
    }
}

// MARK: - Transaction

struct FineractTransaction: Codable, Identifiable {
    let id: Int64?
    let accountId: Int64?
    let accountNo: String?
    let date: String
    let currency: CurrencyData?
    let paymentDetailData: PaymentDetailData?
    let transactionType: EnumOptionData?
    let amount: Double
    let runningBalance: Double?
    let reversed: Bool?
    let submittedOnDate: String?
    let interestedPostedAsOn: Bool?
    let submittedByUsername: String?
    let note: String?
    let chargesPaidByData: [ChargesPaidByData]?
    let savingsId: Int64
    let transferId: Int64?
    let originalTransactionId: Int64?
    let loanId: Int64?
    let releaseIdOfHoldAmountTransaction: Int64?
    let reasonForBlock: String?
    
    init(
        id: Int64? = nil,
        accountId: Int64? = nil,
        accountNo: String? = nil,
        date: String,
        currency: CurrencyData? = nil,
        paymentDetailData: PaymentDetailData? = nil,
        transactionType: EnumOptionData? = nil,
        amount: Double,
        runningBalance: Double? = nil,
        reversed: Bool? = nil,
        submittedOnDate: String? = nil,
        interestedPostedAsOn: Bool? = nil,
        submittedByUsername: String? = nil,
        note: String? = nil,
        chargesPaidByData: [ChargesPaidByData]? = nil,
        savingsId: Int64,
        transferId: Int64? = nil,
        originalTransactionId: Int64? = nil,
        loanId: Int64? = nil,
        releaseIdOfHoldAmountTransaction: Int64? = nil,
        reasonForBlock: String? = nil
    ) {
        self.id = id
        self.accountId = accountId
        self.accountNo = accountNo
        self.date = date
        self.currency = currency
        self.paymentDetailData = paymentDetailData
        self.transactionType = transactionType
        self.amount = amount
        self.runningBalance = runningBalance
        self.reversed = reversed
        self.submittedOnDate = submittedOnDate
        self.interestedPostedAsOn = interestedPostedAsOn
        self.submittedByUsername = submittedByUsername
        self.note = note
        self.chargesPaidByData = chargesPaidByData
        self.savingsId = savingsId
        self.transferId = transferId
        self.originalTransactionId = originalTransactionId
        self.loanId = loanId
        self.releaseIdOfHoldAmountTransaction = releaseIdOfHoldAmountTransaction
        self.reasonForBlock = reasonForBlock
    }
}

// MARK: - Supporting Models

struct SavingsAccountSummary: Codable {
    let currency: CurrencyData?
    let totalDeposits: Double?
    let totalWithdrawals: Double?
    let totalWithdrawalFees: Double?
    let totalAnnualFees: Double?
    let totalInterestEarned: Double?
    let totalInterestPosted: Double?
    let accountBalance: Double?
    let totalFeeCharge: Double?
    let totalPenaltyCharge: Double?
    let totalOverdraftInterestDerived: Double?
    let totalSavingsInterestPosted: Double?
    let interestNotPosted: Double?
    let lastInterestCalculationDate: String?
    let availableBalance: Double?
    
    init(
        currency: CurrencyData? = nil,
        totalDeposits: Double? = nil,
        totalWithdrawals: Double? = nil,
        totalWithdrawalFees: Double? = nil,
        totalAnnualFees: Double? = nil,
        totalInterestEarned: Double? = nil,
        totalInterestPosted: Double? = nil,
        accountBalance: Double? = nil,
        totalFeeCharge: Double? = nil,
        totalPenaltyCharge: Double? = nil,
        totalOverdraftInterestDerived: Double? = nil,
        totalSavingsInterestPosted: Double? = nil,
        interestNotPosted: Double? = nil,
        lastInterestCalculationDate: String? = nil,
        availableBalance: Double? = nil
    ) {
        self.currency = currency
        self.totalDeposits = totalDeposits
        self.totalWithdrawals = totalWithdrawals
        self.totalWithdrawalFees = totalWithdrawalFees
        self.totalAnnualFees = totalAnnualFees
        self.totalInterestEarned = totalInterestEarned
        self.totalInterestPosted = totalInterestPosted
        self.accountBalance = accountBalance
        self.totalFeeCharge = totalFeeCharge
        self.totalPenaltyCharge = totalPenaltyCharge
        self.totalOverdraftInterestDerived = totalOverdraftInterestDerived
        self.totalSavingsInterestPosted = totalSavingsInterestPosted
        self.interestNotPosted = interestNotPosted
        self.lastInterestCalculationDate = lastInterestCalculationDate
        self.availableBalance = availableBalance
    }
}

struct PaymentDetailData: Codable {
    let id: Int64?
    let paymentType: EnumOptionData?
    let accountNumber: String?
    let checkNumber: String?
    let routingCode: String?
    let receiptNumber: String?
    let bankNumber: String?
    
    init(
        id: Int64? = nil,
        paymentType: EnumOptionData? = nil,
        accountNumber: String? = nil,
        checkNumber: String? = nil,
        routingCode: String? = nil,
        receiptNumber: String? = nil,
        bankNumber: String? = nil
    ) {
        self.id = id
        self.paymentType = paymentType
        self.accountNumber = accountNumber
        self.checkNumber = checkNumber
        self.routingCode = routingCode
        self.receiptNumber = receiptNumber
        self.bankNumber = bankNumber
    }
}

struct ChargesPaidByData: Codable {
    let chargeId: Int64?
    let isPenalty: Bool?
    let chargeTimeType: EnumOptionData?
    let chargeCalculationType: EnumOptionData?
    let percentage: Double?
    let amountPercentageAppliedTo: Double?
    let currency: CurrencyData?
    let amount: Double?
    let amountPaid: Double?
    let amountWaived: Double?
    let amountWrittenOff: Double?
    let amountOutstanding: Double?
    let amountOrPercentage: Double?
    let name: String?
    let description: String?
    let active: Bool?
    let penalty: Bool?
    
    init(
        chargeId: Int64? = nil,
        isPenalty: Bool? = nil,
        chargeTimeType: EnumOptionData? = nil,
        chargeCalculationType: EnumOptionData? = nil,
        percentage: Double? = nil,
        amountPercentageAppliedTo: Double? = nil,
        currency: CurrencyData? = nil,
        amount: Double? = nil,
        amountPaid: Double? = nil,
        amountWaived: Double? = nil,
        amountWrittenOff: Double? = nil,
        amountOutstanding: Double? = nil,
        amountOrPercentage: Double? = nil,
        name: String? = nil,
        description: String? = nil,
        active: Bool? = nil,
        penalty: Bool? = nil
    ) {
        self.chargeId = chargeId
        self.isPenalty = isPenalty
        self.chargeTimeType = chargeTimeType
        self.chargeCalculationType = chargeCalculationType
        self.percentage = percentage
        self.amountPercentageAppliedTo = amountPercentageAppliedTo
        self.currency = currency
        self.amount = amount
        self.amountPaid = amountPaid
        self.amountWaived = amountWaived
        self.amountWrittenOff = amountWrittenOff
        self.amountOutstanding = amountOutstanding
        self.amountOrPercentage = amountOrPercentage
        self.name = name
        self.description = description
        self.active = active
        self.penalty = penalty
    }
}

struct SavingsAccountCharge: Codable {
    let id: Int64?
    let chargeId: Int64?
    let accountId: Int64?
    let name: String?
    let chargeTimeType: EnumOptionData?
    let chargeCalculationType: EnumOptionData?
    let percentage: Double?
    let amountPercentageAppliedTo: Double?
    let currency: CurrencyData?
    let amount: Double?
    let amountPaid: Double?
    let amountWaived: Double?
    let amountWrittenOff: Double?
    let amountOutstanding: Double?
    let amountOrPercentage: Double?
    let penalty: Bool?
    let chargePaymentMode: EnumOptionData?
    let paid: Bool?
    let waived: Bool?
    let chargePayable: Bool?
    
    init(
        id: Int64? = nil,
        chargeId: Int64? = nil,
        accountId: Int64? = nil,
        name: String? = nil,
        chargeTimeType: EnumOptionData? = nil,
        chargeCalculationType: EnumOptionData? = nil,
        percentage: Double? = nil,
        amountPercentageAppliedTo: Double? = nil,
        currency: CurrencyData? = nil,
        amount: Double? = nil,
        amountPaid: Double? = nil,
        amountWaived: Double? = nil,
        amountWrittenOff: Double? = nil,
        amountOutstanding: Double? = nil,
        amountOrPercentage: Double? = nil,
        penalty: Bool? = nil,
        chargePaymentMode: EnumOptionData? = nil,
        paid: Bool? = nil,
        waived: Bool? = nil,
        chargePayable: Bool? = nil
    ) {
        self.id = id
        self.chargeId = chargeId
        self.accountId = accountId
        self.name = name
        self.chargeTimeType = chargeTimeType
        self.chargeCalculationType = chargeCalculationType
        self.percentage = percentage
        self.amountPercentageAppliedTo = amountPercentageAppliedTo
        self.currency = currency
        self.amount = amount
        self.amountPaid = amountPaid
        self.amountWaived = amountWaived
        self.amountWrittenOff = amountWrittenOff
        self.amountOutstanding = amountOutstanding
        self.amountOrPercentage = amountOrPercentage
        self.penalty = penalty
        self.chargePaymentMode = chargePaymentMode
        self.paid = paid
        self.waived = waived
        self.chargePayable = chargePayable
    }
}

// MARK: - Payment Types and Charges

struct FineractPaymentType: Codable, Identifiable {
    let id: Int64?
    let name: String
    let description: String?
    let isCashPayment: Bool?
    let position: Int?
    
    init(
        id: Int64? = nil,
        name: String,
        description: String? = nil,
        isCashPayment: Bool? = nil,
        position: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.isCashPayment = isCashPayment
        self.position = position
    }
}

struct FineractCharge: Codable, Identifiable {
    let id: Int64?
    let name: String
    let active: Bool?
    let penalty: Bool?
    let currency: CurrencyData?
    let amount: Double?
    let chargeTimeType: EnumOptionData?
    let chargeAppliesTo: EnumOptionData?
    let chargeCalculationType: EnumOptionData?
    let chargePaymentMode: EnumOptionData?
    let feeOnMonthDay: String?
    let feeInterval: Int?
    let feeFrequency: EnumOptionData?
    let incomeOrLiabilityAccount: GLAccountData?
    let taxGroup: TaxGroupData?
    
    init(
        id: Int64? = nil,
        name: String,
        active: Bool? = nil,
        penalty: Bool? = nil,
        currency: CurrencyData? = nil,
        amount: Double? = nil,
        chargeTimeType: EnumOptionData? = nil,
        chargeAppliesTo: EnumOptionData? = nil,
        chargeCalculationType: EnumOptionData? = nil,
        chargePaymentMode: EnumOptionData? = nil,
        feeOnMonthDay: String? = nil,
        feeInterval: Int? = nil,
        feeFrequency: EnumOptionData? = nil,
        incomeOrLiabilityAccount: GLAccountData? = nil,
        taxGroup: TaxGroupData? = nil
    ) {
        self.id = id
        self.name = name
        self.active = active
        self.penalty = penalty
        self.currency = currency
        self.amount = amount
        self.chargeTimeType = chargeTimeType
        self.chargeAppliesTo = chargeAppliesTo
        self.chargeCalculationType = chargeCalculationType
        self.chargePaymentMode = chargePaymentMode
        self.feeOnMonthDay = feeOnMonthDay
        self.feeInterval = feeInterval
        self.feeFrequency = feeFrequency
        self.incomeOrLiabilityAccount = incomeOrLiabilityAccount
        self.taxGroup = taxGroup
    }
}

struct GLAccountData: Codable {
    let id: Int64?
    let name: String?
    let glCode: String?
    let disabled: Bool?
    let manualEntriesAllowed: Bool?
    let type: EnumOptionData?
    let usage: EnumOptionData?
    let nameDecorated: String?
    
    init(
        id: Int64? = nil,
        name: String? = nil,
        glCode: String? = nil,
        disabled: Bool? = nil,
        manualEntriesAllowed: Bool? = nil,
        type: EnumOptionData? = nil,
        usage: EnumOptionData? = nil,
        nameDecorated: String? = nil
    ) {
        self.id = id
        self.name = name
        self.glCode = glCode
        self.disabled = disabled
        self.manualEntriesAllowed = manualEntriesAllowed
        self.type = type
        self.usage = usage
        self.nameDecorated = nameDecorated
    }
}

struct TaxGroupData: Codable {
    let id: Int64?
    let name: String?
    let percentage: Double?
    let taxComponents: [TaxComponentData]?
    
    init(
        id: Int64? = nil,
        name: String? = nil,
        percentage: Double? = nil,
        taxComponents: [TaxComponentData]? = nil
    ) {
        self.id = id
        self.name = name
        self.percentage = percentage
        self.taxComponents = taxComponents
    }
}

struct TaxComponentData: Codable {
    let id: Int64?
    let name: String?
    let percentage: Double?
    let debitAccountType: EnumOptionData?
    let debitAcount: GLAccountData?
    let creditAccountType: EnumOptionData?
    let creditAccount: GLAccountData?
    let startDate: String?
    let endDate: String?
    
    init(
        id: Int64? = nil,
        name: String? = nil,
        percentage: Double? = nil,
        debitAccountType: EnumOptionData? = nil,
        debitAcount: GLAccountData? = nil,
        creditAccountType: EnumOptionData? = nil,
        creditAccount: GLAccountData? = nil,
        startDate: String? = nil,
        endDate: String? = nil
    ) {
        self.id = id
        self.name = name
        self.percentage = percentage
        self.debitAccountType = debitAccountType
        self.debitAcount = debitAcount
        self.creditAccountType = creditAccountType
        self.creditAccount = creditAccount
        self.startDate = startDate
        self.endDate = endDate
    }
}
