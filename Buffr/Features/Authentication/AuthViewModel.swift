import Foundation
import Combine
import SwiftUI

// MARK: - Authentication State
enum AuthenticationState {
    case idle
    case loading
    case authenticated
    case unauthenticated
    case error(String)
}

// MARK: - Authentication Mode
enum AuthenticationMode {
    case login
    case register
    case forgotPassword
    case biometric
}

// MARK: - Auth View Model
class AuthViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var authenticationState: AuthenticationState = .idle
    @Published var currentMode: AuthenticationMode = .login
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var phoneNumber: String = ""
    @Published var isBiometricEnabled: Bool = false
    @Published var errorMessage: String = ""
    @Published var isLoading: Bool = false
    
    // MARK: - Dependencies
    private let tokenManager: TokenManagerProtocol
    private let biometricService: BiometricServiceProtocol
    private let fineractService: FineractServiceProtocol
    private let keychainService: KeychainServiceProtocol
    private let context: NSManagedObjectContext
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init(
        tokenManager: TokenManagerProtocol,
        biometricService: BiometricServiceProtocol,
        fineractService: FineractServiceProtocol,
        keychainService: KeychainServiceProtocol,
        context: NSManagedObjectContext
    ) {
        self.tokenManager = tokenManager
        self.biometricService = biometricService
        self.fineractService = fineractService
        self.keychainService = keychainService
        self.context = context
        
        setupBindings()
        checkBiometricAvailability()
    }
    
    // MARK: - Public Methods
    func login() {
        guard validateLoginInputs() else { return }
        
        isLoading = true
        authenticationState = .loading
        
        let loginRequest = LoginRequest(email: email, password: password)
        
        // Authenticate with Buffr API
        authenticateWithBuffr(loginRequest)
            .flatMap { [weak self] authResponse -> AnyPublisher<Void, Error> in
                guard let self = self else {
                    return Fail(error: AuthError.serviceUnavailable)
                        .eraseToAnyPublisher()
                }
                
                // Store tokens
                self.tokenManager.setTokens(
                    accessToken: authResponse.accessToken,
                    refreshToken: authResponse.refreshToken
                )
                
                // Create or sync user with Fineract
                return self.createOrSyncUserWithFineract(authResponse: authResponse)
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.authenticationState = .error(error.localizedDescription)
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.authenticationState = .authenticated
                    self?.errorMessage = ""
                }
            )
            .store(in: &cancellables)
    }
    
    func register() {
        guard validateRegistrationInputs() else { return }
        
        isLoading = true
        authenticationState = .loading
        
        let registrationRequest = RegistrationRequest(
            email: email,
            password: password,
            firstName: firstName,
            lastName: lastName,
            phoneNumber: phoneNumber
        )
        
        // Register with Buffr API
        registerWithBuffr(registrationRequest)
            .flatMap { [weak self] authResponse -> AnyPublisher<Void, Error> in
                guard let self = self else {
                    return Fail(error: AuthError.serviceUnavailable)
                        .eraseToAnyPublisher()
                }
                
                // Store tokens
                self.tokenManager.setTokens(
                    accessToken: authResponse.accessToken,
                    refreshToken: authResponse.refreshToken
                )
                
                // Create user in Fineract
                return self.createUserInFineract(authResponse: authResponse, registrationRequest: registrationRequest)
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.authenticationState = .error(error.localizedDescription)
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.authenticationState = .authenticated
                    self?.errorMessage = ""
                }
            )
            .store(in: &cancellables)
    }
    
    func authenticateWithBiometrics() {
        guard isBiometricEnabled else { return }
        
        isLoading = true
        authenticationState = .loading
        
        biometricService.authenticateWithBiometrics(reason: "Authenticate to access Buffr")
            .flatMap { [weak self] success -> AnyPublisher<Void, Error> in
                guard let self = self, success else {
                    return Fail(error: AuthError.biometricAuthenticationFailed)
                        .eraseToAnyPublisher()
                }
                
                // Retrieve stored credentials and authenticate
                return self.authenticateWithStoredCredentials()
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.authenticationState = .error(error.localizedDescription)
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.authenticationState = .authenticated
                    self?.errorMessage = ""
                }
            )
            .store(in: &cancellables)
    }
    
    func forgotPassword() {
        guard !email.isEmpty, isValidEmail(email) else {
            errorMessage = "Please enter a valid email address"
            return
        }
        
        isLoading = true
        
        // Send password reset request
        sendPasswordResetRequest(email: email)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.errorMessage = "Password reset instructions sent to your email"
                }
            )
            .store(in: &cancellables)
    }
    
    func switchMode(to mode: AuthenticationMode) {
        currentMode = mode
        clearInputs()
        errorMessage = ""
    }
    
    func logout() {
        tokenManager.clearTokens()
        clearInputs()
        authenticationState = .unauthenticated
    }
    
    // MARK: - Private Methods
    private func setupBindings() {
        // Monitor authentication state
        $authenticationState
            .sink { [weak self] state in
                self?.isLoading = state == .loading
            }
            .store(in: &cancellables)
    }
    
    private func checkBiometricAvailability() {
        isBiometricEnabled = biometricService.isBiometricAvailable && 
                           biometricService.isBiometricEnabled
    }
    
    private func validateLoginInputs() -> Bool {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields"
            return false
        }
        
        guard isValidEmail(email) else {
            errorMessage = "Please enter a valid email address"
            return false
        }
        
        return true
    }
    
    private func validateRegistrationInputs() -> Bool {
        guard !email.isEmpty, !password.isEmpty, !firstName.isEmpty, !lastName.isEmpty else {
            errorMessage = "Please fill in all required fields"
            return false
        }
        
        guard isValidEmail(email) else {
            errorMessage = "Please enter a valid email address"
            return false
        }
        
        guard password.count >= 8 else {
            errorMessage = "Password must be at least 8 characters long"
            return false
        }
        
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            return false
        }
        
        return true
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    private func clearInputs() {
        email = ""
        password = ""
        confirmPassword = ""
        firstName = ""
        lastName = ""
        phoneNumber = ""
        errorMessage = ""
    }
    
    // MARK: - API Methods
    private func authenticateWithBuffr(_ request: LoginRequest) -> AnyPublisher<AuthResponse, Error> {
        // This would typically make an API call to your backend
        // For now, we'll simulate a successful authentication
        return Just(AuthResponse(
            accessToken: "mock_access_token",
            refreshToken: "mock_refresh_token",
            user: UserResponse(
                id: "user_123",
                email: request.email,
                firstName: "John",
                lastName: "Doe"
            )
        ))
        .setFailureType(to: Error.self)
        .eraseToAnyPublisher()
    }
    
    private func registerWithBuffr(_ request: RegistrationRequest) -> AnyPublisher<AuthResponse, Error> {
        // This would typically make an API call to your backend
        // For now, we'll simulate a successful registration
        return Just(AuthResponse(
            accessToken: "mock_access_token",
            refreshToken: "mock_refresh_token",
            user: UserResponse(
                id: "user_123",
                email: request.email,
                firstName: request.firstName,
                lastName: request.lastName
            )
        ))
        .setFailureType(to: Error.self)
        .eraseToAnyPublisher()
    }
    
    private func createOrSyncUserWithFineract(authResponse: AuthResponse) -> AnyPublisher<Void, Error> {
        // Check if user exists in Core Data
        let request: NSFetchRequest<User> = User.fetchRequest()
        request.predicate = NSPredicate(format: "email == %@", authResponse.user.email)
        
        do {
            let users = try context.fetch(request)
            if let existingUser = users.first {
                // Sync existing user with Fineract
                return fineractService.syncUserWithFineract(user: existingUser)
            } else {
                // Create new user
                let newUser = User(context: context)
                newUser.email = authResponse.user.email
                newUser.firstName = authResponse.user.firstName
                newUser.lastName = authResponse.user.lastName
                newUser.userId = authResponse.user.id
                newUser.createdAt = Date()
                newUser.updatedAt = Date()
                
                try context.save()
                
                // Create user in Fineract
                return fineractService.createUserInFineract(user: newUser)
                    .map { _ in () }
                    .eraseToAnyPublisher()
            }
        } catch {
            return Fail(error: error)
                .eraseToAnyPublisher()
        }
    }
    
    private func createUserInFineract(authResponse: AuthResponse, registrationRequest: RegistrationRequest) -> AnyPublisher<Void, Error> {
        // Create user in Core Data
        let newUser = User(context: context)
        newUser.email = authResponse.user.email
        newUser.firstName = authResponse.user.firstName
        newUser.lastName = authResponse.user.lastName
        newUser.phoneNumber = registrationRequest.phoneNumber
        newUser.userId = authResponse.user.id
        newUser.createdAt = Date()
        newUser.updatedAt = Date()
        
        do {
            try context.save()
            
            // Create user in Fineract
            return fineractService.createUserInFineract(user: newUser)
                .map { _ in () }
                .eraseToAnyPublisher()
        } catch {
            return Fail(error: error)
                .eraseToAnyPublisher()
        }
    }
    
    private func authenticateWithStoredCredentials() -> AnyPublisher<Void, Error> {
        // Retrieve stored credentials from keychain
        guard let credentials = keychainService.getUserCredentials() else {
            return Fail(error: AuthError.noStoredCredentials)
                .eraseToAnyPublisher()
        }
        
        // Authenticate with stored credentials
        let loginRequest = LoginRequest(email: credentials.email, password: "")
        
        return authenticateWithBuffr(loginRequest)
            .flatMap { [weak self] authResponse -> AnyPublisher<Void, Error> in
                guard let self = self else {
                    return Fail(error: AuthError.serviceUnavailable)
                        .eraseToAnyPublisher()
                }
                
                // Store tokens
                self.tokenManager.setTokens(
                    accessToken: authResponse.accessToken,
                    refreshToken: authResponse.refreshToken
                )
                
                return Just(())
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
    
    private func sendPasswordResetRequest(email: String) -> AnyPublisher<Void, Error> {
        // This would typically make an API call to your backend
        // For now, we'll simulate a successful request
        return Just(())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}

// MARK: - Request Models
struct LoginRequest {
    let email: String
    let password: String
}

struct RegistrationRequest {
    let email: String
    let password: String
    let firstName: String
    let lastName: String
    let phoneNumber: String
}

// MARK: - Response Models
struct AuthResponse {
    let accessToken: String
    let refreshToken: String
    let user: UserResponse
}

struct UserResponse {
    let id: String
    let email: String
    let firstName: String
    let lastName: String
}

// MARK: - Authentication Errors
enum AuthError: LocalizedError {
    case invalidCredentials
    case userNotFound
    case emailAlreadyExists
    case biometricAuthenticationFailed
    case noStoredCredentials
    case serviceUnavailable
    case networkError
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid email or password"
        case .userNotFound:
            return "User not found"
        case .emailAlreadyExists:
            return "An account with this email already exists"
        case .biometricAuthenticationFailed:
            return "Biometric authentication failed"
        case .noStoredCredentials:
            return "No stored credentials found"
        case .serviceUnavailable:
            return "Authentication service is unavailable"
        case .networkError:
            return "Network error occurred"
        case .unknown(let message):
            return "Authentication error: \(message)"
        }
    }
}
