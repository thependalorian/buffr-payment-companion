import Foundation
import Combine

/// Base ViewModel class providing common functionality for all ViewModels
class BaseViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var error: Error?
    @Published var alertMessage: String?
    @Published var showAlert = false
    
    var cancellables = Set<AnyCancellable>()
    
    // MARK: - Common Properties
    
    /// Show loading state
    func showLoading() {
        DispatchQueue.main.async {
            self.isLoading = true
            self.error = nil
        }
    }
    
    /// Hide loading state
    func hideLoading() {
        DispatchQueue.main.async {
            self.isLoading = false
        }
    }
    
    /// Set error and show alert
    func setError(_ error: Error) {
        DispatchQueue.main.async {
            self.error = error
            self.alertMessage = error.localizedDescription
            self.showAlert = true
            self.isLoading = false
        }
    }
    
    /// Set custom error message
    func setErrorMessage(_ message: String) {
        DispatchQueue.main.async {
            self.alertMessage = message
            self.showAlert = true
            self.isLoading = false
        }
    }
    
    /// Clear error state
    func clearError() {
        DispatchQueue.main.async {
            self.error = nil
            self.alertMessage = nil
            self.showAlert = false
        }
    }
    
    /// Show success message
    func showSuccess(_ message: String) {
        DispatchQueue.main.async {
            self.alertMessage = message
            self.showAlert = true
        }
    }
    
    // MARK: - Network Error Handling
    
    /// Handle network errors with user-friendly messages
    func handleNetworkError(_ error: Error) {
        let message: String
        
        if let networkError = error as? NetworkError {
            switch networkError {
            case .noInternetConnection:
                message = "No internet connection. Please check your network settings."
            case .serverError(let statusCode):
                message = "Server error occurred. Please try again later. (Error: \(statusCode))"
            case .unauthorized:
                message = "Your session has expired. Please log in again."
            case .forbidden:
                message = "You don't have permission to perform this action."
            case .notFound:
                message = "The requested resource was not found."
            case .timeout:
                message = "Request timed out. Please try again."
            case .invalidResponse:
                message = "Invalid response from server. Please try again."
            case .decodingError:
                message = "Data format error. Please try again."
            case .unknown:
                message = "An unexpected error occurred. Please try again."
            }
        } else {
            message = error.localizedDescription
        }
        
        setErrorMessage(message)
    }
    
    // MARK: - Validation Helpers
    
    /// Validate email format
    func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    /// Validate phone number format (Namibia)
    func isValidPhoneNumber(_ phone: String) -> Bool {
        let phoneRegex = "^\\+264[0-9]{9}$|^0[0-9]{9}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: phone)
    }
    
    /// Validate ID number format (Namibia)
    func isValidIDNumber(_ idNumber: String) -> Bool {
        let idRegex = "^[0-9]{11}$"
        let idPredicate = NSPredicate(format: "SELF MATCHES %@", idRegex)
        return idPredicate.evaluate(with: idNumber)
    }
    
    /// Validate amount format
    func isValidAmount(_ amount: String) -> Bool {
        guard let doubleAmount = Double(amount) else { return false }
        return doubleAmount > 0 && doubleAmount <= 1000000
    }
    
    // MARK: - Formatting Helpers
    
    /// Format currency amount
    func formatCurrency(_ amount: Double, currency: String = "NAD") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.locale = Locale(identifier: "en_NA")
        return formatter.string(from: NSNumber(value: amount)) ?? "N$0.00"
    }
    
    /// Format percentage
    func formatPercentage(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .percent
        formatter.minimumFractionDigits = 1
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value / 100)) ?? "0%"
    }
    
    /// Format date
    func formatDate(_ date: Date, style: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
    
    /// Format date and time
    func formatDateTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    /// Format relative time (e.g., "2 hours ago")
    func formatRelativeTime(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: date, relativeTo: Date())
    }
    
    // MARK: - Debouncing
    
    /// Debounce function calls to prevent excessive API calls
    func debounce<T: Publisher>(
        _ publisher: T,
        delay: TimeInterval = 0.5
    ) -> AnyPublisher<T.Output, T.Failure> where T.Failure == Never {
        return publisher
            .debounce(for: .seconds(delay), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Memory Management
    
    deinit {
        cancellables.removeAll()
    }
}

// MARK: - Network Error Enum

enum NetworkError: Error, LocalizedError {
    case noInternetConnection
    case serverError(Int)
    case unauthorized
    case forbidden
    case notFound
    case timeout
    case invalidResponse
    case decodingError
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .noInternetConnection:
            return "No internet connection"
        case .serverError(let statusCode):
            return "Server error: \(statusCode)"
        case .unauthorized:
            return "Unauthorized access"
        case .forbidden:
            return "Access forbidden"
        case .notFound:
            return "Resource not found"
        case .timeout:
            return "Request timeout"
        case .invalidResponse:
            return "Invalid response"
        case .decodingError:
            return "Data decoding error"
        case .unknown:
            return "Unknown error"
        }
    }
}

// MARK: - Validation Result

struct ValidationResult {
    let isValid: Bool
    let errors: [String]
    
    init(isValid: Bool, errors: [String] = []) {
        self.isValid = isValid
        self.errors = errors
    }
    
    static let valid = ValidationResult(isValid: true)
    
    static func invalid(_ errors: String...) -> ValidationResult {
        return ValidationResult(isValid: false, errors: errors)
    }
}

// MARK: - Loading State

enum LoadingState {
    case idle
    case loading
    case success
    case failure(Error)
    
    var isLoading: Bool {
        if case .loading = self {
            return true
        }
        return false
    }
    
    var error: Error? {
        if case .failure(let error) = self {
            return error
        }
        return nil
    }
}

// MARK: - Async Operation Helper

extension BaseViewModel {
    /// Execute async operation with loading state management
    func executeAsync<T>(
        operation: @escaping () async throws -> T,
        onSuccess: @escaping (T) -> Void = { _ in },
        onError: @escaping (Error) -> Void = { _ in }
    ) {
        showLoading()
        
        Task {
            do {
                let result = try await operation()
                await MainActor.run {
                    hideLoading()
                    onSuccess(result)
                }
            } catch {
                await MainActor.run {
                    hideLoading()
                    handleNetworkError(error)
                    onError(error)
                }
            }
        }
    }
    
    /// Execute async operation with Combine
    func executeAsync<T>(
        publisher: AnyPublisher<T, Error>,
        onSuccess: @escaping (T) -> Void = { _ in },
        onError: @escaping (Error) -> Void = { _ in }
    ) {
        showLoading()
        
        publisher
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.hideLoading()
                    if case .failure(let error) = completion {
                        self?.handleNetworkError(error)
                        onError(error)
                    }
                },
                receiveValue: { result in
                    onSuccess(result)
                }
            )
            .store(in: &cancellables)
    }
}
