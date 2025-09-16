import Foundation
import Combine
import CoreData

// MARK: - Fineract Service Protocol
protocol FineractServiceProtocol {
    // User and Client Management
    func createUserInFineract(user: User) -> AnyPublisher<Int64, Error>
    func syncUserWithFineract(user: User) -> AnyPublisher<Void, Error>
    func getFineractClient(clientId: Int64) -> AnyPublisher<ClientData, Error>
    
    // Wallet and Savings Integration
    func createSavingsAccountForWallet(wallet: Wallet, user: User) -> AnyPublisher<Int64, Error>
    func syncWalletWithFineract(wallet: Wallet) -> AnyPublisher<Void, Error>
    func getWalletBalance(fineractAccountId: Int64) -> AnyPublisher<Double, Error>
    func updateWalletFromFineract(wallet: Wallet) -> AnyPublisher<Void, Error>
    
    // Transaction Management
    func createFineractTransaction(transaction: Transaction, wallet: Wallet) -> AnyPublisher<String, Error>
    func syncTransactionWithFineract(transaction: Transaction) -> AnyPublisher<Void, Error>
    func getFineractTransactionHistory(accountId: Int64, limit: Int?) -> AnyPublisher<[FineractSavingsTransaction], Error>
    
    // Loan Management
    func createLoanApplication(loan: Loan, user: User) -> AnyPublisher<Int64, Error>
    func syncLoanWithFineract(loan: Loan) -> AnyPublisher<Void, Error>
    func processLoanRepayment(loan: Loan, amount: Double, paymentDate: Date) -> AnyPublisher<String, Error>
    func getLoanDetails(fineractLoanId: Int64) -> AnyPublisher<FineractLoanAccount, Error>
    
    // Group Savings Management
    func createGroupInFineract(group: GroupSavings, members: [User]) -> AnyPublisher<Int64, Error>
    func addMemberToGroup(groupId: Int64, userId: Int64) -> AnyPublisher<Void, Error>
    func processGroupContribution(groupId: Int64, memberId: Int64, amount: Double) -> AnyPublisher<String, Error>
    
    // Product Information
    func getSavingsProducts() -> AnyPublisher<[FineractSavingsProduct], Error>
    func getLoanProducts() -> AnyPublisher<[FineractLoanProduct], Error>
    func getAvailableProductsForUser(user: User) -> AnyPublisher<(savings: [FineractSavingsProduct], loans: [FineractLoanProduct]), Error>
    
    // Synchronization
    func performFullSync() -> AnyPublisher<Void, Error>
    func syncUserData(user: User) -> AnyPublisher<Void, Error>

    // MARK: - Business Logic
    func approveSavingsAccount(accountId: Int64) -> AnyPublisher<Void, Error>
    func rejectSavingsAccount(accountId: Int64, reason: String) -> AnyPublisher<Void, Error>
    func validateTransaction(accountId: Int64, amount: Double, transactionType: String) -> AnyPublisher<ValidationResult, Error>
    func calculateInterest(accountId: Int64, fromDate: Date, toDate: Date) -> AnyPublisher<Double, Error>
    func enforceBusinessRules(transaction: Transaction) -> AnyPublisher<BusinessRuleResult, Error>
}

// MARK: - Fineract Service Implementation
class FineractService: FineractServiceProtocol {
    private let fineractAPIClient: FineractAPIClientProtocol
    private let context: NSManagedObjectContext
    private var cancellables = Set<AnyCancellable>()
    
    init(apiClient: FineractAPIClientProtocol, context: NSManagedObjectContext) {
        self.fineractAPIClient = apiClient
        self.context = context
    }
    
