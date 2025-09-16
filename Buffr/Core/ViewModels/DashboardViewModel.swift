import Foundation
import Combine

/// DashboardViewModel manages the main dashboard state and data
class DashboardViewModel: BaseViewModel {
    // MARK: - Published Properties
    
    @Published var user: User?
    @Published var wallet: Wallet?
    @Published var recentTransactions: [Transaction] = []
    @Published var aiInsights: [AIInsights] = []
    @Published var gamification: Gamification?
    @Published var notifications: [Notification] = []
    @Published var quickActions: [QuickAction] = []
    @Published var financialHealthScore: Double = 0.0
    @Published var monthlySpending: Double = 0.0
    @Published var monthlyIncome: Double = 0.0
    @Published var savingsRate: Double = 0.0
    
    // MARK: - Services
    
    private let walletService: WalletService
    private let paymentService: PaymentService
    private let aiService: AIService
    private let gamificationService: GamificationService
    private let notificationService: NotificationService
    private let analyticsService: AnalyticsService
    
    // MARK: - Initialization
    
    init(
        walletService: WalletService,
        paymentService: PaymentService,
        aiService: AIService,
        gamificationService: GamificationService,
        notificationService: NotificationService,
        analyticsService: AnalyticsService
    ) {
        self.walletService = walletService
        self.paymentService = paymentService
        self.aiService = aiService
        self.gamificationService = gamificationService
        self.notificationService = notificationService
        self.analyticsService = analyticsService
        
        super.init()
        
        setupQuickActions()
        loadDashboardData()
    }
    
    // MARK: - Data Loading
    
    /// Load all dashboard data
    func loadDashboardData() {
        showLoading()
        
        let group = DispatchGroup()
        
        // Load wallet data
        group.enter()
        walletService.fetchWallet { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let wallet):
                    self?.wallet = wallet
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
                group.leave()
            }
        }
        
        // Load recent transactions
        group.enter()
        paymentService.fetchRecentTransactions(limit: 10) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let transactions):
                    self?.recentTransactions = transactions
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
                group.leave()
            }
        }
        
        // Load AI insights
        group.enter()
        aiService.fetchInsights()
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.handleNetworkError(error)
                    }
                    group.leave()
                },
                receiveValue: { [weak self] insights in
                    self?.aiInsights = insights
                }
            )
            .store(in: &cancellables)
        
        // Load gamification data
        group.enter()
        gamificationService.fetchGamificationData { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let gamification):
                    self?.gamification = gamification
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
                group.leave()
            }
        }
        
        // Load notifications
        group.enter()
        notificationService.fetchNotifications(limit: 5) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let notifications):
                    self?.notifications = notifications
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
                group.leave()
            }
        }
        
        // Load financial analytics
        group.enter()
        analyticsService.fetchFinancialHealthScore { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let score):
                    self?.financialHealthScore = score
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
                group.leave()
            }
        }
        
        // Load monthly spending
        group.enter()
        analyticsService.fetchMonthlySpending { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let spending):
                    self?.monthlySpending = spending
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
                group.leave()
            }
        }
        
        // Load monthly income
        group.enter()
        analyticsService.fetchMonthlyIncome { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let income):
                    self?.monthlyIncome = income
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
                group.leave()
            }
        }
        
        // Calculate savings rate
        group.notify(queue: .main) { [weak self] in
            self?.calculateSavingsRate()
            self?.hideLoading()
        }
    }
    
    /// Refresh dashboard data
    func refreshDashboard() {
        loadDashboardData()
    }
    
    // MARK: - Quick Actions
    
    private func setupQuickActions() {
        quickActions = [
            QuickAction(
                id: "send_money",
                title: "Send Money",
                subtitle: "Transfer to friends",
                icon: "arrow.up.right",
                color: "blue",
                action: { [weak self] in
                    self?.navigateToSendMoney()
                }
            ),
            QuickAction(
                id: "request_money",
                title: "Request Money",
                subtitle: "Ask for payment",
                icon: "arrow.down.left",
                color: "green",
                action: { [weak self] in
                    self?.navigateToRequestMoney()
                }
            ),
            QuickAction(
                id: "qr_payment",
                title: "QR Payment",
                subtitle: "Scan to pay",
                icon: "qrcode",
                color: "purple",
                action: { [weak self] in
                    self?.navigateToQRPayment()
                }
            ),
            QuickAction(
                id: "bill_payment",
                title: "Pay Bills",
                subtitle: "Utilities & more",
                icon: "doc.text",
                color: "orange",
                action: { [weak self] in
                    self?.navigateToBillPayment()
                }
            ),
            QuickAction(
                id: "savings",
                title: "Savings",
                subtitle: "Grow your money",
                icon: "piggybank",
                color: "teal",
                action: { [weak self] in
                    self?.navigateToSavings()
                }
            ),
            QuickAction(
                id: "loans",
                title: "Loans",
                subtitle: "Get credit",
                icon: "banknote",
                color: "red",
                action: { [weak self] in
                    self?.navigateToLoans()
                }
            )
        ]
    }
    
    // MARK: - Financial Calculations
    
    private func calculateSavingsRate() {
        guard monthlyIncome > 0 else {
            savingsRate = 0.0
            return
        }
        
        let monthlySavings = monthlyIncome - monthlySpending
        savingsRate = (monthlySavings / monthlyIncome) * 100
    }
    
    /// Get financial health status
    var financialHealthStatus: FinancialHealthStatus {
        switch financialHealthScore {
        case 80...100:
            return .excellent
        case 60..<80:
            return .good
        case 40..<60:
            return .fair
        case 20..<40:
            return .poor
        default:
            return .veryPoor
        }
    }
    
    /// Get savings rate status
    var savingsRateStatus: SavingsRateStatus {
        switch savingsRate {
        case 20...:
            return .excellent
        case 10..<20:
            return .good
        case 5..<10:
            return .fair
        case 0..<5:
            return .poor
        default:
            return .negative
        }
    }
    
    // MARK: - Navigation Actions
    
    private func navigateToSendMoney() {
        // Navigate to send money screen
        // This would typically be handled by a coordinator or navigation service
    }
    
    private func navigateToRequestMoney() {
        // Navigate to request money screen
    }
    
    private func navigateToQRPayment() {
        // Navigate to QR payment screen
    }
    
    private func navigateToBillPayment() {
        // Navigate to bill payment screen
    }
    
    private func navigateToSavings() {
        // Navigate to savings screen
    }
    
    private func navigateToLoans() {
        // Navigate to loans screen
    }
    
    // MARK: - Insight Actions
    
    /// Mark insight as read
    func markInsightAsRead(_ insight: AIInsights) {
        aiService.markInsightAsRead(insightId: insight.id)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.handleNetworkError(error)
                    }
                },
                receiveValue: { [weak self] updatedInsight in
                    if let index = self?.aiInsights.firstIndex(where: { $0.id == insight.id }) {
                        self?.aiInsights[index] = updatedInsight
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    /// Dismiss insight
    func dismissInsight(_ insight: AIInsights) {
        aiService.dismissInsight(insightId: insight.id)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.handleNetworkError(error)
                    }
                },
                receiveValue: { [weak self] updatedInsight in
                    if let index = self?.aiInsights.firstIndex(where: { $0.id == insight.id }) {
                        self?.aiInsights[index] = updatedInsight
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    // MARK: - Notification Actions
    
    /// Mark notification as read
    func markNotificationAsRead(_ notification: Notification) {
        notificationService.markAsRead(notificationId: notification.id) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    if let index = self?.notifications.firstIndex(where: { $0.id == notification.id }) {
                        self?.notifications[index] = notification
                    }
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
            }
        }
    }
    
    /// Clear all notifications
    func clearAllNotifications() {
        notificationService.clearAllNotifications { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success:
                    self?.notifications.removeAll()
                case .failure(let error):
                    self?.handleNetworkError(error)
                }
            }
        }
    }
    
    // MARK: - Analytics
    
    /// Get spending trend
    var spendingTrend: TrendDirection {
        // This would typically be calculated from historical data
        return .stable
    }
    
    /// Get income trend
    var incomeTrend: TrendDirection {
        // This would typically be calculated from historical data
        return .improving
    }
    
    /// Get wallet balance trend
    var walletBalanceTrend: TrendDirection {
        // This would typically be calculated from historical data
        return .improving
    }
}

