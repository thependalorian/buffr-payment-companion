//
//  FineractConfiguration.swift
//  Buffr
//
//  Created by AI Assistant on 2025-01-27.
//  Production Fineract configuration
//

import Foundation

// MARK: - Fineract Environment Configuration
struct FineractConfiguration {
    
    // MARK: - Environment Detection
    static var environment: Environment {
        #if DEBUG
        return .development
        #else
        return .production
        #endif
    }
    
    // MARK: - Base URLs
    static var baseURL: String {
        switch environment {
        case .development:
            return ProcessInfo.processInfo.environment["FINERACT_BASE_URL"] ?? "https://localhost:8443/fineract-provider/api/v1"
        case .staging:
            return ProcessInfo.processInfo.environment["FINERACT_BASE_URL"] ?? "https://staging-fineract.buffr.com/fineract-provider/api/v1"
        case .production:
            return ProcessInfo.processInfo.environment["FINERACT_BASE_URL"] ?? "https://fineract.buffr.com/fineract-provider/api/v1"
        }
    }
    
    // MARK: - Tenant Configuration
    static var tenantIdentifier: String {
        return ProcessInfo.processInfo.environment["FINERACT_TENANT_ID"] ?? "default"
    }
    
    // MARK: - SSL Configuration
    static var requiresSSL: Bool {
        return environment == .production || baseURL.contains("https://")
    }
    
    // MARK: - Timeout Configuration
    static var requestTimeout: TimeInterval {
        switch environment {
        case .development:
            return 60.0 // Longer timeout for development
        case .staging:
            return 30.0
        case .production:
            return 15.0 // Shorter timeout for production
        }
    }
    
    // MARK: - Logging Configuration
    static var enableLogging: Bool {
        switch environment {
        case .development:
            return true
        case .staging:
            return true
        case .production:
            return false // Disable detailed logging in production
        }
    }
    
    // MARK: - Debug Configuration
    static var enableDebugMode: Bool {
        return environment == .development
    }
}

// MARK: - Environment Enum
enum Environment: String, CaseIterable {
    case development = "development"
    case staging = "staging"
    case production = "production"
    
    var displayName: String {
        switch self {
        case .development:
            return "Development"
        case .staging:
            return "Staging"
        case .production:
            return "Production"
        }
    }
    
    var color: String {
        switch self {
        case .development:
            return "orange"
        case .staging:
            return "yellow"
        case .production:
            return "green"
        }
    }
}

// MARK: - Configuration Validation
extension FineractConfiguration {
    
    /// Validates the current configuration
    static func validate() -> [String] {
        var errors: [String] = []
        
        // Validate base URL
        guard let url = URL(string: baseURL) else {
            errors.append("Invalid Fineract base URL: \(baseURL)")
        }
        
        // Validate tenant identifier
        if tenantIdentifier.isEmpty {
            errors.append("Tenant identifier cannot be empty")
        }
        
        // Validate SSL for production
        if environment == .production && !requiresSSL {
            errors.append("Production environment requires SSL")
        }
        
        return errors
    }
    
    /// Returns configuration summary for debugging
    static func configurationSummary() -> [String: Any] {
        return [
            "environment": environment.rawValue,
            "baseURL": baseURL,
            "tenantIdentifier": tenantIdentifier,
            "requiresSSL": requiresSSL,
            "requestTimeout": requestTimeout,
            "enableLogging": enableLogging,
            "enableDebugMode": enableDebugMode
        ]
    }
}
