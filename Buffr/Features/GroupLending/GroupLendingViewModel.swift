//
//  GroupLendingViewModel.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import Combine

class GroupLendingViewModel: ObservableObject {
    @Published var totalGroupSavings: Double = 0.0
    @Published var activeGroupsCount: Int = 0
    @Published var myGroups: [LendingGroup] = []
    @Published var availableGroups: [LendingGroup] = []
    @Published var recentActivity: [GroupActivity] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let groupLendingService: GroupLendingService
    
    init(groupLendingService: GroupLendingService = GroupLendingService()) {
        self.groupLendingService = groupLendingService
    }
    
    // MARK: - Public Methods
    
    func loadGroupLendingData() {
        isLoading = true
        
        // Load user's groups
        groupLendingService.getMyGroups()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] groups in
                    self?.myGroups = groups
                    self?.activeGroupsCount = groups.count
                    self?.calculateTotalSavings()
                }
            )
            .store(in: &cancellables)
        
        // Load available groups
        groupLendingService.getAvailableGroups()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] groups in
                    self?.availableGroups = groups
                }
            )
            .store(in: &cancellables)
        
        // Load recent activity
        groupLendingService.getRecentActivity()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] activity in
                    self?.recentActivity = activity
                }
            )
            .store(in: &cancellables)
    }
    
    func createGroup(_ request: CreateGroupRequest) {
        groupLendingService.createGroup(request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] newGroup in
                    self?.myGroups.append(newGroup)
                    self?.activeGroupsCount += 1
                }
            )
            .store(in: &cancellables)
    }
    
    func joinGroup(_ groupId: String) {
        groupLendingService.joinGroup(groupId)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] group in
                    self?.myGroups.append(group)
                    self?.availableGroups.removeAll { $0.id == groupId }
                    self?.activeGroupsCount += 1
                }
            )
            .store(in: &cancellables)
    }
    
    func leaveGroup(_ groupId: String) {
        groupLendingService.leaveGroup(groupId)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.myGroups.removeAll { $0.id == groupId }
                    self?.activeGroupsCount -= 1
                    self?.calculateTotalSavings()
                }
            )
            .store(in: &cancellables)
    }
    
    func makeGroupPayment(_ request: GroupPaymentRequest) {
        groupLendingService.makePayment(request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] payment in
                    // Update group data
                    if let index = self?.myGroups.firstIndex(where: { $0.id == request.groupId }) {
                        self?.myGroups[index].totalSavings += request.amount
                    }
                    self?.calculateTotalSavings()
                }
            )
            .store(in: &cancellables)
    }
    
    func makeGroupPayment() {
        // This would typically open a modal for payment selection
        // For now, we'll just show an error message
        errorMessage = "Payment functionality coming soon"
    }
    
    // MARK: - Private Methods
    
    private func calculateTotalSavings() {
        totalGroupSavings = myGroups.reduce(0) { $0 + $1.totalSavings }
    }
}

// MARK: - Supporting Models

struct LendingGroup: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let memberCount: Int
    let maxMembers: Int
    let monthlyContribution: Double
    let totalSavings: Double
    let currentRound: Int
    let roundProgress: Double
    let nextPaymentDate: Date
    let status: GroupStatus
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, description
        case memberCount = "member_count"
        case maxMembers = "max_members"
        case monthlyContribution = "monthly_contribution"
        case totalSavings = "total_savings"
        case currentRound = "current_round"
        case roundProgress = "round_progress"
        case nextPaymentDate = "next_payment_date"
        case status
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

enum GroupStatus: String, Codable, CaseIterable {
    case active = "active"
    case full = "full"
    case completed = "completed"
    case suspended = "suspended"
    
    var displayName: String {
        switch self {
        case .active: return "Active"
        case .full: return "Full"
        case .completed: return "Completed"
        case .suspended: return "Suspended"
        }
    }
}

struct GroupActivity: Codable, Identifiable {
    let id: String
    let groupId: String
    let type: ActivityType
    let description: String
    let amount: Double?
    let date: Date
    let userId: String
    let userName: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case groupId = "group_id"
        case type, description, amount, date
        case userId = "user_id"
        case userName = "user_name"
    }
}

enum ActivityType: String, Codable, CaseIterable {
    case payment = "payment"
    case join = "join"
    case leave = "leave"
    case loan = "loan"
    case repayment = "repayment"
    case groupCreated = "group_created"
    case roundCompleted = "round_completed"
    
