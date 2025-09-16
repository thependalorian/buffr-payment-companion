//
//  InviteFriendsViewModel.swift
//  Buffr
//
//  Created by George Nekwaya on 2025-01-27.
//  Copyright © 2025 Buffr Inc. All rights reserved.
//

import Foundation
import Combine
import MessageUI

class InviteFriendsViewModel: ObservableObject {
    @Published var totalPointsEarned: Int = 0
    @Published var invitedFriendsCount: Int = 0
    @Published var currentUserId: String = ""
    @Published var referralCode: String = ""
    @Published var inviteMessage: String = ""
    @Published var availableRewards: [InviteReward] = []
    @Published var nextReward: InviteReward?
    @Published var invitedFriends: [InvitedFriend] = []
    @Published var leaderboard: [LeaderboardUser] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let inviteService: InviteFriendsService
    private let buffrPointsService: BuffrPointsService
    
    init(inviteService: InviteFriendsService = InviteFriendsService(), 
         buffrPointsService: BuffrPointsService = BuffrPointsService()) {
        self.inviteService = inviteService
        self.buffrPointsService = buffrPointsService
    }
    
    // MARK: - Public Methods
    
    func loadInviteData() {
        isLoading = true
        
        // Load user's referral code
        inviteService.getReferralCode()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] referralData in
                    self?.referralCode = referralData.code
                    self?.currentUserId = referralData.userId
                    self?.inviteMessage = self?.generateInviteMessage(code: referralData.code) ?? ""
                }
            )
            .store(in: &cancellables)
        
        // Load rewards
        loadRewards()
        
        // Load invited friends
        loadInvitedFriends()
        
        // Load leaderboard
        loadLeaderboard()
    }
    
    func inviteFriend(_ request: InviteFriendRequest) {
        inviteService.inviteFriend(request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] result in
                    self?.invitedFriends.append(result.friend)
                    self?.invitedFriendsCount += 1
                    self?.updateRewards()
                }
            )
            .store(in: &cancellables)
    }
    
    func sendSMSInvite(to phoneNumber: String, message: String) {
        let request = InviteFriendRequest(
            method: .sms,
            recipient: phoneNumber,
            message: message,
            referralCode: referralCode
        )
        
        inviteFriend(request)
    }
    
    func sendEmailInvite(to email: String, subject: String, message: String) {
        let request = InviteFriendRequest(
            method: .email,
            recipient: email,
            message: message,
            referralCode: referralCode
        )
        
        inviteFriend(request)
    }
    
    func shareInvite() {
        // This will be handled by the ShareSheet
    }
    
    func generateQRCode() -> String {
        return "buffr://invite?code=\(referralCode)"
    }
    
    func copyReferralLink() {
        UIPasteboard.general.string = "https://buffr.app/invite?code=\(referralCode)"
    }
    
    // MARK: - Private Methods
    
    private func loadRewards() {
        inviteService.getAvailableRewards()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] rewards in
                    self?.availableRewards = rewards
                    self?.updateRewards()
                }
            )
            .store(in: &cancellables)
    }
    
    private func loadInvitedFriends() {
        inviteService.getInvitedFriends()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] friends in
                    self?.invitedFriends = friends
                    self?.invitedFriendsCount = friends.count
                    self?.totalPointsEarned = friends.reduce(0) { $0 + $1.pointsEarned }
                    self?.updateRewards()
                }
            )
            .store(in: &cancellables)
    }
    
    private func loadLeaderboard() {
        inviteService.getLeaderboard()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] leaderboard in
                    self?.leaderboard = leaderboard
                }
            )
            .store(in: &cancellables)
    }
    
    private func updateRewards() {
        // Find the next reward to unlock
        nextReward = availableRewards.first { reward in
            !reward.isUnlocked && invitedFriendsCount < reward.requiredInvites
        }
    }
    
    private func generateInviteMessage(code: String) -> String {
        return """
        🎉 Join me on Buffr - Your AI-powered financial companion!
        
        Get N$50 welcome bonus + earn Buffr Points for every transaction!
        
        Download now: https://buffr.app/invite?code=\(code)
        
        #BuffrApp #FinancialFreedom #AIFinance
        """
    }
}