// MARK: - Supporting Models

struct QuickAction: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let color: String
    let action: () -> Void
}

enum FinancialHealthStatus: String, CaseIterable {
    case excellent = "excellent"
    case good = "good"
    case fair = "fair"
    case poor = "poor"
    case veryPoor = "very_poor"
    
    var displayName: String {
        switch self {
        case .excellent: return "Excellent"
        case .good: return "Good"
        case .fair: return "Fair"
        case .poor: return "Poor"
        case .veryPoor: return "Very Poor"
        }
    }
    
    var color: String {
        switch self {
        case .excellent: return "green"
        case .good: return "blue"
        case .fair: return "yellow"
        case .poor: return "orange"
        case .veryPoor: return "red"
        }
    }
    
    var icon: String {
        switch self {
        case .excellent: return "heart.fill"
        case .good: return "heart"
        case .fair: return "heart.circle"
        case .poor: return "heart.circle.fill"
        case .veryPoor: return "heart.slash"
        }
    }
}

enum SavingsRateStatus: String, CaseIterable {
    case excellent = "excellent"
    case good = "good"
    case fair = "fair"
    case poor = "poor"
    case negative = "negative"
    
    var displayName: String {
        switch self {
        case .excellent: return "Excellent"
        case .good: return "Good"
        case .fair: return "Fair"
        case .poor: return "Poor"
        case .negative: return "Negative"
        }
    }
    
    var color: String {
        switch self {
        case .excellent: return "green"
        case .good: return "blue"
        case .fair: return "yellow"
        case .poor: return "orange"
        case .negative: return "red"
        }
    }
    
    var description: String {
        switch self {
        case .excellent: return "You're saving 20% or more of your income!"
        case .good: return "You're saving 10-20% of your income."
        case .fair: return "You're saving 5-10% of your income."
        case .poor: return "You're saving less than 5% of your income."
        case .negative: return "You're spending more than you earn."
        }
    }
}
