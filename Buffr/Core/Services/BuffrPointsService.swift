//
//  BuffrPointsService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-14.
//  Buffr Points Service for gamification with demo mode support
//

import Foundation
import Combine

class BuffrPointsService: ObservableObject {
    @Published var currentPoints = 1250
    @Published var currentLevel = 3
    @Published var levelName = "Financial Explorer"
    @Published var pointsToNextLevel = 250
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        // Initialize with demo data
        loadDemoPoints()
    }
    
    private func loadDemoPoints() {
        // Demo points data
        currentPoints = 1250
        currentLevel = 3
        levelName = "Financial Explorer"
        pointsToNextLevel = 250
    }
    
    func getBuffrPoints() -> AnyPublisher<BuffrPointsResponse, Error> {
        isLoading = true
        
        return Future<BuffrPointsResponse, Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self?.isLoading = false
                
                let response = BuffrPointsResponse(
                    totalPoints: self?.currentPoints ?? 0,
                    level: self?.currentLevel ?? 1,
                    levelName: self?.levelName ?? "Beginner",
                    pointsToNextLevel: self?.pointsToNextLevel ?? 100,
                    recentEarnings: [
                        PointsEarning(
                            id: "earn_1",
                            points: 50,
                            reason: "Completed daily budget check",
                            category: "budgeting",
                            multiplier: 1.0,
                            earnedAt: "2025-01-14T10:00:00Z"
                        ),
                        PointsEarning(
                            id: "earn_2",
                            points: 100,
                            reason: "Made a successful payment",
                            category: "transactions",
                            multiplier: 1.2,
                            earnedAt: "2025-01-14T09:30:00Z"
                        )
                    ],
                    availableRewards: [
                        Reward(
                            id: "reward_1",
                            name: "Fee Waiver",
                            description: "Waive next transaction fee",
                            pointsCost: 500,
                            category: "financial",
                            isAvailable: true,
                            expiryDate: "2025-02-14T23:59:59Z",
                            imageUrl: nil
                        ),
                        Reward(
                            id: "reward_2",
                            name: "Premium Support",
                            description: "Get priority customer support",
                            pointsCost: 1000,
                            category: "service",
                            isAvailable: true,
                            expiryDate: "2025-03-14T23:59:59Z",
                            imageUrl: nil
                        )
                    ],
                    achievements: [
                        Achievement(
                            id: "ach_1",
                            name: "First Payment",
                            description: "Made your first payment",
                            icon: "creditcard.fill",
                            points: 100,
                            isUnlocked: true,
                            unlockedAt: "2025-01-10T14:30:00Z",
                            progress: 1.0
                        ),
                        Achievement(
                            id: "ach_2",
                            name: "Budget Master",
                            description: "Stayed within budget for 7 days",
                            icon: "chart.line.uptrend.xyaxis",
                            points: 200,
                            isUnlocked: false,
                            unlockedAt: nil,
                            progress: 0.6
                        )
                    ]
                )
                
                promise(.success(response))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func earnPoints(points: Int, reason: String, category: String) -> AnyPublisher<Bool, Error> {
        return Future<Bool, Error> { [weak self] promise in
            DispatchQueue.main.async {
                self?.currentPoints += points
                // Check for level up
                self?.checkLevelUp()
                promise(.success(true))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func redeemReward(rewardId: String) -> AnyPublisher<Bool, Error> {
        isLoading = true
        
        return Future<Bool, Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self?.isLoading = false
                // Demo mode - always succeed
                promise(.success(true))
            }
        }
        .eraseToAnyPublisher()
    }
    
    private func checkLevelUp() {
        let pointsForNextLevel = currentLevel * 500 // Demo calculation
        if currentPoints >= pointsForNextLevel {
            currentLevel += 1
            levelName = getLevelName(for: currentLevel)
            pointsToNextLevel = (currentLevel + 1) * 500 - currentPoints
        }
    }
    
    private func getLevelName(for level: Int) -> String {
        switch level {
        case 1: return "Beginner"
        case 2: return "Saver"
        case 3: return "Financial Explorer"
        case 4: return "Budget Master"
        case 5: return "Investment Guru"
        default: return "Financial Expert"
        }
    }
}
