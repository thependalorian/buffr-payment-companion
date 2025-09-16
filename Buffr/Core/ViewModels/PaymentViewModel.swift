import Foundation
import Combine

/// PaymentViewModel manages payment operations and state
class PaymentViewModel: BaseViewModel {
    // MARK: - Published Properties
    
    @Published var paymentMethods: [PaymentMethod] = []
    @Published var recentRecipients: [PaymentRecipient] = []
    @Published var paymentHistory: [Payment] = []
    @Published var qrCodeData: QRPaymentData?
    @Published var billPayments: [BillPayment] = []
    @Published var selectedPaymentMethod: PaymentMethod = .wallet
    @Published var selectedRecipient: PaymentRecipient?
    @Published var paymentAmount: String = ""
    @Published var paymentDescription: String = ""
    @Published var paymentReference: String = ""
    @Published var isQRCodeVisible = false
    @Published var isScanningQR = false
    
    // MARK: - Services
    
    private let paymentService: PaymentService
    private let walletService: WalletService
    private let qrCodeService: QRCodeService
    private let notificationService: NotificationService
    
    // MARK: - Initialization
    
    init(
        paymentService: PaymentService,
        walletService: WalletService,
        qrCodeService: QRCodeService,
        notificationService: NotificationService
    ) {
        self.paymentService = paymentService
        self.walletService = walletService
        self.qrCodeService = qrCodeService
        self.notificationService = notificationService
        
        super.init()
        
        loadPaymentData()
    }
    
    // MARK: - Data Loading
    
    /// Load all payment-related data
    private func loadPaymentData() {
        loadPaymentMethods()
        loadRecentRecipients()
        loadPaymentHistory()
        loadBillPayments()
    }
    
