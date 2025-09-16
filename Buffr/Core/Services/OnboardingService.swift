//
//  OnboardingService.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Service for handling onboarding flow including OTP verification and user registration
//

import Foundation
import Combine
import UIKit

class OnboardingService: ObservableObject {
    static let shared = OnboardingService()
    
    @Published var isOnboardingCompleted = false
    @Published var currentUser: OnboardingUser?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let apiService = BuffrAPIService.shared
    private let keychainService = KeychainService.shared
    
    private init() {
        checkOnboardingStatus()
    }
    
    // MARK: - Onboarding Flow
    
    func sendOTP(phoneNumber: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService.sendOTP(phoneNumber: phoneNumber)
            
            await MainActor.run {
                self.isLoading = false
            }
            
            // Store phone number temporarily for verification
            UserDefaults.standard.set(phoneNumber, forKey: "temp_phone_number")
            
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            throw error
        }
    }
    
    func verifyOTP(phoneNumber: String, otp: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await apiService.verifyOTP(phoneNumber: phoneNumber, otp: otp)
            
            await MainActor.run {
                self.isLoading = false
            }
            
            // Store verification status
            UserDefaults.standard.set(true, forKey: "phone_verified")
            UserDefaults.standard.set(phoneNumber, forKey: "verified_phone_number")
            
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            throw error
        }
    }
    
    func completeOnboarding(
        firstName: String,
        lastName: String,
        phoneNumber: String,
        profileImage: UIImage?
    ) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            // Upload profile image if provided
            var profileImageURL: String?
            if let image = profileImage {
                profileImageURL = try await uploadProfileImage(image)
            }
            
            // Create user account
            let userRequest = CreateUserRequest(
                firstName: firstName,
                lastName: lastName,
                phoneNumber: phoneNumber,
                profileImageURL: profileImageURL
            )
            
            let userResponse = try await apiService.createUser(userRequest)
            
            // Create Buffr wallet
            let walletResponse = try await apiService.createBuffrWallet(userId: userResponse.id)
            
            // Store user data
            let user = OnboardingUser(
                id: userResponse.id,
                firstName: firstName,
                lastName: lastName,
                phoneNumber: phoneNumber,
                email: userResponse.email,
                profileImageURL: profileImageURL,
                walletId: walletResponse.id,
                cardNumber: walletResponse.cardNumber,
                isOnboardingCompleted: true
            )
            
            await MainActor.run {
                self.currentUser = user
                self.isOnboardingCompleted = true
                self.isLoading = false
            }
            
            // Save to keychain
            try keychainService.saveUser(user)
            
            // Clear temporary data
            UserDefaults.standard.removeObject(forKey: "temp_phone_number")
            UserDefaults.standard.removeObject(forKey: "phone_verified")
            UserDefaults.standard.set(true, forKey: "onboarding_completed")
            
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            throw error
        }
    }
    
    // MARK: - Profile Image Upload
    
    private func uploadProfileImage(_ image: UIImage) async throws -> String {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw OnboardingError.invalidImage
        }
        
        let response = try await apiService.uploadImage(imageData: imageData, type: .profile)
        return response.imageURL
    }
    
    // MARK: - Onboarding Status
    
    private func checkOnboardingStatus() {
        let isCompleted = UserDefaults.standard.bool(forKey: "onboarding_completed")
        
        if isCompleted {
            // Load user from keychain
            do {
                let user = try keychainService.getUser()
                currentUser = user
                isOnboardingCompleted = true
            } catch {
                // If we can't load user, reset onboarding
                resetOnboarding()
            }
        }
    }
    
    func resetOnboarding() {
        UserDefaults.standard.removeObject(forKey: "onboarding_completed")
        UserDefaults.standard.removeObject(forKey: "temp_phone_number")
        UserDefaults.standard.removeObject(forKey: "phone_verified")
        UserDefaults.standard.removeObject(forKey: "verified_phone_number")
        
        currentUser = nil
        isOnboardingCompleted = false
        
        // Clear keychain
        try? keychainService.clearUser()
    }
    
    // MARK: - User Management
    
    func getCurrentUser() -> OnboardingUser? {
        return currentUser
    }
    
    func updateProfile(firstName: String, lastName: String, profileImage: UIImage?) async throws {
        guard let user = currentUser else {
            throw OnboardingError.userNotFound
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Upload new profile image if provided
            var profileImageURL = user.profileImageURL
            if let image = profileImage {
                profileImageURL = try await uploadProfileImage(image)
            }
            
            // Update user profile
            let updateRequest = UpdateUserRequest(
                firstName: firstName,
                lastName: lastName,
                profileImageURL: profileImageURL
            )
            
            let updatedUser = try await apiService.updateUser(userId: user.id, request: updateRequest)
            
            // Update local user
            let newUser = OnboardingUser(
                id: user.id,
                firstName: firstName,
                lastName: lastName,
                phoneNumber: user.phoneNumber,
                email: user.email,
                profileImageURL: profileImageURL,
                walletId: user.walletId,
                cardNumber: user.cardNumber,
                isOnboardingCompleted: true
            )
            
            await MainActor.run {
                self.currentUser = newUser
                self.isLoading = false
            }
            
            // Save to keychain
            try keychainService.saveUser(newUser)
            
        } catch {
            await MainActor.run {
                self.isLoading = false
                self.errorMessage = error.localizedDescription
            }
            throw error
        }
    }
}