// MARK: - Supporting Models

struct ReferralData: Codable {
    let userId: String
    let code: String
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case code, createdAt = "created_at"
    }
}

struct InviteFriendRequest: Codable {
    let method: InviteMethod
    let recipient: String
    let message: String
    let referralCode: String
    
    enum CodingKeys: String, CodingKey {
        case method, recipient, message
        case referralCode = "referral_code"
    }
}

struct InviteResult: Codable {
    let friend: InvitedFriend
    let pointsAwarded: Int
    let message: String
    
    enum CodingKeys: String, CodingKey {
        case friend
        case pointsAwarded = "points_awarded"
        case message
    }
}

// MARK: - Invite Friends Service

class InviteFriendsService: ObservableObject {
    private let apiClient: APIClient
    private var cancellables = Set<AnyCancellable>()
    
    init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }
    
    func getReferralCode() -> AnyPublisher<ReferralData, Error> {
        return apiClient.request(endpoint: .getReferralCode, method: .GET)
            .decode(type: ReferralData.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func getAvailableRewards() -> AnyPublisher<[InviteReward], Error> {
        return apiClient.request(endpoint: .getInviteRewards, method: .GET)
            .decode(type: [InviteReward].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func getInvitedFriends() -> AnyPublisher<[InvitedFriend], Error> {
        return apiClient.request(endpoint: .getInvitedFriends, method: .GET)
            .decode(type: [InvitedFriend].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func getLeaderboard() -> AnyPublisher<[LeaderboardUser], Error> {
        return apiClient.request(endpoint: .getInviteLeaderboard, method: .GET)
            .decode(type: [LeaderboardUser].self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func inviteFriend(_ request: InviteFriendRequest) -> AnyPublisher<InviteResult, Error> {
        return apiClient.request(endpoint: .inviteFriend, method: .POST, body: request)
            .decode(type: InviteResult.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
    
    func trackInviteClick(_ referralCode: String) -> AnyPublisher<Void, Error> {
        let request = TrackInviteClickRequest(referralCode: referralCode)
        return apiClient.request(endpoint: .trackInviteClick, method: .POST, body: request)
            .eraseToAnyPublisher()
    }
    
    func trackInviteSignup(_ referralCode: String, userId: String) -> AnyPublisher<InviteResult, Error> {
        let request = TrackInviteSignupRequest(referralCode: referralCode, userId: userId)
        return apiClient.request(endpoint: .trackInviteSignup, method: .POST, body: request)
            .decode(type: InviteResult.self, decoder: JSONDecoder())
            .eraseToAnyPublisher()
    }
}

struct TrackInviteClickRequest: Codable {
    let referralCode: String
    
    enum CodingKeys: String, CodingKey {
        case referralCode = "referral_code"
    }
}

struct TrackInviteSignupRequest: Codable {
    let referralCode: String
    let userId: String
    
    enum CodingKeys: String, CodingKey {
        case referralCode = "referral_code"
        case userId = "user_id"
    }
}

// MARK: - API Endpoints Extension

extension APIEndpoint {
    static let getReferralCode = APIEndpoint(path: "/api/v1/invite/referral-code")
    static let getInviteRewards = APIEndpoint(path: "/api/v1/invite/rewards")
    static let getInvitedFriends = APIEndpoint(path: "/api/v1/invite/friends")
    static let getInviteLeaderboard = APIEndpoint(path: "/api/v1/invite/leaderboard")
    static let inviteFriend = APIEndpoint(path: "/api/v1/invite/send")
    static let trackInviteClick = APIEndpoint(path: "/api/v1/invite/track-click")
    static let trackInviteSignup = APIEndpoint(path: "/api/v1/invite/track-signup")
}
