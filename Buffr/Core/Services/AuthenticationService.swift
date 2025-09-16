//
//  AuthenticationService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-14.
//  Authentication Service for Buffr with demo mode support
//

import Foundation
import Combine

class AuthenticationService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: UserInfo?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        // Demo mode - simulate authenticated user
        setupDemoUser()
    }
    
    private func setupDemoUser() {
        let demoUser = UserInfo(
            id: "demo_user_123",
            email: "demo@buffr.com",
            firstName: "John",
            lastName: "Doe",
            phoneNumber: "+264811234567",
            isVerified: true,
            profileImage: nil,
            dateOfBirth: "1990-01-01",
            address: AddressInfo(
                street: "123 Independence Avenue",
                city: "Windhoek",
                state: "Khomas",
                country: "Namibia",
                postalCode: "9000"
            ),
            kycStatus: "verified",
            createdAt: "2025-01-01T00:00:00Z",
            lastLoginAt: "2025-01-14T12:00:00Z"
        )
        
        DispatchQueue.main.async {
            self.currentUser = demoUser
            self.isAuthenticated = true
        }
    }
    
    func login(email: String, password: String) -> AnyPublisher<Bool, Error> {
        isLoading = true
        
        return Future<Bool, Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self?.isLoading = false
                // Demo mode - always succeed
                self?.isAuthenticated = true
                promise(.success(true))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func register(email: String, password: String, firstName: String, lastName: String) -> AnyPublisher<Bool, Error> {
        isLoading = true
        
        return Future<Bool, Error> { [weak self] promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self?.isLoading = false
                // Demo mode - always succeed
                self?.isAuthenticated = true
                promise(.success(true))
            }
        }
        .eraseToAnyPublisher()
    }
    
    func logout() {
        isAuthenticated = false
        currentUser = nil
    }
    
    func refreshToken() -> AnyPublisher<Bool, Error> {
        return Future<Bool, Error> { [weak self] promise in
            // Demo mode - always succeed
            promise(.success(true))
        }
        .eraseToAnyPublisher()
    }
}
