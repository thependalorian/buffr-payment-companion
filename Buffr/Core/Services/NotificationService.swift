//
//  NotificationService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Handles push notifications, local notifications, and notification management
//

import Foundation
import UserNotifications
import UIKit

class NotificationService: NSObject, ObservableObject {
    static let shared = NotificationService()
    
    @Published var isAuthorized = false
    @Published var pendingNotifications: [UNNotificationRequest] = []
    
    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    // MARK: - Authorization
    
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound, .provisional]
            )
            
            await MainActor.run {
                self.isAuthorized = granted
            }
            
            if granted {
                await registerForRemoteNotifications()
            }
            
            return granted
        } catch {
            print("Notification authorization error: \(error)")
            return false
        }
    }
    
    private func registerForRemoteNotifications() async {
        await MainActor.run {
            UIApplication.shared.registerForRemoteNotifications()
        }
    }
    
    // MARK: - Local Notifications
    
    func scheduleLocalNotification(
        title: String,
        body: String,
        identifier: String,
        timeInterval: TimeInterval = 1.0,
        repeats: Bool = false
    ) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.badge = 1
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: timeInterval,
            repeats: repeats
        )
        
        let request = UNNotificationRequest(
            identifier: identifier,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    func scheduleTransactionNotification(
        amount: Double,
        type: TransactionType,
        recipient: String? = nil
    ) {
        let title = type == .credit ? "Money Received" : "Payment Sent"
        let body = type == .credit 
            ? "You received N$\(String(format: "%.2f", amount))"
            : "You sent N$\(String(format: "%.2f", amount)) to \(recipient ?? "recipient")"
        
        let identifier = "transaction_\(Date().timeIntervalSince1970)"
        scheduleLocalNotification(
            title: title,
            body: body,
            identifier: identifier
        )
    }
    
    func scheduleBillPaymentNotification(
        billType: BillType,
        amount: Double,
        dueDate: Date
    ) {
        let title = "Bill Payment Reminder"
        let body = "Your \(billType.rawValue) bill of N$\(String(format: "%.2f", amount)) is due on \(DateFormatter.shortDate.string(from: dueDate))"
        
        let identifier = "bill_reminder_\(billType.rawValue)_\(Date().timeIntervalSince1970)"
        scheduleLocalNotification(
            title: title,
            body: body,
            identifier: identifier
        )
    }
    
    func scheduleLoanReminderNotification(
        amount: Double,
        dueDate: Date
    ) {
        let title = "Loan Payment Due"
        let body = "Your loan payment of N$\(String(format: "%.2f", amount)) is due on \(DateFormatter.shortDate.string(from: dueDate))"
        
        let identifier = "loan_reminder_\(Date().timeIntervalSince1970)"
        scheduleLocalNotification(
            title: title,
            body: body,
            identifier: identifier
        )
    }
    
    func scheduleSecurityNotification(
        title: String,
        body: String
    ) {
        let identifier = "security_\(Date().timeIntervalSince1970)"
        scheduleLocalNotification(
            title: title,
            body: body,
            identifier: identifier
        )
    }
    
    // MARK: - Notification Management
    
    func cancelNotification(withIdentifier identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    func getPendingNotifications() async {
        let requests = await UNUserNotificationCenter.current().pendingNotificationRequests()
        await MainActor.run {
            self.pendingNotifications = requests
        }
    }
    
    // MARK: - Badge Management
    
    func updateBadgeCount(_ count: Int) {
        UNUserNotificationCenter.current().setBadgeCount(count)
    }
    
    func clearBadge() {
        UNUserNotificationCenter.current().setBadgeCount(0)
    }
    
    // MARK: - Notification Categories
    
    func setupNotificationCategories() {
        // Transaction category
        let transactionCategory = UNNotificationCategory(
            identifier: "TRANSACTION",
            actions: [
                UNNotificationAction(
                    identifier: "VIEW_TRANSACTION",
                    title: "View Details",
                    options: [.foreground]
                ),
                UNNotificationAction(
                    identifier: "DISMISS",
                    title: "Dismiss",
                    options: []
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        // Bill payment category
        let billCategory = UNNotificationCategory(
            identifier: "BILL_PAYMENT",
            actions: [
                UNNotificationAction(
                    identifier: "PAY_NOW",
                    title: "Pay Now",
                    options: [.foreground]
                ),
                UNNotificationAction(
                    identifier: "REMIND_LATER",
                    title: "Remind Later",
                    options: []
                )
            ],
            intentIdentifiers: [],
            options: []
        )
        
        // Security category
        let securityCategory = UNNotificationCategory(
            identifier: "SECURITY",
            actions: [
                UNNotificationAction(
                    identifier: "VIEW_SECURITY",
                    title: "View Details",
                    options: [.foreground]
                ),
                UNNotificationAction(
                    identifier: "DISMISS",
                    title: "Dismiss",
                    options: []
                )
            ],
            intentIdentifiers: [],
            options: [.customDismissAction]
        )
        
        UNUserNotificationCenter.current().setNotificationCategories([
            transactionCategory,
            billCategory,
            securityCategory
        ])
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationService: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        
        switch response.actionIdentifier {
        case "VIEW_TRANSACTION":
            handleTransactionNotification(userInfo: userInfo)
        case "PAY_NOW":
            handleBillPaymentNotification(userInfo: userInfo)
        case "VIEW_SECURITY":
            handleSecurityNotification(userInfo: userInfo)
        case "REMIND_LATER":
            handleRemindLater(userInfo: userInfo)
        default:
            break
        }
        
        completionHandler()
    }
    
    private func handleTransactionNotification(userInfo: [AnyHashable: Any]) {
        // Navigate to transaction details
        NotificationCenter.default.post(
            name: .navigateToTransaction,
            object: nil,
            userInfo: userInfo
        )
    }
    
    private func handleBillPaymentNotification(userInfo: [AnyHashable: Any]) {
        // Navigate to bill payment
        NotificationCenter.default.post(
            name: .navigateToBillPayment,
            object: nil,
            userInfo: userInfo
        )
    }
    
    private func handleSecurityNotification(userInfo: [AnyHashable: Any]) {
        // Navigate to security settings
        NotificationCenter.default.post(
            name: .navigateToSecurity,
            object: nil,
            userInfo: userInfo
        )
    }
    
    private func handleRemindLater(userInfo: [AnyHashable: Any]) {
        // Schedule reminder for later
        if let billType = userInfo["billType"] as? String,
           let amount = userInfo["amount"] as? Double {
            scheduleBillPaymentNotification(
                billType: BillType(rawValue: billType) ?? .electricity,
                amount: amount,
                dueDate: Date().addingTimeInterval(3600) // 1 hour later
            )
        }
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let navigateToTransaction = Notification.Name("navigateToTransaction")
    static let navigateToBillPayment = Notification.Name("navigateToBillPayment")
    static let navigateToSecurity = Notification.Name("navigateToSecurity")
}

// MARK: - DateFormatter Extension

extension DateFormatter {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter
    }()
}