    var displayName: String {
        switch self {
        case .payment: return "Payment"
        case .join: return "Joined"
        case .leave: return "Left"
        case .loan: return "Loan"
        case .repayment: return "Repayment"
        case .groupCreated: return "Group Created"
        case .roundCompleted: return "Round Completed"
        }
    }
    
    var icon: String {
        switch self {
        case .payment: return "creditcard.fill"
        case .join: return "person.badge.plus"
        case .leave: return "person.badge.minus"
        case .loan: return "banknote.fill"
        case .repayment: return "arrow.clockwise.circle.fill"
        case .groupCreated: return "person.3.fill"
        case .roundCompleted: return "checkmark.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .payment: return .green
        case .join: return .blue
        case .leave: return .red
        case .loan: return .orange
        case .repayment: return .green
        case .groupCreated: return .blue
        case .roundCompleted: return .green
        }
    }
}

struct CreateGroupRequest: Codable {
    let name: String
    let description: String
    let maxMembers: Int
    let monthlyContribution: Double
    let startDate: Date
    let duration: Int // in months
    
    enum CodingKeys: String, CodingKey {
        case name, description
        case maxMembers = "max_members"
        case monthlyContribution = "monthly_contribution"
        case startDate = "start_date"
        case duration
    }
}

struct GroupPaymentRequest: Codable {
    let groupId: String
    let amount: Double
    let description: String?
    
    enum CodingKeys: String, CodingKey {
        case groupId = "group_id"
        case amount, description
    }
}

// MARK: - Group Lending Service

class GroupLendingService: ObservableObject {
    private let apiClient: APIClient
    private var cancellables = Set<AnyCancellable>()
    
    init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }
    
    func getMyGroups() -> AnyPublisher<[LendingGroup], Error> {
        return apiClient.request(endpoint: .myGroups, method: .GET)
            .decode(type: [LendingGroup].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func getAvailableGroups() -> AnyPublisher<[LendingGroup], Error> {
        return apiClient.request(endpoint: .availableGroups, method: .GET)
            .decode(type: [LendingGroup].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func createGroup(_ request: CreateGroupRequest) -> AnyPublisher<LendingGroup, Error> {
        return apiClient.request(endpoint: .createGroup, method: .POST, body: request)
            .decode(type: LendingGroup.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func joinGroup(_ groupId: String) -> AnyPublisher<LendingGroup, Error> {
        return apiClient.request(endpoint: .joinGroup(groupId), method: .POST)
            .decode(type: LendingGroup.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func leaveGroup(_ groupId: String) -> AnyPublisher<Void, Error> {
        return apiClient.request(endpoint: .leaveGroup(groupId), method: .POST)
            .eraseToAnyPublisher()
    }
    
    func makePayment(_ request: GroupPaymentRequest) -> AnyPublisher<GroupPayment, Error> {
        return apiClient.request(endpoint: .makeGroupPayment, method: .POST, body: request)
            .decode(type: GroupPayment.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func getRecentActivity() -> AnyPublisher<[GroupActivity], Error> {
        return apiClient.request(endpoint: .groupActivity, method: .GET)
            .decode(type: [GroupActivity].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
}

struct GroupPayment: Codable, Identifiable {
    let id: String
    let groupId: String
    let amount: Double
    let date: Date
    let status: PaymentStatus
    
    enum CodingKeys: String, CodingKey {
        case id
        case groupId = "group_id"
        case amount, date, status
    }
}

enum PaymentStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case completed = "completed"
    case failed = "failed"
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .completed: return "Completed"
        case .failed: return "Failed"
        }
    }
}

// MARK: - API Endpoints Extension

extension APIEndpoint {
    static let myGroups = APIEndpoint(path: "/api/v1/group-lending/my-groups")
    static let availableGroups = APIEndpoint(path: "/api/v1/group-lending/available-groups")
    static let createGroup = APIEndpoint(path: "/api/v1/group-lending/groups")
    static let joinGroup = { (groupId: String) in
        APIEndpoint(path: "/api/v1/group-lending/groups/\(groupId)/join")
    }
    static let leaveGroup = { (groupId: String) in
        APIEndpoint(path: "/api/v1/group-lending/groups/\(groupId)/leave")
    }
    static let makeGroupPayment = APIEndpoint(path: "/api/v1/group-lending/payments")
    static let groupActivity = APIEndpoint(path: "/api/v1/group-lending/activity")
}
