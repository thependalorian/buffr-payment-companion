//
//  BillPaymentService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Handles bill payment processing, bill management, and payment history
//

import Foundation
import Combine

class BillPaymentService: ObservableObject {
    static let shared = BillPaymentService()
    
    @Published var bills: [Bill] = []
    @Published var recentBills: [Bill] = []
    @Published var paymentHistory: [BillPayment] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        loadBills()
        loadPaymentHistory()
    }
    
    // MARK: - Bill Management
    
    func loadBills() {
        isLoading = true
        
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.bills = self.generateSampleBills()
            self.recentBills = Array(self.bills.prefix(5))
            self.isLoading = false
        }
    }
    
    func addBill(_ bill: Bill) {
        bills.append(bill)
        recentBills = Array(bills.prefix(5))
        saveBills()
    }
    
    func updateBill(_ bill: Bill) {
        if let index = bills.firstIndex(where: { $0.id == bill.id }) {
            bills[index] = bill
            recentBills = Array(bills.prefix(5))
            saveBills()
        }
    }
    
    func deleteBill(_ bill: Bill) {
        bills.removeAll { $0.id == bill.id }
        recentBills = Array(bills.prefix(5))
        saveBills()
    }
    
    // MARK: - Bill Payment
    
    func payBill(_ bill: Bill, amount: Double, paymentMethod: PaymentMethod) async -> Bool {
        isLoading = true
        errorMessage = nil
        
        // Validate payment
        guard validatePayment(bill: bill, amount: amount) else {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = "Invalid payment amount"
            }
            return false
        }
        
        // Process payment
        do {
            let payment = try await processPayment(
                bill: bill,
                amount: amount,
                paymentMethod: paymentMethod
            )
            
            await MainActor.run {
                self.paymentHistory.insert(payment, at: 0)
                self.updateBillAfterPayment(bill, payment: payment)
                self.isLoading = false
            }
            
            return true
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            return false
        }
    }
    
    private func validatePayment(bill: Bill, amount: Double) -> Bool {
        guard amount > 0 else { return false }
        guard amount <= bill.amount else { return false }
        return true
    }
    
    private func processPayment(
        bill: Bill,
        amount: Double,
        paymentMethod: PaymentMethod
    ) async throws -> BillPayment {
        // Simulate API call delay
        try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        // Simulate payment processing
        let success = Bool.random() ? true : false
        
        if !success {
            throw BillPaymentError.paymentFailed
        }
        
        return BillPayment(
            id: UUID().uuidString,
            billId: bill.id,
            billType: bill.type,
            amount: amount,
            paymentMethod: paymentMethod,
            status: .completed,
            timestamp: Date(),
            referenceNumber: generateReferenceNumber(),
            fees: calculateFees(amount: amount, paymentMethod: paymentMethod)
        )
    }
    
    private func updateBillAfterPayment(_ bill: Bill, payment: BillPayment) {
        if let index = bills.firstIndex(where: { $0.id == bill.id }) {
            var updatedBill = bills[index]
            updatedBill.amount -= payment.amount
            updatedBill.lastPaymentDate = payment.timestamp
            updatedBill.status = updatedBill.amount <= 0 ? .paid : .pending
            bills[index] = updatedBill
        }
    }
    
    // MARK: - Payment History
    
    func loadPaymentHistory() {
        // Load from local storage or API
        paymentHistory = generateSamplePaymentHistory()
    }
    
    func getPaymentHistory(for billType: BillType) -> [BillPayment] {
        return paymentHistory.filter { $0.billType == billType }
    }
    
    func getPaymentHistory(for dateRange: DateInterval) -> [BillPayment] {
        return paymentHistory.filter { payment in
            dateRange.contains(payment.timestamp)
        }
    }
    
    // MARK: - Bill Types
    
    func getAvailableBillTypes() -> [BillType] {
        return BillType.allCases
    }
    
    func getBillsForType(_ type: BillType) -> [Bill] {
        return bills.filter { $0.type == type }
    }
    
    // MARK: - Auto Pay
    
    func enableAutoPay(for bill: Bill, paymentMethod: PaymentMethod) {
        if let index = bills.firstIndex(where: { $0.id == bill.id }) {
            var updatedBill = bills[index]
            updatedBill.autoPayEnabled = true
            updatedBill.autoPayMethod = paymentMethod
            bills[index] = updatedBill
            saveBills()
        }
    }
    
    func disableAutoPay(for bill: Bill) {
        if let index = bills.firstIndex(where: { $0.id == bill.id }) {
            var updatedBill = bills[index]
            updatedBill.autoPayEnabled = false
            updatedBill.autoPayMethod = nil
            bills[index] = updatedBill
            saveBills()
        }
    }
    
    // MARK: - Reminders
    
    func scheduleBillReminder(for bill: Bill, daysBefore: Int) {
        let reminderDate = bill.dueDate.addingTimeInterval(-TimeInterval(daysBefore * 24 * 60 * 60))
        
        NotificationService.shared.scheduleBillPaymentNotification(
            billType: bill.type,
            amount: bill.amount,
            dueDate: bill.dueDate
        )
    }
    
    // MARK: - Utilities
    
    private func generateReferenceNumber() -> String {
        let timestamp = Int(Date().timeIntervalSince1970)
        let random = Int.random(in: 1000...9999)
        return "BP\(timestamp)\(random)"
    }
    
    private func calculateFees(amount: Double, paymentMethod: PaymentMethod) -> Double {
        switch paymentMethod {
        case .bankAccount:
            return 0.0 // No fees for bank account
        case .creditCard:
            return amount * 0.025 // 2.5% fee
        case .debitCard:
            return amount * 0.015 // 1.5% fee
        case .wallet:
            return amount * 0.01 // 1% fee
        case .cash:
            return 5.0 // Fixed N$5 fee
        }
    }
    
    // MARK: - Data Persistence
    
    private func saveBills() {
        // Save to UserDefaults or Core Data
        if let encoded = try? JSONEncoder().encode(bills) {
            UserDefaults.standard.set(encoded, forKey: "saved_bills")
        }
    }
    
    private func loadSavedBills() {
        if let data = UserDefaults.standard.data(forKey: "saved_bills"),
           let decoded = try? JSONDecoder().decode([Bill].self, from: data) {
            bills = decoded
        }
    }
    
    // MARK: - Sample Data
    
    private func generateSampleBills() -> [Bill] {
        return [
            Bill(
                id: "1",
                type: .electricity,
                provider: "NamPower",
                accountNumber: "1234567890",
                amount: 450.0,
                dueDate: Calendar.current.date(byAdding: .day, value: 5, to: Date()) ?? Date(),
                status: .pending,
                autoPayEnabled: false,
                lastPaymentDate: nil
            ),
            Bill(
                id: "2",
                type: .water,
                provider: "NamWater",
                accountNumber: "0987654321",
                amount: 120.0,
                dueDate: Calendar.current.date(byAdding: .day, value: 10, to: Date()) ?? Date(),
                status: .pending,
                autoPayEnabled: true,
                lastPaymentDate: nil
            ),
            Bill(
                id: "3",
                type: .internet,
                provider: "Telecom Namibia",
                accountNumber: "5555555555",
                amount: 299.0,
                dueDate: Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date(),
                status: .pending,
                autoPayEnabled: false,
                lastPaymentDate: nil
            ),
            Bill(
                id: "4",
                type: .mobile,
                provider: "MTC",
                accountNumber: "0812345678",
                amount: 89.0,
                dueDate: Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date(),
                status: .pending,
                autoPayEnabled: true,
                lastPaymentDate: nil
            ),
            Bill(
                id: "5",
                type: .insurance,
                provider: "Sanlam",
                accountNumber: "INS123456",
                amount: 850.0,
                dueDate: Calendar.current.date(byAdding: .day, value: 15, to: Date()) ?? Date(),
                status: .pending,
                autoPayEnabled: false,
                lastPaymentDate: nil
            )
        ]
    }
    
    private func generateSamplePaymentHistory() -> [BillPayment] {
        return [
            BillPayment(
                id: "1",
                billId: "1",
                billType: .electricity,
                amount: 450.0,
                paymentMethod: .bankAccount,
                status: .completed,
                timestamp: Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date(),
                referenceNumber: "BP1234567890",
                fees: 0.0
            ),
            BillPayment(
                id: "2",
                billId: "2",
                billType: .water,
                amount: 120.0,
                paymentMethod: .wallet,
                status: .completed,
                timestamp: Calendar.current.date(byAdding: .day, value: -25, to: Date()) ?? Date(),
                referenceNumber: "BP1234567891",
                fees: 1.2
            ),
            BillPayment(
                id: "3",
                billId: "3",
                billType: .internet,
                amount: 299.0,
                paymentMethod: .creditCard,
                status: .completed,
                timestamp: Calendar.current.date(byAdding: .day, value: -20, to: Date()) ?? Date(),
                referenceNumber: "BP1234567892",
                fees: 7.48
            )
        ]
    }
}

// MARK: - Bill Payment Error

enum BillPaymentError: LocalizedError {
    case paymentFailed
    case insufficientFunds
    case invalidPaymentMethod
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .paymentFailed:
            return "Payment processing failed. Please try again."
        case .insufficientFunds:
            return "Insufficient funds in your account."
        case .invalidPaymentMethod:
            return "Invalid payment method selected."
        case .networkError:
            return "Network error. Please check your connection."
        }
    }
}
