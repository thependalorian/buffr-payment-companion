import Foundation
import Combine
import SwiftUI
import CoreData

// MARK: - Wallet View Model
class WalletViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var wallets: [Wallet] = []
    @Published var selectedWallet: Wallet?
    @Published var transactions: [Transaction] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""
    @Published var showingSendMoney = false
    @Published var showingRequestMoney = false
    @Published var showingAddFunds = false
    @Published var showingTransactionHistory = false
    @Published var totalBalance: NSDecimalNumber = 0
    @Published var availableCurrencies: [Currency] = []
    @Published var exchangeRates: [String: Double] = [:]
    
    // MARK: - Dependencies
    private let fineractService: FineractServiceProtocol
    private let context: NSManagedObjectContext
    private let biometricService: BiometricServiceProtocol
    private let tokenManager: TokenManagerProtocol
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(
        fineractService: FineractServiceProtocol,
        context: NSManagedObjectContext,
        biometricService: BiometricServiceProtocol,
        tokenManager: TokenManagerProtocol
    ) {
        self.fineractService = fineractService
        self.context = context
        self.biometricService = biometricService
        self.tokenManager = tokenManager
        
        setupBindings()
        loadWallets()
        loadExchangeRates()
    }
    
    // MARK: - Public Methods
    func loadWallets() {
        isLoading = true
        errorMessage = ""
        
        // Load wallets from Core Data
        let request: NSFetchRequest<Wallet> = Wallet.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Wallet.createdAt, ascending: false)]
        
        do {
            let fetchedWallets = try context.fetch(request)
            wallets = fetchedWallets
            
            if selectedWallet == nil && !wallets.isEmpty {
                selectedWallet = wallets.first
            }
            
            // Sync with Fineract
            syncWalletsWithFineract()
            
        } catch {
            errorMessage = "Failed to load wallets: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func createWallet(currency: String, name: String) {
        guard let currentUser = getCurrentUser() else {
            errorMessage = "User not found"
            return
        }
        
        isLoading = true
        
        // Create wallet in Core Data
        let newWallet = Wallet(context: context)
        newWallet.id = UUID()
        newWallet.currency = currency
        newWallet.name = name
        newWallet.balance = 0
        newWallet.isActive = true
        newWallet.createdAt = Date()
        newWallet.updatedAt = Date()
        newWallet.user = currentUser
        
        do {
            try context.save()
            
            // Create corresponding Fineract savings account
            fineractService.createSavingsAccountForWallet(wallet: newWallet, user: currentUser)
                .receive(on: DispatchQueue.main)
                .sink(
                    receiveCompletion: { [weak self] completion in
                        self?.isLoading = false
                        
                        if case .failure(let error) = completion {
                            self?.errorMessage = "Failed to create wallet: \(error.localizedDescription)"
                            // Rollback Core Data changes
                            self?.context.rollback()
                        }
                    },
                    receiveValue: { [weak self] _ in
                        self?.loadWallets()
                        self?.errorMessage = ""
                    }
                )
                .store(in: &cancellables)
                
        } catch {
            isLoading = false
            errorMessage = "Failed to create wallet: \(error.localizedDescription)"
        }
    }
    
    func sendMoney(amount: Double, recipient: String, description: String) {
        guard let wallet = selectedWallet else {
            errorMessage = "No wallet selected"
            return
        }
        
        guard amount > 0 else {
            errorMessage = "Amount must be greater than zero"
            return
        }
        
        guard wallet.balance.doubleValue >= amount else {
            errorMessage = "Insufficient balance"
            return
        }
        
        // Authenticate with biometrics
        biometricService.authenticateWithBiometrics(reason: "Authenticate to send N$\(String(format: "%.2f", amount)) to \(recipient)")
            .flatMap { [weak self] success -> AnyPublisher<Void, Error> in
                guard let self = self, success else {
                    return Fail(error: WalletError.authenticationFailed)
                        .eraseToAnyPublisher()
                }
                
                return self.processSendMoney(amount: amount, recipient: recipient, description: description, wallet: wallet)
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.loadWallets()
                    self?.loadTransactions()
                    self?.showingSendMoney = false
                }
            )
            .store(in: &cancellables)
    }
    
    func requestMoney(amount: Double, from: String, description: String) {
        guard let wallet = selectedWallet else {
            errorMessage = "No wallet selected"
            return
        }
        
        guard amount > 0 else {
            errorMessage = "Amount must be greater than zero"
            return
        }
        
        isLoading = true
        
        // Create money request transaction
        let request = MoneyRequest(
            amount: amount,
            from: from,
            description: description,
            wallet: wallet
        )
        
        // Process money request
        processMoneyRequest(request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.loadTransactions()
                    self?.showingRequestMoney = false
                }
            )
            .store(in: &cancellables)
    }
    
    func addFunds(amount: Double, paymentMethod: PaymentMethod) {
        guard let wallet = selectedWallet else {
            errorMessage = "No wallet selected"
            return
        }
        
        guard amount > 0 else {
            errorMessage = "Amount must be greater than zero"
            return
        }
        
        isLoading = true
        
        // Process fund addition
        processAddFunds(amount: amount, paymentMethod: paymentMethod, wallet: wallet)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.loadWallets()
                    self?.loadTransactions()
                    self?.showingAddFunds = false
                }
            )
            .store(in: &cancellables)
    }
    
    func loadTransactions() {
        guard let wallet = selectedWallet else { return }
        
        let request: NSFetchRequest<Transaction> = Transaction.fetchRequest()
        request.predicate = NSPredicate(format: "wallet == %@", wallet)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Transaction.createdAt, ascending: false)]
        request.fetchLimit = 50
        
        do {
            transactions = try context.fetch(request)
        } catch {
            errorMessage = "Failed to load transactions: \(error.localizedDescription)"
        }
    }
    
    func refreshData() {
        loadWallets()
        loadTransactions()
        loadExchangeRates()
    }
    
    func selectWallet(_ wallet: Wallet) {
        selectedWallet = wallet
        loadTransactions()
    }
    
    func deleteWallet(_ wallet: Wallet) {
        // Authenticate with biometrics
        biometricService.authenticateWithBiometrics(reason: "Authenticate to delete wallet")
            .flatMap { [weak self] success -> AnyPublisher<Void, Error> in
                guard let self = self, success else {
                    return Fail(error: WalletError.authenticationFailed)
                        .eraseToAnyPublisher()
                }
                
                return self.processDeleteWallet(wallet)
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.loadWallets()
                }
            )
            .store(in: &cancellables)
    }
    
    // MARK: - Private Methods
    private func setupBindings() {
        // Monitor wallet changes
        $selectedWallet
            .sink { [weak self] wallet in
                if let wallet = wallet {
                    self?.loadTransactions()
                }
            }
            .store(in: &cancellables)
        
        // Calculate total balance
        $wallets
            .map { wallets in
                wallets.reduce(NSDecimalNumber.zero) { total, wallet in
                    total.adding(wallet.balance)
                }
            }
            .assign(to: &$totalBalance)
    }
    
    private func getCurrentUser() -> User? {
        // Get current user from Core Data
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "isCurrentUser == true")
        request.fetchLimit = 1
        
        do {
            return try context.fetch(request).first
        } catch {
            return nil
        }
    }
    
    private func syncWalletsWithFineract() {
        let syncPublishers = wallets.map { wallet in
            fineractService.syncWalletWithFineract(wallet: wallet)
        }
        
        Publishers.MergeMany(syncPublishers)
            .collect()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = "Failed to sync wallets: \(error.localizedDescription)"
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.loadWallets()
                }
            )
            .store(in: &cancellables)
    }
    
    private func processSendMoney(amount: Double, recipient: String, description: String, wallet: Wallet) -> AnyPublisher<Void, Error> {
        // Create transaction in Core Data
        let transaction = Transaction(context: context)
        transaction.id = UUID()
        transaction.amount = NSDecimalNumber(value: amount)
        transaction.type = TransactionType.send.rawValue
        transaction.description = description
        transaction.recipient = recipient
        transaction.status = TransactionStatus.pending.rawValue
        transaction.createdAt = Date()
        transaction.updatedAt = Date()
        transaction.wallet = wallet
        
        do {
            try context.save()
            
            // Process transaction through Fineract
            return fineractService.createFineractTransaction(transaction: transaction, wallet: wallet)
                .map { _ in () }
                .eraseToAnyPublisher()
                
        } catch {
            return Fail(error: error)
                .eraseToAnyPublisher()
        }
    }
    
    private func processMoneyRequest(_ request: MoneyRequest) -> AnyPublisher<Void, Error> {
        // Create money request transaction
        let transaction = Transaction(context: context)
        transaction.id = UUID()
        transaction.amount = NSDecimalNumber(value: request.amount)
        transaction.type = TransactionType.request.rawValue
        transaction.description = request.description
        transaction.recipient = request.from
        transaction.status = TransactionStatus.pending.rawValue
        transaction.createdAt = Date()
        transaction.updatedAt = Date()
        transaction.wallet = request.wallet
        
        do {
            try context.save()
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } catch {
            return Fail(error: error)
                .eraseToAnyPublisher()
        }
    }
    
    private func processAddFunds(amount: Double, paymentMethod: PaymentMethod, wallet: Wallet) -> AnyPublisher<Void, Error> {
        // Create add funds transaction
        let transaction = Transaction(context: context)
        transaction.id = UUID()
        transaction.amount = NSDecimalNumber(value: amount)
        transaction.type = TransactionType.deposit.rawValue
        transaction.description = "Add funds via \(paymentMethod.displayName)"
        transaction.status = TransactionStatus.pending.rawValue
        transaction.createdAt = Date()
        transaction.updatedAt = Date()
        transaction.wallet = wallet
        
        do {
            try context.save()
            
            // Process through Fineract
            return fineractService.createFineractTransaction(transaction: transaction, wallet: wallet)
                .map { _ in () }
                .eraseToAnyPublisher()
                
        } catch {
            return Fail(error: error)
                .eraseToAnyPublisher()
        }
    }
    
    private func processDeleteWallet(_ wallet: Wallet) -> AnyPublisher<Void, Error> {
        // Delete wallet from Core Data
        context.delete(wallet)
        
        do {
            try context.save()
            return Just(())
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        } catch {
            return Fail(error: error)
                .eraseToAnyPublisher()
        }
    }
    
    private func loadExchangeRates() {
        // Load exchange rates from API
        // This would typically make an API call to get current exchange rates
        exchangeRates = [
            "NAD": 1.0,
            "USD": 0.055,
            "EUR": 0.051,
            "ZAR": 1.0,
            "BWP": 0.75
        ]
    }
}