// MARK: - Data Models

struct OnboardingUser: Codable {
    let id: String
    let firstName: String
    let lastName: String
    let phoneNumber: String
    let email: String
    let profileImageURL: String?
    let walletId: String
    let cardNumber: String
    let isOnboardingCompleted: Bool
    
    var displayName: String {
        return "\(firstName) \(lastName)"
    }
    
    var username: String {
        return "\(firstName.lowercased()).\(lastName.lowercased())"
    }
}

struct CreateUserRequest: Codable {
    let firstName: String
    let lastName: String
    let phoneNumber: String
    let profileImageURL: String?
}

struct UpdateUserRequest: Codable {
    let firstName: String
    let lastName: String
    let profileImageURL: String?
}

struct CreateUserResponse: Codable {
    let id: String
    let email: String
    let firstName: String
    let lastName: String
    let phoneNumber: String
    let profileImageURL: String?
    let createdAt: String
}

struct BuffrWalletResponse: Codable {
    let id: String
    let cardNumber: String
    let balance: Double
    let currency: String
    let isActive: Bool
    let createdAt: String
}

struct OTPResponse: Codable {
    let success: Bool
    let message: String
    let expiresAt: String?
}

struct ImageUploadResponse: Codable {
    let imageURL: String
    let imageId: String
}

// MARK: - API Service Extensions

extension BuffrAPIService {
    func sendOTP(phoneNumber: String) async throws -> OTPResponse {
        let request = OTPRequest(phoneNumber: phoneNumber)
        
        // This would make a real API call
        // For demo purposes, we'll simulate success
        return OTPResponse(
            success: true,
            message: "OTP sent successfully",
            expiresAt: ISO8601DateFormatter().string(from: Date().addingTimeInterval(300))
        )
    }
    
    func verifyOTP(phoneNumber: String, otp: String) async throws -> OTPResponse {
        // This would make a real API call
        // For demo purposes, we'll simulate success for any 6-digit OTP
        guard otp.count == 6 && otp.allSatisfy({ $0.isNumber }) else {
            throw OnboardingError.invalidOTP
        }
        
        return OTPResponse(
            success: true,
            message: "OTP verified successfully",
            expiresAt: nil
        )
    }
    
