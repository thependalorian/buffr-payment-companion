//
//  SavingsViewModel.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import Combine

class SavingsViewModel: ObservableObject {
    @Published var totalSavings: Double = 0.0
    @Published var monthlySavings: Double = 0.0
    @Published var savingsProgress: Double = 0.0
    @Published var savingsGoals: [SavingsGoal] = []
    @Published var recentTransactions: [SavingsTransaction] = []
    @Published var aiInsight: AIInsight?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let savingsService: SavingsService
    private let aiService: AIService
    
    init(savingsService: SavingsService = SavingsService(), aiService: AIService = AIService()) {
        self.savingsService = savingsService
        self.aiService = aiService
    }
    
    // MARK: - Public Methods
    
    func loadSavingsData() {
        isLoading = true
        
        // Load savings goals
        savingsService.getSavingsGoals()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] goals in
                    self?.savingsGoals = goals
                    self?.calculateTotalSavings()
                }
            )
            .store(in: &cancellables)
        
        // Load recent transactions
        savingsService.getRecentTransactions()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] transactions in
                    self?.recentTransactions = transactions
                    self?.calculateMonthlySavings()
                }
            )
            .store(in: &cancellables)
        
        // Load AI insights
        loadAIInsights()
    }
    
    func addMoneyToSavings() {
        // Implementation for adding money to savings
        // This would typically open a modal or navigate to a transfer screen
    }
    
    func setupAutoSave() {
        // Implementation for setting up automatic savings
        // This would typically open a modal for auto-save configuration
    }
    
    func createSavingsGoal(_ goal: SavingsGoalRequest) {
        savingsService.createSavingsGoal(goal)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] newGoal in
                    self?.savingsGoals.append(newGoal)
                    self?.loadAIInsights()
                }
            )
            .store(in: &cancellables)
    }
    
    func updateSavingsGoal(_ goal: SavingsGoal) {
        savingsService.updateSavingsGoal(goal)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] updatedGoal in
                    if let index = self?.savingsGoals.firstIndex(where: { $0.id == updatedGoal.id }) {
                        self?.savingsGoals[index] = updatedGoal
                    }
                    self?.loadAIInsights()
                }
            )
            .store(in: &cancellables)
    }
    
    func deleteSavingsGoal(_ goal: SavingsGoal) {
        savingsService.deleteSavingsGoal(goal.id)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.savingsGoals.removeAll { $0.id == goal.id }
                    self?.loadAIInsights()
                }
            )
            .store(in: &cancellables)
    }
    
    func addTransaction(_ transaction: SavingsTransactionRequest) {
        savingsService.addTransaction(transaction)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] newTransaction in
                    self?.recentTransactions.insert(newTransaction, at: 0)
                    self?.calculateMonthlySavings()
                    self?.loadAIInsights()
                }
            )
            .store(in: &cancellables)
    }
    
    // MARK: - Private Methods
    
    private func calculateTotalSavings() {
        totalSavings = savingsGoals.reduce(0) { $0 + $1.currentAmount }
    }
    
    private func calculateMonthlySavings() {
        let calendar = Calendar.current
        let now = Date()
        let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? now
        
        monthlySavings = recentTransactions
            .filter { $0.date >= startOfMonth && $0.type == .deposit }
            .reduce(0) { $0 + $1.amount }
        
        // Calculate progress towards monthly goal
        let monthlyGoal = 1000.0 // This could be configurable
        savingsProgress = min(monthlySavings / monthlyGoal, 1.0)
    }
    
    private func loadAIInsights() {
        let context = SavingsContext(
            totalSavings: totalSavings,
            monthlySavings: monthlySavings,
            goals: savingsGoals,
            recentTransactions: recentTransactions
        )
        
        aiService.getSavingsInsights(context: context)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] insight in
                    self?.aiInsight = insight
                }
            )
            .store(in: &cancellables)
    }
}

// MARK: - Supporting Models

struct SavingsGoalRequest: Codable {
    let name: String
    let targetAmount: Double
    let targetDate: Date
    let category: String
    let priority: Priority
    let description: String?
    
    enum CodingKeys: String, CodingKey {
        case name
        case targetAmount = "target_amount"
        case targetDate = "target_date"
        case category, priority, description
    }
}

struct SavingsTransactionRequest: Codable {
    let amount: Double
    let type: TransactionType
    let description: String
    let goalId: String?
    
    enum CodingKeys: String, CodingKey {
        case amount, type, description
        case goalId = "goal_id"
    }
}

struct SavingsContext: Codable {
    let totalSavings: Double
    let monthlySavings: Double
    let goals: [SavingsGoal]
    let recentTransactions: [SavingsTransaction]
    
    enum CodingKeys: String, CodingKey {
        case totalSavings = "total_savings"
        case monthlySavings = "monthly_savings"
        case goals
        case recentTransactions = "recent_transactions"
    }
}

// MARK: - Savings Service

class SavingsService: ObservableObject {
    private let apiClient: APIClient
    private var cancellables = Set<AnyCancellable>()
    
    init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }
    
    func getSavingsGoals() -> AnyPublisher<[SavingsGoal], Error> {
        return apiClient.request(endpoint: .savingsGoals, method: .GET)
            .decode(type: [SavingsGoal].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func createSavingsGoal(_ request: SavingsGoalRequest) -> AnyPublisher<SavingsGoal, Error> {
        return apiClient.request(endpoint: .createSavingsGoal, method: .POST, body: request)
            .decode(type: SavingsGoal.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func updateSavingsGoal(_ goal: SavingsGoal) -> AnyPublisher<SavingsGoal, Error> {
        return apiClient.request(endpoint: .updateSavingsGoal(goal.id), method: .PUT, body: goal)
            .decode(type: SavingsGoal.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func deleteSavingsGoal(_ goalId: String) -> AnyPublisher<Void, Error> {
        return apiClient.request(endpoint: .deleteSavingsGoal(goalId), method: .DELETE)
            .eraseToAnyPublisher()
    }
    
    func getRecentTransactions() -> AnyPublisher<[SavingsTransaction], Error> {
        return apiClient.request(endpoint: .savingsTransactions, method: .GET)
            .decode(type: [SavingsTransaction].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func addTransaction(_ request: SavingsTransactionRequest) -> AnyPublisher<SavingsTransaction, Error> {
        return apiClient.request(endpoint: .addSavingsTransaction, method: .POST, body: request)
            .decode(type: SavingsTransaction.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
}

// MARK: - API Endpoints Extension

extension APIEndpoint {
    static let savingsGoals = APIEndpoint(path: "/api/v1/savings/goals")
    static let createSavingsGoal = APIEndpoint(path: "/api/v1/savings/goals")
    static let updateSavingsGoal = { (goalId: String) in
        APIEndpoint(path: "/api/v1/savings/goals/\(goalId)")
    }
    static let deleteSavingsGoal = { (goalId: String) in
        APIEndpoint(path: "/api/v1/savings/goals/\(goalId)")
    }
    static let savingsTransactions = APIEndpoint(path: "/api/v1/savings/transactions")
    static let addSavingsTransaction = APIEndpoint(path: "/api/v1/savings/transactions")
}