    // MARK: - User and Client Management
    func createUserInFineract(user: User) -> AnyPublisher<Int64, Error> {
        let request = FineractClientCreateRequest(
            officeId: 1, // Default office ID - should be configurable
            firstname: user.firstName,
            lastname: user.lastName,
            mobileNo: user.phoneNumber,
            emailAddress: user.email,
            dateOfBirth: user.dateOfBirth?.toFineractDateString(),
            genderId: nil, // Could be derived from user data
            clientTypeId: nil,
            clientClassificationId: nil,
            submittedOnDate: Date().toFineractDateString(),
            active: true,
            activationDate: Date().toFineractDateString()
        )
        
        return fineractAPIClient.createClient(request)
            .map { client in
                // Update local user with Fineract client ID
                user.fineractClientId = client.id
                try? self.context.save()
                return client.id
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func syncUserWithFineract(user: User) -> AnyPublisher<Void, Error> {
        guard user.fineractClientId > 0 else {
            return createUserInFineract(user: user)
                .map { _ in () }
                .eraseToAnyPublisher()
        }
        
        return getFineractClient(clientId: user.fineractClientId)
            .map { fineractClient in
                // Update local user data with Fineract data
                self.updateUserFromFineract(user: user, fineractClient: fineractClient)
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func getFineractClient(clientId: Int64) -> AnyPublisher<ClientData, Error> {
        return fineractAPIClient.getClient(clientId: clientId)
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Wallet and Savings Integration
    func createSavingsAccountForWallet(wallet: Wallet, user: User) -> AnyPublisher<Int64, Error> {
        guard user.fineractClientId > 0 else {
            return Fail(error: FineractServiceError.userNotSyncedWithFineract)
                .eraseToAnyPublisher()
        }
        
        // Get default savings product for the currency
        return getSavingsProducts()
            .compactMap { products in
                products.first { $0.currency.code == wallet.currency }
            }
            .flatMap { product in
                let request = FineractSavingsCreateRequest(
                    clientId: user.fineractClientId,
                    productId: product.id,
                    submittedOnDate: Date().toFineractDateString(),
                    nominalAnnualInterestRate: product.nominalAnnualInterestRate
                )
                
                return self.fineractAPIClient.createSavingsAccount(request)
            }
            .map { response in
                let accountId = response.savingsId ?? 0
                wallet.fineractAccountId = accountId
                try? self.context.save()
                return accountId
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func syncWalletWithFineract(wallet: Wallet) -> AnyPublisher<Void, Error> {
        guard wallet.fineractAccountId > 0 else {
            guard let user = wallet.user else {
                return Fail(error: FineractServiceError.walletNotLinkedToUser)
                    .eraseToAnyPublisher()
            }
            
            return createSavingsAccountForWallet(wallet: wallet, user: user)
                .map { _ in () }
                .eraseToAnyPublisher()
        }
        
        return fineractAPIClient.getSavingsAccount(accountId: wallet.fineractAccountId)
            .map { fineractAccount in
                self.updateWalletFromFineract(wallet: wallet, fineractAccount: fineractAccount)
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func getWalletBalance(fineractAccountId: Int64) -> AnyPublisher<Double, Error> {
        return fineractAPIClient.getSavingsAccount(accountId: fineractAccountId)
            .map { account in
                account.summary?.accountBalance ?? 0.0
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func updateWalletFromFineract(wallet: Wallet) -> AnyPublisher<Void, Error> {
        guard wallet.fineractAccountId > 0 else {
            return Fail(error: FineractServiceError.walletNotSyncedWithFineract)
                .eraseToAnyPublisher()
        }
        
        return fineractAPIClient.getSavingsAccount(accountId: wallet.fineractAccountId)
            .map { fineractAccount in
                self.updateWalletFromFineract(wallet: wallet, fineractAccount: fineractAccount)
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Transaction Management
    func createFineractTransaction(transaction: Transaction, wallet: Wallet) -> AnyPublisher<String, Error> {
        guard wallet.fineractAccountId > 0 else {
            return Fail(error: FineractServiceError.walletNotSyncedWithFineract)
                .eraseToAnyPublisher()
        }
        
        let transactionRequest = FineractSavingsTransactionRequest(
            transactionDate: (transaction.createdAt ?? Date()).toFineractDateString(),
            transactionAmount: transaction.amount.doubleValue,
            paymentTypeId: 1, // Default payment type - should be configurable
            note: transaction.description,
            referenceNumber: nil,
            externalId: nil
        )
        
        let publisher: AnyPublisher<FineractCommandResponse, NetworkError>
        
        switch TransactionType(rawValue: transaction.type ?? "") {
        case .deposit, .receive, .savingsDeposit:
            publisher = fineractAPIClient.depositToSavings(accountId: wallet.fineractAccountId, request: transactionRequest)
        case .withdrawal, .send, .payment, .savingsWithdrawal:
            publisher = fineractAPIClient.withdrawFromSavings(accountId: wallet.fineractAccountId, request: transactionRequest)
        default:
            return Fail(error: FineractServiceError.unsupportedTransactionType)
                .eraseToAnyPublisher()
        }
        
        return publisher
            .map { response in
                let transactionId = response.transactionId ?? "\(response.resourceId ?? 0)"
                transaction.fineractTransactionId = Int64(transactionId) ?? 0
                try? self.context.save()
                return transactionId
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func syncTransactionWithFineract(transaction: Transaction) -> AnyPublisher<Void, Error> {
        guard let wallet = transaction.wallet else {
            return Fail(error: FineractServiceError.transactionNotLinkedToWallet)
                .eraseToAnyPublisher()
        }
        
        if transaction.fineractTransactionId == 0 {
            return createFineractTransaction(transaction: transaction, wallet: wallet)
                .map { _ in () }
                .eraseToAnyPublisher()
        }
        
        // Transaction already exists in Fineract, no sync needed
        return Just(())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func getFineractTransactionHistory(accountId: Int64, limit: Int?) -> AnyPublisher<[FineractSavingsTransaction], Error> {
        return fineractAPIClient.getSavingsAccount(accountId: accountId)
            .map { account in
                let transactions = account.transactions ?? []
                if let limit = limit {
                    return Array(transactions.prefix(limit))
                }
                return transactions
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Loan Management
    func createLoanApplication(loan: Loan, user: User) -> AnyPublisher<Int64, Error> {
        guard user.fineractClientId > 0 else {
            return Fail(error: FineractServiceError.userNotSyncedWithFineract)
                .eraseToAnyPublisher()
        }
        
        let request = FineractLoanCreateRequest(
            clientId: user.fineractClientId,
            productId: loan.loanProductId,
            principal: loan.principalAmount.doubleValue,
            loanTermFrequency: Int(loan.termInMonths),
            loanTermFrequencyType: 2, // Months
            numberOfRepayments: Int(loan.termInMonths), // Assuming monthly repayments
            repaymentEvery: 1,
            repaymentFrequencyType: 2, // Monthly
            interestRatePerPeriod: loan.interestRate.doubleValue,
            amortizationType: 1, // Equal installments
            interestType: 0, // Declining balance
            interestCalculationPeriodType: 1, // Daily
            submittedOnDate: (loan.applicationDate ?? Date()).toFineractDateString(),
            expectedDisbursementDate: (loan.disbursementDate ?? Date()).toFineractDateString()
        )
        
        return fineractAPIClient.createLoanAccount(request)
            .map { response in
                let loanId = response.loanId ?? 0
                loan.fineractLoanId = loanId
                try? self.context.save()
                return loanId
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func syncLoanWithFineract(loan: Loan) -> AnyPublisher<Void, Error> {
        guard loan.fineractLoanId > 0 else {
            guard let user = loan.user else {
                return Fail(error: FineractServiceError.loanNotLinkedToUser)
                    .eraseToAnyPublisher()
            }
            
            return createLoanApplication(loan: loan, user: user)
                .map { _ in () }
                .eraseToAnyPublisher()
        }
        
        return fineractAPIClient.getLoanAccount(loanId: loan.fineractLoanId)
            .map { fineractLoan in
                self.updateLoanFromFineract(loan: loan, fineractLoan: fineractLoan)
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func processLoanRepayment(loan: Loan, amount: Double, paymentDate: Date) -> AnyPublisher<String, Error> {
        guard loan.fineractLoanId > 0 else {
            return Fail(error: FineractServiceError.loanNotSyncedWithFineract)
                .eraseToAnyPublisher()
        }
        
        let request = FineractLoanRepaymentRequest(
            transactionDate: paymentDate.toFineractDateString(),
            transactionAmount: amount,
            paymentTypeId: 1, // Default payment type
            note: "Loan repayment via Buffr app"
        )
        
        return fineractAPIClient.repayLoan(loanId: loan.fineractLoanId, request: request)
            .map { response in
                response.transactionId ?? "\(response.resourceId ?? 0)"
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func getLoanDetails(fineractLoanId: Int64) -> AnyPublisher<FineractLoanAccount, Error> {
        return fineractAPIClient.getLoanAccount(loanId: fineractLoanId)
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Group Savings Management
    func createGroupInFineract(group: GroupSavings, members: [User]) -> AnyPublisher<Int64, Error> {
        let memberIds = members.compactMap { user in
            user.fineractClientId > 0 ? user.fineractClientId : nil
        }
        
        guard !memberIds.isEmpty else {
            return Fail(error: FineractServiceError.groupMembersNotSyncedWithFineract)
                .eraseToAnyPublisher()
        }
        
        let request = FineractGroupCreateRequest(
            name: group.groupName ?? "Unnamed Group",
            officeId: 1, // Default office
            submittedOnDate: (group.createdDate ?? Date()).toFineractDateString(),
            active: true,
            activationDate: (group.createdDate ?? Date()).toFineractDateString(),
            clientMembers: memberIds
        )
        
        return fineractAPIClient.createGroup(request)
            .map { response in
                let groupId = response.groupId ?? 0
                group.fineractGroupId = groupId
                try? self.context.save()
                return groupId
            }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func addMemberToGroup(groupId: Int64, userId: Int64) -> AnyPublisher<Void, Error> {
        let request = FineractGroupClientAssociationRequest(clientMembers: [userId])
        
        return fineractAPIClient.associateClientToGroup(groupId: groupId, request: request)
            .map { _ in () }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func processGroupContribution(groupId: Int64, memberId: Int64, amount: Double) -> AnyPublisher<String, Error> {
        // This would typically involve creating a savings transaction for the group
        // For now, we'll return a placeholder implementation
        return Just("group-contribution-\(UUID().uuidString)")
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Product Information
    func getSavingsProducts() -> AnyPublisher<[FineractSavingsProduct], Error> {
        return fineractAPIClient.getSavingsProducts()
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func getLoanProducts() -> AnyPublisher<[FineractLoanProduct], Error> {
        return fineractAPIClient.getLoanProducts()
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func getAvailableProductsForUser(user: User) -> AnyPublisher<(savings: [FineractSavingsProduct], loans: [FineractLoanProduct]), Error> {
        let savingsPublisher = getSavingsProducts()
        let loansPublisher = getLoanProducts()
        
        return Publishers.Zip(savingsPublisher, loansPublisher)
            .map { (savings: $0, loans: $1) }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Synchronization
    func performFullSync() -> AnyPublisher<Void, Error> {
        // Get all users from Core Data
        let request: NSFetchRequest<User> = User.fetchRequest()
        
        do {
            let users = try context.fetch(request)
            let syncPublishers = users.map { syncUserData(user: $0) }
            
            return Publishers.MergeMany(syncPublishers)
                .collect()
                .map { _ in () }
                .eraseToAnyPublisher()
        } catch {
            return Fail(error: error)
                .eraseToAnyPublisher()
        }
    }
    
    func syncUserData(user: User) -> AnyPublisher<Void, Error> {
        let userSyncPublisher = syncUserWithFineract(user: user)
        
        let walletSyncPublishers = (user.wallets?.allObjects as? [Wallet])?.map { wallet in
            syncWalletWithFineract(wallet: wallet)
        } ?? []
        
        let loanSyncPublishers = (user.loans?.allObjects as? [Loan])?.map { loan in
            syncLoanWithFineract(loan: loan)
        } ?? []
        
        let allPublishers = [userSyncPublisher] + walletSyncPublishers + loanSyncPublishers
        
        return Publishers.MergeMany(allPublishers)
            .collect()
            .map { _ in () }
            .eraseToAnyPublisher()
    }

    // MARK: - Business Logic
    func approveSavingsAccount(accountId: Int64) -> AnyPublisher<Void, Error> {
        let request = FineractApprovalRequest(approvedOnDate: Date().toFineractDateString())
        return fineractAPIClient.approveSavingsAccount(accountId: accountId, request: request)
            .map { _ in () }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }

    func rejectSavingsAccount(accountId: Int64, reason: String) -> AnyPublisher<Void, Error> {
        let request = FineractRejectionRequest(rejectedOnDate: Date().toFineractDateString(), note: reason)
        return fineractAPIClient.rejectSavingsAccount(accountId: accountId, request: request)
            .map { _ in () }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }

    func validateTransaction(accountId: Int64, amount: Double, transactionType: String) -> AnyPublisher<ValidationResult, Error> {
        // TODO: Implement client-side validation logic
        return Just(ValidationResult(isValid: true, message: nil))
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    func calculateInterest(accountId: Int64, fromDate: Date, toDate: Date) -> AnyPublisher<Double, Error> {
        let request = FineractInterestCalculationRequest(fromDate: fromDate.toFineractDateString(), toDate: toDate.toFineractDateString())
        return fineractAPIClient.calculateInterest(accountId: accountId, request: request)
            .map { $0.interestCalculated }
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }

    func enforceBusinessRules(transaction: Transaction) -> AnyPublisher<BusinessRuleResult, Error> {
        // TODO: Implement business rule enforcement
        return Just(BusinessRuleResult(isSuccess: true, message: nil))
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Private Helper Methods
    private func updateUserFromFineract(user: User, fineractClient: ClientData) {
        user.firstName = fineractClient.firstname
        user.lastName = fineractClient.lastname
        if let mobileNo = fineractClient.mobileNo {
            user.phoneNumber = mobileNo
        }
        if let email = fineractClient.emailAddress {
            user.email = email
        }
        if let dobString = fineractClient.dateOfBirth {
            user.dateOfBirth = Date.fromFineractDateString(dobString)
        }
        user.isVerified = fineractClient.active
        user.updatedAt = Date()
        
        try? context.save()
    }
    
    private func updateWalletFromFineract(wallet: Wallet, fineractAccount: FineractSavingsAccount) {
        if let summary = fineractAccount.summary {
            wallet.balance = NSDecimalNumber(value: summary.accountBalance)
        }
        if let currency = fineractAccount.currency {
            wallet.currency = currency.code
        }
        wallet.isActive = fineractAccount.status?.active ?? true
        wallet.updatedAt = Date()
        
        try? context.save()
    }
    
    private func updateLoanFromFineract(loan: Loan, fineractLoan: FineractLoanAccount) {
        if let principal = fineractLoan.principal {
            loan.principalAmount = NSDecimalNumber(value: principal)
        }
        if let approvedPrincipal = fineractLoan.approvedPrincipal {
            loan.approvedAmount = NSDecimalNumber(value: approvedPrincipal)
        }
        if let interestRate = fineractLoan.annualInterestRate {
            loan.interestRate = NSDecimalNumber(value: interestRate)
        }
        if let currency = fineractLoan.currency {
            loan.currency = currency.code
        }
        if let status = fineractLoan.status {
            loan.status = status.code
        }
        if let approvalDate = fineractLoan.approvedOnDate {
            loan.approvalDate = Date.fromFineractDateString(approvalDate)
        }
        if let disbursementDate = fineractLoan.actualDisbursementDate {
            loan.disbursementDate = Date.fromFineractDateString(disbursementDate)
        }
        if let maturityDate = fineractLoan.expectedMaturityDate {
            loan.maturityDate = Date.fromFineractDateString(maturityDate)
        }
        
        try? context.save()
    }
}

// MARK: - Fineract Service Errors
enum FineractServiceError: LocalizedError {
    case userNotSyncedWithFineract
    case walletNotSyncedWithFineract
    case walletNotLinkedToUser
    case loanNotSyncedWithFineract
    case loanNotLinkedToUser
    case transactionNotLinkedToWallet
    case unsupportedTransactionType
    case groupMembersNotSyncedWithFineract
    case invalidDateFormat
    case notImplemented
    
    var errorDescription: String? {
        switch self {
        case .userNotSyncedWithFineract:
            return "User has not been synchronized with Fineract"
        case .walletNotSyncedWithFineract:
            return "Wallet has not been synchronized with Fineract"
        case .walletNotLinkedToUser:
            return "Wallet is not linked to a user"
        case .loanNotSyncedWithFineract:
            return "Loan has not been synchronized with Fineract"
        case .loanNotLinkedToUser:
            return "Loan is not linked to a user"
        case .transactionNotLinkedToWallet:
            return "Transaction is not linked to a wallet"
        case .unsupportedTransactionType:
            return "Unsupported transaction type for Fineract"
        case .groupMembersNotSyncedWithFineract:
            return "Group members have not been synchronized with Fineract"
        case .invalidDateFormat:
            return "Invalid date format for Fineract"
        case .notImplemented:
            return "Functionality not implemented yet"
        }
    }
}

// MARK: - Date Extensions for Fineract
extension Date {
    func toFineractDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: self)
    }
    
    static func fromFineractDateString(_ dateString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.date(from: dateString)
    }
}

// MARK: - Business Logic Models
struct ValidationResult: Codable {
    let isValid: Bool
    let message: String?
}

struct BusinessRuleResult: Codable {
    let isSuccess: Bool
    let message: String?
}