    /// Load available payment methods
    private func loadPaymentMethods() {
        paymentService.fetchPaymentMethods { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let methods):
                    self?.paymentMethods = methods
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
            }
        }
    }
    
    /// Load recent payment recipients
    private func loadRecentRecipients() {
        paymentService.fetchRecentRecipients { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let recipients):
                    self?.recentRecipients = recipients
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
            }
        }
    }
    
    /// Load payment history
    private func loadPaymentHistory() {
        paymentService.fetchPaymentHistory(limit: 50) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let payments):
                    self?.paymentHistory = payments
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
            }
        }
    }
    
    /// Load bill payments
    private func loadBillPayments() {
        paymentService.fetchBillPayments { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let bills):
                    self?.billPayments = bills
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
            }
        }
    }
    
    // MARK: - Payment Operations
    
    /// Send money to recipient
    func sendMoney() {
        guard validatePaymentInput() else { return }
        
        guard let amount = Double(paymentAmount),
              let recipient = selectedRecipient else {
            setErrorMessage("Invalid payment details")
            return
        }
        
        showLoading()
        
        let paymentRequest = PaymentRequest(
            amount: amount,
            currency: "NAD",
            type: .p2p,
            method: selectedPaymentMethod,
            recipient: recipient,
            description: paymentDescription.isEmpty ? "Payment via Buffr" : paymentDescription,
            reference: paymentReference.isEmpty ? UUID().uuidString : paymentReference,
            metadata: nil,
            callbackUrl: nil
        )
        
        paymentService.sendPayment(paymentRequest)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.hideLoading()
                    if case .failure(let error) = completion {
                        self?.handleNetworkError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    self?.handlePaymentSuccess(response)
                }
            )
            .store(in: &cancellables)
    }
    
    /// Request money from recipient
    func requestMoney() {
        guard validatePaymentInput() else { return }
        
        guard let amount = Double(paymentAmount),
              let recipient = selectedRecipient else {
            setErrorMessage("Invalid payment details")
            return
        }
        
        showLoading()
        
        let request = MoneyRequest(
            amount: amount,
            currency: "NAD",
            recipient: recipient,
            description: paymentDescription.isEmpty ? "Money request via Buffr" : paymentDescription,
            reference: paymentReference.isEmpty ? UUID().uuidString : paymentReference
        )
        
        paymentService.requestMoney(request)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.hideLoading()
                    if case .failure(let error) = completion {
                        self?.handleNetworkError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    self?.handleMoneyRequestSuccess(response)
                }
            )
            .store(in: &cancellables)
    }
    
    /// Pay bill
    func payBill(_ bill: BillPayment) {
        showLoading()
        
        let paymentRequest = PaymentRequest(
            amount: bill.amount,
            currency: bill.currency,
            type: .bill,
            method: selectedPaymentMethod,
            recipient: PaymentRecipient(
                id: bill.billerId,
                name: bill.billerName,
                phone: nil,
                email: nil,
                accountNumber: bill.accountNumber,
                bankCode: nil,
                type: .biller,
                isVerified: true
            ),
            description: bill.description,
            reference: bill.reference,
            metadata: nil,
            callbackUrl: nil
        )
        
        paymentService.sendPayment(paymentRequest)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.hideLoading()
                    if case .failure(let error) = completion {
                        self?.handleNetworkError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    self?.handleBillPaymentSuccess(response, bill: bill)
                }
            )
            .store(in: &cancellables)
    }
    
    // MARK: - QR Code Operations
    
    /// Generate QR code for payment
    func generateQRCode(amount: Double? = nil) {
        showLoading()
        
        qrCodeService.generatePaymentQR(
            amount: amount,
            description: paymentDescription.isEmpty ? "Payment via Buffr" : paymentDescription
        ) { [weak self] result in
            DispatchQueue.main.async {
                self?.hideLoading()
                switch result {
                case .success(let qrData):
                    self?.qrCodeData = qrData
                    self?.isQRCodeVisible = true
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
            }
        }
    }
    
    /// Scan QR code for payment
    func scanQRCode() {
        isScanningQR = true
        // QR scanning would be handled by the view
    }
    
    /// Process scanned QR code
    func processScannedQRCode(_ qrData: String) {
        isScanningQR = false
        
        qrCodeService.processPaymentQR(qrData) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let paymentData):
                    self?.handleScannedQRCode(paymentData)
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
            }
        }
    }
    
    /// Cancel QR code scanning
    func cancelQRScanning() {
        isScanningQR = false
    }
    
    // MARK: - Validation
    
    private func validatePaymentInput() -> Bool {
        var errors: [String] = []
        
        // Validate amount
        guard let amount = Double(paymentAmount), amount > 0 else {
            errors.append("Please enter a valid amount")
        }
        
        if let amount = Double(paymentAmount), amount > 100000 {
            errors.append("Amount exceeds maximum limit of N$100,000")
        }
        
        // Validate recipient
        guard selectedRecipient != nil else {
            errors.append("Please select a recipient")
        }
        
        // Validate payment method
        guard !paymentMethods.isEmpty else {
            errors.append("No payment methods available")
        }
        
        if !errors.isEmpty {
            setErrorMessage(errors.joined(separator: "\n"))
            return false
        }
        
        return true
    }
    
    // MARK: - Success Handlers
    
    private func handlePaymentSuccess(_ response: PaymentResponse) {
        showSuccess("Payment sent successfully!")
        clearPaymentForm()
        loadPaymentHistory()
        
        // Send notification
        notificationService.sendNotification(
            title: "Payment Sent",
            message: "Your payment of \(formatCurrency(response.totalAmount)) has been sent successfully.",
            type: .inApp
        )
    }
    
    private func handleMoneyRequestSuccess(_ response: MoneyRequestResponse) {
        showSuccess("Money request sent successfully!")
        clearPaymentForm()
        
        // Send notification
        notificationService.sendNotification(
            title: "Money Request Sent",
            message: "Your money request has been sent to \(selectedRecipient?.name ?? "recipient").",
            type: .inApp
        )
    }
    
    private func handleBillPaymentSuccess(_ response: PaymentResponse, bill: BillPayment) {
        showSuccess("Bill paid successfully!")
        loadBillPayments()
        
        // Send notification
        notificationService.sendNotification(
            title: "Bill Paid",
            message: "Your \(bill.billerName) bill of \(formatCurrency(bill.amount)) has been paid successfully.",
            type: .inApp
        )
    }
    
    private func handleScannedQRCode(_ paymentData: QRPaymentData) {
        // Pre-fill payment form with QR code data
        if let amount = paymentData.amount {
            paymentAmount = String(amount)
        }
        paymentDescription = paymentData.description
        
        // Set recipient from QR data
        selectedRecipient = PaymentRecipient(
            id: paymentData.merchantId,
            name: paymentData.merchantName,
            phone: nil,
            email: nil,
            accountNumber: nil,
            bankCode: nil,
            type: .merchant,
            isVerified: true
        )
        
        showSuccess("QR code scanned successfully!")
    }
    
    // MARK: - Form Management
    
    private func clearPaymentForm() {
        paymentAmount = ""
        paymentDescription = ""
        paymentReference = ""
        selectedRecipient = nil
        isQRCodeVisible = false
    }
    
    /// Reset form
    func resetForm() {
        clearPaymentForm()
    }
    
    // MARK: - Search and Filter
    
    /// Search recipients
    func searchRecipients(_ query: String) {
        guard !query.isEmpty else {
            loadRecentRecipients()
            return
        }
        
        paymentService.searchRecipients(query: query) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let recipients):
                    self?.recentRecipients = recipients
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
            }
        }
    }
    
    /// Filter payment history
    func filterPaymentHistory(by type: PaymentType? = nil, status: PaymentStatus? = nil) {
        var filteredPayments = paymentHistory
        
        if let type = type {
            filteredPayments = filteredPayments.filter { $0.type == type }
        }
        
        if let status = status {
            filteredPayments = filteredPayments.filter { $0.status == status }
        }
        
        // Update UI with filtered results
        // This would typically be handled by a separate filtered array
    }
    
    // MARK: - Analytics
    
    /// Get payment analytics
    func getPaymentAnalytics() -> AnyPublisher<PaymentAnalytics, Error> {
        return paymentService.getPaymentAnalytics()
    }
    
    /// Get spending by category
    func getSpendingByCategory() -> AnyPublisher<[CategorySpending], Error> {
        return paymentService.getSpendingByCategory()
    }
    
    // MARK: - Helper Methods
    
    /// Check if amount is valid
    var isValidAmount: Bool {
        guard let amount = Double(paymentAmount) else { return false }
        return amount > 0 && amount <= 100000
    }
    
    /// Get formatted amount
    var formattedAmount: String {
        guard let amount = Double(paymentAmount) else { return "N$0.00" }
        return formatCurrency(amount)
    }
    
    /// Check if recipient is selected
    var isRecipientSelected: Bool {
        return selectedRecipient != nil
    }
    
    /// Check if form is valid
    var isFormValid: Bool {
        return isValidAmount && isRecipientSelected
    }
}

// MARK: - Supporting Models

struct MoneyRequest: Codable {
    let amount: Double
    let currency: String
    let recipient: PaymentRecipient
    let description: String
    let reference: String
}

struct MoneyRequestResponse: Codable {
    let requestId: UUID
    let status: String
    let message: String
    let expiresAt: Date
}