// MARK: - Supporting Models
struct MoneyRequest {
    let amount: Double
    let from: String
    let description: String
    let wallet: Wallet
}

enum PaymentMethod {
    case bankTransfer
    case creditCard
    case debitCard
    case mobileMoney
    case cash
    
    var displayName: String {
        switch self {
        case .bankTransfer:
            return "Bank Transfer"
        case .creditCard:
            return "Credit Card"
        case .debitCard:
            return "Debit Card"
        case .mobileMoney:
            return "Mobile Money"
        case .cash:
            return "Cash"
        }
    }
}

struct Currency {
    let code: String
    let name: String
    let symbol: String
    let exchangeRate: Double
    
    static let supportedCurrencies = [
        Currency(code: "NAD", name: "Namibian Dollar", symbol: "N$", exchangeRate: 1.0),
        Currency(code: "USD", name: "US Dollar", symbol: "$", exchangeRate: 0.055),
        Currency(code: "EUR", name: "Euro", symbol: "€", exchangeRate: 0.051),
        Currency(code: "ZAR", name: "South African Rand", symbol: "R", exchangeRate: 1.0),
        Currency(code: "BWP", name: "Botswana Pula", symbol: "P", exchangeRate: 0.75)
    ]
}

// MARK: - Wallet Errors
enum WalletError: LocalizedError {
    case authenticationFailed
    case insufficientBalance
    case invalidAmount
    case walletNotFound
    case transactionFailed
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .authenticationFailed:
            return "Authentication failed"
        case .insufficientBalance:
            return "Insufficient balance"
        case .invalidAmount:
            return "Invalid amount"
        case .walletNotFound:
            return "Wallet not found"
        case .transactionFailed:
            return "Transaction failed"
        case .networkError:
            return "Network error occurred"
        }
    }
}