    func createUser(_ request: CreateUserRequest) async throws -> CreateUserResponse {
        // This would make a real API call
        // For demo purposes, we'll simulate user creation
        let userId = UUID().uuidString
        let email = "\(request.firstName.lowercased()).\(request.lastName.lowercased())@bfr"
        
        return CreateUserResponse(
            id: userId,
            email: email,
            firstName: request.firstName,
            lastName: request.lastName,
            phoneNumber: request.phoneNumber,
            profileImageURL: request.profileImageURL,
            createdAt: ISO8601DateFormatter().string(from: Date())
        )
    }
    
    func createBuffrWallet(userId: String) async throws -> BuffrWalletResponse {
        // This would make a real API call
        // For demo purposes, we'll simulate wallet creation
        let walletId = UUID().uuidString
        let cardNumber = generateCardNumber()
        
        return BuffrWalletResponse(
            id: walletId,
            cardNumber: cardNumber,
            balance: 0.0,
            currency: "NAD",
            isActive: true,
            createdAt: ISO8601DateFormatter().string(from: Date())
        )
    }
    
    func updateUser(userId: String, request: UpdateUserRequest) async throws -> CreateUserResponse {
        // This would make a real API call
        // For demo purposes, we'll simulate user update
        return CreateUserResponse(
            id: userId,
            email: "\(request.firstName.lowercased()).\(request.lastName.lowercased())@bfr",
            firstName: request.firstName,
            lastName: request.lastName,
            phoneNumber: "+264123456789", // This would come from existing user
            profileImageURL: request.profileImageURL,
            createdAt: ISO8601DateFormatter().string(from: Date())
        )
    }
    
    func uploadImage(imageData: Data, type: ImageType) async throws -> ImageUploadResponse {
        // This would make a real API call to upload image
        // For demo purposes, we'll simulate image upload
        let imageId = UUID().uuidString
        let imageURL = "https://api.buffr.com/images/\(imageId).jpg"
        
        return ImageUploadResponse(
            imageURL: imageURL,
            imageId: imageId
        )
    }
    
    private func generateCardNumber() -> String {
        // Generate a realistic-looking card number
        let firstFour = "4756"
        let lastFour = String(Int.random(in: 1000...9999))
        return "\(firstFour) .... .... \(lastFour)"
    }
}

// MARK: - Supporting Types

struct OTPRequest: Codable {
    let phoneNumber: String
}

enum ImageType: String, Codable {
    case profile = "profile"
    case receipt = "receipt"
    case document = "document"
}

// MARK: - Error Types

enum OnboardingError: LocalizedError {
    case invalidOTP
    case invalidImage
    case userNotFound
    case phoneNotVerified
    case onboardingIncomplete
    case networkError
    case serverError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidOTP:
            return "Invalid OTP code. Please check and try again."
        case .invalidImage:
            return "Invalid image format. Please select a valid image."
        case .userNotFound:
            return "User not found. Please complete onboarding first."
        case .phoneNotVerified:
            return "Phone number not verified. Please verify your phone number first."
        case .onboardingIncomplete:
            return "Onboarding not completed. Please complete the setup process."
        case .networkError:
            return "Network error. Please check your connection and try again."
        case .serverError(let message):
            return "Server error: \(message)"
        }
    }
}

// MARK: - Keychain Service

class KeychainService {
    static let shared = KeychainService()
    
    private let service = "com.buffr.app"
    private let userKey = "current_user"
    
    private init() {}
    
    func saveUser(_ user: OnboardingUser) throws {
        let data = try JSONEncoder().encode(user)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: userKey,
            kSecValueData as String: data
        ]
        
        // Delete existing item
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw OnboardingError.serverError("Failed to save user to keychain")
        }
    }
    
    func getUser() throws -> OnboardingUser {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: userKey,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data else {
            throw OnboardingError.userNotFound
        }
        
        return try JSONDecoder().decode(OnboardingUser.self, from: data)
    }
    
    func clearUser() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: userKey
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw OnboardingError.serverError("Failed to clear user from keychain")
        }
    }
}
