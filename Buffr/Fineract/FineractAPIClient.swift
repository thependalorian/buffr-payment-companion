import Foundation
import Combine

// MARK: - Production Fineract Configuration
struct FineractConfig {
    static let baseURL = ProcessInfo.processInfo.environment["FINERACT_BASE_URL"] ?? "https://fineract.buffr.com/fineract-provider/api/v1"
    static let tenantIdentifier = ProcessInfo.processInfo.environment["FINERACT_TENANT_ID"] ?? "default"
    static let contentType = "application/json"
    static let timeout: TimeInterval = 30.0
}

// MARK: - Fineract API Client Protocol
protocol FineractAPIClientProtocol {
    // Authentication
    func authenticate(username: String, password: String) -> AnyPublisher<FineractAuthResponse, NetworkError>
    
    // Client Management
    func createClient(_ request: FineractClientCreateRequest) -> AnyPublisher<ClientData, NetworkError>
    func getClient(clientId: Int64) -> AnyPublisher<ClientData, NetworkError>
    func getClients(officeId: Int64?, staffId: Int64?) -> AnyPublisher<[ClientData], NetworkError>
    func updateClient(clientId: Int64, request: FineractClientUpdateRequest) -> AnyPublisher<ClientData, NetworkError>
    func activateClient(clientId: Int64, request: FineractClientActivateRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    
    // Savings Account Management
    func createSavingsAccount(_ request: FineractSavingsCreateRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    func getSavingsAccount(accountId: Int64) -> AnyPublisher<FineractSavingsAccount, NetworkError>
    func getSavingsAccounts(clientId: Int64) -> AnyPublisher<[FineractSavingsAccount], NetworkError>
    func approveSavingsAccount(accountId: Int64, request: FineractApprovalRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    func activateSavingsAccount(accountId: Int64, request: FineractActivationRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    func depositToSavings(accountId: Int64, request: FineractSavingsTransactionRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    func withdrawFromSavings(accountId: Int64, request: FineractSavingsTransactionRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    
    // Loan Account Management
    func createLoanAccount(_ request: FineractLoanCreateRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    func getLoanAccount(loanId: Int64) -> AnyPublisher<FineractLoanAccount, NetworkError>
    func getLoans(clientId: Int64) -> AnyPublisher<[FineractLoanAccount], NetworkError>
    func approveLoan(loanId: Int64, request: FineractApprovalRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    func disburseLoan(loanId: Int64, request: FineractDisbursementRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    func repayLoan(loanId: Int64, request: FineractLoanRepaymentRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    
    // Product Management
    func getSavingsProducts() -> AnyPublisher<[FineractSavingsProduct], NetworkError>
    func getLoanProducts() -> AnyPublisher<[FineractLoanProduct], NetworkError>
    func getSavingsProduct(productId: Int64) -> AnyPublisher<FineractSavingsProduct, NetworkError>
    func getLoanProduct(productId: Int64) -> AnyPublisher<FineractLoanProduct, NetworkError>
    
    // Group Management
    func createGroup(_ request: FineractGroupCreateRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    func getGroup(groupId: Int64) -> AnyPublisher<FineractGroup, NetworkError>
    func getGroups(officeId: Int64?) -> AnyPublisher<[FineractGroup], NetworkError>
    func activateGroup(groupId: Int64, request: FineractActivationRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    func associateClientToGroup(groupId: Int64, request: FineractGroupClientAssociationRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>
    
    // Office Management
    func getOffices() -> AnyPublisher<[FineractOffice], NetworkError>
    func getOffice(officeId: Int64) -> AnyPublisher<FineractOffice, NetworkError>
    
    // Staff Management
    func getStaff(officeId: Int64?) -> AnyPublisher<[FineractStaff], NetworkError>
    func getStaffMember(staffId: Int64) -> AnyPublisher<FineractStaff, NetworkError>

    // Other Endpoints
    func getPaymentTypes() -> AnyPublisher<[CodeValueData], NetworkError>
    func getCharges() -> AnyPublisher<[FineractCharge], NetworkError>
    func getInterestRateCharts() -> AnyPublisher<[InterestRateChartData], NetworkError>
    func getAccountTransfers(accountId: Int64) -> AnyPublisher<[FineractAccountTransfer], NetworkError>
    func runReport(reportName: String, params: [String: String]) -> AnyPublisher<ReportData, NetworkError>

    func rejectSavingsAccount(accountId: Int64, request: FineractRejectionRequest) -> AnyPublisher<FineractCommandResponse, NetworkError>

    func calculateInterest(accountId: Int64, request: FineractInterestCalculationRequest) -> AnyPublisher<FineractInterestCalculationResponse, NetworkError>
}

// MARK: - Fineract API Client Implementation
class FineractAPIClient: FineractAPIClientProtocol {
    private let apiClient: APIClientProtocol
    private let baseURL: String
    private let tenantIdentifier: String
    private var authToken: String?
    
    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
        self.baseURL = FineractConfig.baseURL
        self.tenantIdentifier = FineractConfig.tenantIdentifier
    }
    
    // MARK: - Authentication
    func authenticate(username: String, password: String) -> AnyPublisher<FineractAuthResponse, NetworkError> {
        let endpoint = FineractEndpoint.authenticate(baseURL: baseURL, tenantIdentifier: tenantIdentifier)
        return authRequest(endpoint, username: username, password: password)
            .handleEvents(receiveOutput: { [weak self] response in
                self?.authToken = response.base64EncodedAuthenticationKey
            })
            .eraseToAnyPublisher()
    }
    
    // MARK: - Client Management
    func createClient(_ request: FineractClientCreateRequest) -> AnyPublisher<ClientData, NetworkError> {
        let endpoint = FineractEndpoint.createClient(baseURL: baseURL, tenantIdentifier: tenantIdentifier, request: request)
        return request(endpoint)
    }
    
    func getClient(clientId: Int64) -> AnyPublisher<ClientData, NetworkError> {
        let endpoint = FineractEndpoint.getClient(baseURL: baseURL, tenantIdentifier: tenantIdentifier, clientId: clientId)
        return request(endpoint)
    }
    
    func getClients(officeId: Int64?, staffId: Int64?) -> AnyPublisher<[ClientData], NetworkError> {
        let endpoint = FineractEndpoint.getClients(baseURL: baseURL, tenantIdentifier: tenantIdentifier, officeId: officeId, staffId: staffId)
        return request(endpoint)
    }
    
    func updateClient(clientId: Int64, request: FineractClientUpdateRequest) -> AnyPublisher<ClientData, NetworkError> {
        let endpoint = FineractEndpoint.updateClient(baseURL: baseURL, tenantIdentifier: tenantIdentifier, clientId: clientId, request: request)
        return self.request(endpoint)
    }
    
    func activateClient(clientId: Int64, request: FineractClientActivateRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.activateClient(baseURL: baseURL, tenantIdentifier: tenantIdentifier, clientId: clientId, request: request)
        return self.request(endpoint)
    }
    
    // MARK: - Savings Account Management
    func createSavingsAccount(_ request: FineractSavingsCreateRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.createSavingsAccount(baseURL: baseURL, tenantIdentifier: tenantIdentifier, request: request)
        return self.request(endpoint)
    }
    
    func getSavingsAccount(accountId: Int64) -> AnyPublisher<FineractSavingsAccount, NetworkError> {
        let endpoint = FineractEndpoint.getSavingsAccount(baseURL: baseURL, tenantIdentifier: tenantIdentifier, accountId: accountId)
        return request(endpoint)
    }
    
    func getSavingsAccounts(clientId: Int64) -> AnyPublisher<[FineractSavingsAccount], NetworkError> {
        let endpoint = FineractEndpoint.getSavingsAccounts(baseURL: baseURL, tenantIdentifier: tenantIdentifier, clientId: clientId)
        return request(endpoint)
    }
    
    func approveSavingsAccount(accountId: Int64, request: FineractApprovalRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.approveSavingsAccount(baseURL: baseURL, tenantIdentifier: tenantIdentifier, accountId: accountId, request: request)
        return self.request(endpoint)
    }

    func rejectSavingsAccount(accountId: Int64, request: FineractRejectionRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.rejectSavingsAccount(baseURL: baseURL, tenantIdentifier: tenantIdentifier, accountId: accountId, request: request)
        return self.request(endpoint)
    }

    func calculateInterest(accountId: Int64, request: FineractInterestCalculationRequest) -> AnyPublisher<FineractInterestCalculationResponse, NetworkError> {
        let endpoint = FineractEndpoint.calculateInterest(baseURL: baseURL, tenantIdentifier: tenantIdentifier, accountId: accountId, request: request)
        return self.request(endpoint)
    }
    
    func activateSavingsAccount(accountId: Int64, request: FineractActivationRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.activateSavingsAccount(baseURL: baseURL, tenantIdentifier: tenantIdentifier, accountId: accountId, request: request)
        return self.request(endpoint)
    }
    
    func depositToSavings(accountId: Int64, request: FineractSavingsTransactionRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.depositToSavings(baseURL: baseURL, tenantIdentifier: tenantIdentifier, accountId: accountId, request: request)
        return self.request(endpoint)
    }
    
    func withdrawFromSavings(accountId: Int64, request: FineractSavingsTransactionRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.withdrawFromSavings(baseURL: baseURL, tenantIdentifier: tenantIdentifier, accountId: accountId, request: request)
        return self.request(endpoint)
    }
    
    // MARK: - Loan Account Management
    func createLoanAccount(_ request: FineractLoanCreateRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.createLoanAccount(baseURL: baseURL, tenantIdentifier: tenantIdentifier, request: request)
        return self.request(endpoint)
    }
    
    func getLoanAccount(loanId: Int64) -> AnyPublisher<FineractLoanAccount, NetworkError> {
        let endpoint = FineractEndpoint.getLoanAccount(baseURL: baseURL, tenantIdentifier: tenantIdentifier, loanId: loanId)
        return request(endpoint)
    }
    
    func getLoans(clientId: Int64) -> AnyPublisher<[FineractLoanAccount], NetworkError> {
        let endpoint = FineractEndpoint.getLoans(baseURL: baseURL, tenantIdentifier: tenantIdentifier, clientId: clientId)
        return request(endpoint)
    }
    
    func approveLoan(loanId: Int64, request: FineractApprovalRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.approveLoan(baseURL: baseURL, tenantIdentifier: tenantIdentifier, loanId: loanId, request: request)
        return self.request(endpoint)
    }
    
    func disburseLoan(loanId: Int64, request: FineractDisbursementRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.disburseLoan(baseURL: baseURL, tenantIdentifier: tenantIdentifier, loanId: loanId, request: request)
        return self.request(endpoint)
    }
    
    func repayLoan(loanId: Int64, request: FineractLoanRepaymentRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.repayLoan(baseURL: baseURL, tenantIdentifier: tenantIdentifier, loanId: loanId, request: request)
        return self.request(endpoint)
    }
    
    // MARK: - Product Management
    func getSavingsProducts() -> AnyPublisher<[FineractSavingsProduct], NetworkError> {
        let endpoint = FineractEndpoint.getSavingsProducts(baseURL: baseURL, tenantIdentifier: tenantIdentifier)
        return request(endpoint)
    }
    
    func getLoanProducts() -> AnyPublisher<[FineractLoanProduct], NetworkError> {
        let endpoint = FineractEndpoint.getLoanProducts(baseURL: baseURL, tenantIdentifier: tenantIdentifier)
        return request(endpoint)
    }
    
    func getSavingsProduct(productId: Int64) -> AnyPublisher<FineractSavingsProduct, NetworkError> {
        let endpoint = FineractEndpoint.getSavingsProduct(baseURL: baseURL, tenantIdentifier: tenantIdentifier, productId: productId)
        return request(endpoint)
    }
    
    func getLoanProduct(productId: Int64) -> AnyPublisher<FineractLoanProduct, NetworkError> {
        let endpoint = FineractEndpoint.getLoanProduct(baseURL: baseURL, tenantIdentifier: tenantIdentifier, productId: productId)
        return request(endpoint)
    }
    
    // MARK: - Group Management
    func createGroup(_ request: FineractGroupCreateRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.createGroup(baseURL: baseURL, tenantIdentifier: tenantIdentifier, request: request)
        return self.request(endpoint)
    }
    
    func getGroup(groupId: Int64) -> AnyPublisher<FineractGroup, NetworkError> {
        let endpoint = FineractEndpoint.getGroup(baseURL: baseURL, tenantIdentifier: tenantIdentifier, groupId: groupId)
        return request(endpoint)
    }
    
    func getGroups(officeId: Int64?) -> AnyPublisher<[FineractGroup], NetworkError> {
        let endpoint = FineractEndpoint.getGroups(baseURL: baseURL, tenantIdentifier: tenantIdentifier, officeId: officeId)
        return request(endpoint)
    }
    
    func activateGroup(groupId: Int64, request: FineractActivationRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.activateGroup(baseURL: baseURL, tenantIdentifier: tenantIdentifier, groupId: groupId, request: request)
        return self.request(endpoint)
    }
    
    func associateClientToGroup(groupId: Int64, request: FineractGroupClientAssociationRequest) -> AnyPublisher<FineractCommandResponse, NetworkError> {
        let endpoint = FineractEndpoint.associateClientToGroup(baseURL: baseURL, tenantIdentifier: tenantIdentifier, groupId: groupId, request: request)
        return self.request(endpoint)
    }
    
    // MARK: - Office Management
    func getOffices() -> AnyPublisher<[FineractOffice], NetworkError> {
        let endpoint = FineractEndpoint.getOffices(baseURL: baseURL, tenantIdentifier: tenantIdentifier)
        return request(endpoint)
    }
    
    func getOffice(officeId: Int64) -> AnyPublisher<FineractOffice, NetworkError> {
        let endpoint = FineractEndpoint.getOffice(baseURL: baseURL, tenantIdentifier: tenantIdentifier, officeId: officeId)
        return request(endpoint)
    }
    
    // MARK: - Staff Management
    func getStaff(officeId: Int64?) -> AnyPublisher<[FineractStaff], NetworkError> {
        let endpoint = FineractEndpoint.getStaff(baseURL: baseURL, tenantIdentifier: tenantIdentifier, officeId: officeId)
        return request(endpoint)
    }
    
    func getStaffMember(staffId: Int64) -> AnyPublisher<FineractStaff, NetworkError> {
        let endpoint = FineractEndpoint.getStaffMember(baseURL: baseURL, tenantIdentifier: tenantIdentifier, staffId: staffId)
        return request(endpoint)
    }

    // MARK: - Other Endpoints
    func getPaymentTypes() -> AnyPublisher<[CodeValueData], NetworkError> {
        let endpoint = FineractEndpoint.getPaymentTypes(baseURL: baseURL, tenantIdentifier: tenantIdentifier)
        return request(endpoint)
    }

    func getCharges() -> AnyPublisher<[FineractCharge], NetworkError> {
        let endpoint = FineractEndpoint.getCharges(baseURL: baseURL, tenantIdentifier: tenantIdentifier)
        return request(endpoint)
    }

    func getInterestRateCharts() -> AnyPublisher<[InterestRateChartData], NetworkError> {
        let endpoint = FineractEndpoint.getInterestRateCharts(baseURL: baseURL, tenantIdentifier: tenantIdentifier)
        return request(endpoint)
    }

    func getAccountTransfers(accountId: Int64) -> AnyPublisher<[FineractAccountTransfer], NetworkError> {
        let endpoint = FineractEndpoint.getAccountTransfers(baseURL: baseURL, tenantIdentifier: tenantIdentifier, accountId: accountId)
        return request(endpoint)
    }

    func runReport(reportName: String, params: [String : String]) -> AnyPublisher<ReportData, NetworkError> {
        let endpoint = FineractEndpoint.runReport(baseURL: baseURL, tenantIdentifier: tenantIdentifier, reportName: reportName, params: params)
        return request(endpoint)
    }
    
    // MARK: - Private Helper Methods
    private func authRequest<T: Codable>(_ endpoint: FineractEndpoint, username: String, password: String) -> AnyPublisher<T, NetworkError> {
        let apiEndpoint = FineractEndpointAdapter(fineractEndpoint: endpoint, authToken: nil, username: username, password: password)
        
        return apiClient.networkService.request(apiEndpoint)
            .catch { error -> AnyPublisher<T, NetworkError> in
                if case .unauthorized = error {
                    self.authToken = nil
                }
                return Fail(error: error).eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }

    private func request<T: Codable>(_ endpoint: FineractEndpoint) -> AnyPublisher<T, NetworkError> {
        // Convert FineractEndpoint to APIEndpoint
        let apiEndpoint = FineractEndpointAdapter(fineractEndpoint: endpoint, authToken: authToken)
        
        return apiClient.networkService.request(apiEndpoint)
            .catch { error -> AnyPublisher<T, NetworkError> in
                if case .unauthorized = error {
                    // Clear auth token on unauthorized error
                    self.authToken = nil
                }
                return Fail(error: error).eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
}

// MARK: - Fineract Endpoint Structure
struct FineractEndpoint {
    let path: String
    let method: HTTPMethod
    let body: Data?
    let queryParameters: [String: String]?
    
    // Authentication endpoint
    static func authenticate(baseURL: String, tenantIdentifier: String) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/authentication",
            method: .POST,
            body: "{}".data(using: .utf8),
            queryParameters: nil
        )
    }
    
    // Client endpoints
    static func createClient(baseURL: String, tenantIdentifier: String, request: FineractClientCreateRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/clients",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: nil
        )
    }
    
    static func getClient(baseURL: String, tenantIdentifier: String, clientId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/clients/\(clientId)",
            method: .GET,
            body: nil,
            queryParameters: ["associations": "all"]
        )
    }
    
    static func getClients(baseURL: String, tenantIdentifier: String, officeId: Int64?, staffId: Int64?) -> FineractEndpoint {
        var queryParams: [String: String] = [:]
        if let officeId = officeId {
            queryParams["officeId"] = "\(officeId)"
        }
        if let staffId = staffId {
            queryParams["staffId"] = "\(staffId)"
        }
        
        return FineractEndpoint(
            path: "/clients",
            method: .GET,
            body: nil,
            queryParameters: queryParams.isEmpty ? nil : queryParams
        )
    }
    
    static func updateClient(baseURL: String, tenantIdentifier: String, clientId: Int64, request: FineractClientUpdateRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/clients/\(clientId)",
            method: .PUT,
            body: try? JSONEncoder().encode(request),
            queryParameters: nil
        )
    }
    
    static func activateClient(baseURL: String, tenantIdentifier: String, clientId: Int64, request: FineractClientActivateRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/clients/\(clientId)",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "activate"]
        )
    }
    
    // Savings account endpoints
    static func createSavingsAccount(baseURL: String, tenantIdentifier: String, request: FineractSavingsCreateRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsaccounts",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: nil
        )
    }
    
    static func getSavingsAccount(baseURL: String, tenantIdentifier: String, accountId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsaccounts/\(accountId)",
            method: .GET,
            body: nil,
            queryParameters: ["associations": "all"]
        )
    }
    
    static func getSavingsAccounts(baseURL: String, tenantIdentifier: String, clientId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/clients/\(clientId)/accounts",
            method: .GET,
            body: nil,
            queryParameters: ["fields": "savingsAccounts"]
        )
    }
    
    static func approveSavingsAccount(baseURL: String, tenantIdentifier: String, accountId: Int64, request: FineractApprovalRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsaccounts/\(accountId)",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "approve"]
        )
    }

    static func rejectSavingsAccount(baseURL: String, tenantIdentifier: String, accountId: Int64, request: FineractRejectionRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsaccounts/\(accountId)",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "reject"]
        )
    }

    static func calculateInterest(baseURL: String, tenantIdentifier: String, accountId: Int64, request: FineractInterestCalculationRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsaccounts/\(accountId)",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "calculateInterest"]
        )
    }
    
    static func activateSavingsAccount(baseURL: String, tenantIdentifier: String, accountId: Int64, request: FineractActivationRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsaccounts/\(accountId)",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "activate"]
        )
    }
    
    static func depositToSavings(baseURL: String, tenantIdentifier: String, accountId: Int64, request: FineractSavingsTransactionRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsaccounts/\(accountId)/transactions",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "deposit"]
        )
    }
    
    static func withdrawFromSavings(baseURL: String, tenantIdentifier: String, accountId: Int64, request: FineractSavingsTransactionRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsaccounts/\(accountId)/transactions",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "withdrawal"]
        )
    }
    
    // Loan account endpoints
    static func createLoanAccount(baseURL: String, tenantIdentifier: String, request: FineractLoanCreateRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/loans",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: nil
        )
    }
    
    static func getLoanAccount(baseURL: String, tenantIdentifier: String, loanId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/loans/\(loanId)",
            method: .GET,
            body: nil,
            queryParameters: ["associations": "all"]
        )
    }
    
    static func getLoans(baseURL: String, tenantIdentifier: String, clientId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/clients/\(clientId)/accounts",
            method: .GET,
            body: nil,
            queryParameters: ["fields": "loanAccounts"]
        )
    }
    
    static func approveLoan(baseURL: String, tenantIdentifier: String, loanId: Int64, request: FineractApprovalRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/loans/\(loanId)",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "approve"]
        )
    }
    
    static func disburseLoan(baseURL: String, tenantIdentifier: String, loanId: Int64, request: FineractDisbursementRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/loans/\(loanId)",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "disburse"]
        )
    }
    
    static func repayLoan(baseURL: String, tenantIdentifier: String, loanId: Int64, request: FineractLoanRepaymentRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/loans/\(loanId)/transactions",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "repayment"]
        )
    }
    
    // Product endpoints
    static func getSavingsProducts(baseURL: String, tenantIdentifier: String) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsproducts",
            method: .GET,
            body: nil,
            queryParameters: nil
        )
    }
    
    static func getLoanProducts(baseURL: String, tenantIdentifier: String) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/loanproducts",
            method: .GET,
            body: nil,
            queryParameters: nil
        )
    }
    
    static func getSavingsProduct(baseURL: String, tenantIdentifier: String, productId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsproducts/\(productId)",
            method: .GET,
            body: nil,
            queryParameters: nil
        )
    }
    
    static func getLoanProduct(baseURL: String, tenantIdentifier: String, productId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/loanproducts/\(productId)",
            method: .GET,
            body: nil,
            queryParameters: nil
        )
    }
    
    // Group endpoints
    static func createGroup(baseURL: String, tenantIdentifier: String, request: FineractGroupCreateRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/groups",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: nil
        )
    }
    
    static func getGroup(baseURL: String, tenantIdentifier: String, groupId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/groups/\(groupId)",
            method: .GET,
            body: nil,
            queryParameters: ["associations": "all"]
        )
    }
    
    static func getGroups(baseURL: String, tenantIdentifier: String, officeId: Int64?) -> FineractEndpoint {
        var queryParams: [String: String] = [:]
        if let officeId = officeId {
            queryParams["officeId"] = "\(officeId)"
        }
        
        return FineractEndpoint(
            path: "/groups",
            method: .GET,
            body: nil,
            queryParameters: queryParams.isEmpty ? nil : queryParams
        )
    }
    
    static func activateGroup(baseURL: String, tenantIdentifier: String, groupId: Int64, request: FineractActivationRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/groups/\(groupId)",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "activate"]
        )
    }
    
    static func associateClientToGroup(baseURL: String, tenantIdentifier: String, groupId: Int64, request: FineractGroupClientAssociationRequest) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/groups/\(groupId)",
            method: .POST,
            body: try? JSONEncoder().encode(request),
            queryParameters: ["command": "associateClients"]
        )
    }
    
    // Office endpoints
    static func getOffices(baseURL: String, tenantIdentifier: String) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/offices",
            method: .GET,
            body: nil,
            queryParameters: nil
        )
    }
    
    static func getOffice(baseURL: String, tenantIdentifier: String, officeId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/offices/\(officeId)",
            method: .GET,
            body: nil,
            queryParameters: nil
        )
    }
    
    // Staff endpoints
    static func getStaff(baseURL: String, tenantIdentifier: String, officeId: Int64?) -> FineractEndpoint {
        var queryParams: [String: String] = [:]
        if let officeId = officeId {
            queryParams["officeId"] = "\(officeId)"
        }
        
        return FineractEndpoint(
            path: "/staff",
            method: .GET,
            body: nil,
            queryParameters: queryParams.isEmpty ? nil : queryParams
        )
    }
    
    static func getStaffMember(baseURL: String, tenantIdentifier: String, staffId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/staff/\(staffId)",
            method: .GET,
            body: nil,
            queryParameters: nil
        )
    }

    // Other endpoints
    static func getPaymentTypes(baseURL: String, tenantIdentifier: String) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/codes/11/codevalues", // Assuming 11 is the ID for payment types
            method: .GET,
            body: nil,
            queryParameters: nil
        )
    }

    static func getCharges(baseURL: String, tenantIdentifier: String) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/charges",
            method: .GET,
            body: nil,
            queryParameters: nil
        )
    }

    static func getInterestRateCharts(baseURL: String, tenantIdentifier: String) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/interestratecharts",
            method: .GET,
            body: nil,
            queryParameters: nil
        )
    }

    static func getAccountTransfers(baseURL: String, tenantIdentifier: String, accountId: Int64) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/savingsaccounts/\(accountId)/transactions",
            method: .GET,
            body: nil,
            queryParameters: ["associations": "all"]
        )
    }

    static func runReport(baseURL: String, tenantIdentifier: String, reportName: String, params: [String: String]) -> FineractEndpoint {
        return FineractEndpoint(
            path: "/runreports/\(reportName)",
            method: .GET,
            body: nil,
            queryParameters: params
        )
    }
}

// MARK: - Fineract Endpoint Adapter
struct FineractEndpointAdapter: APIEndpoint {
    let baseURL: String
    let path: String
    let method: HTTPMethod
    let headers: [String: String]?
    let body: Data?
    let queryParameters: [String: String]?
    
    init(fineractEndpoint: FineractEndpoint, authToken: String?, username: String? = nil, password: String? = nil) {
        self.baseURL = FineractConfig.baseURL
        self.path = fineractEndpoint.path
        self.method = fineractEndpoint.method
        self.body = fineractEndpoint.body
        self.queryParameters = fineractEndpoint.queryParameters
        
        var headers: [String: String] = [
            "Fineract-Platform-TenantId": FineractConfig.tenantIdentifier,
            "Content-Type": FineractConfig.contentType,
            "Accept": "application/json"
        ]
        
        if fineractEndpoint.path == "/authentication", let username = username, let password = password {
            let authString = "\(username):\(password)"
            let authData = authString.data(using: .utf8)!
            let authValue = "Basic \(authData.base64EncodedString())"
            headers["Authorization"] = authValue
        } else if let authToken = authToken {
            headers["Authorization"] = "Basic \(authToken)"
        }
        
        self.headers = headers
    }
}

// MARK: - Fineract Request Models
struct FineractClientCreateRequest: Codable {
    let officeId: Int64
    let firstname: String
    let lastname: String
    let mobileNo: String?
    let emailAddress: String?
    let dateOfBirth: String?
    let genderId: Int64?
    let clientTypeId: Int64?
    let clientClassificationId: Int64?
    let submittedOnDate: String
    let active: Bool?
    let activationDate: String?
}

struct FineractClientUpdateRequest: Codable {
    let firstname: String?
    let lastname: String?
    let mobileNo: String?
    let emailAddress: String?
    let dateOfBirth: String?
    let genderId: Int64?
}

struct FineractClientActivateRequest: Codable {
    let activationDate: String
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
}

struct FineractSavingsCreateRequest: Codable {
    let clientId: Int64
    let productId: Int64
    let submittedOnDate: String
    let nominalAnnualInterestRate: Double?
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
}

struct FineractLoanCreateRequest: Codable {
    let clientId: Int64
    let productId: Int64
    let principal: Double
    let loanTermFrequency: Int
    let loanTermFrequencyType: Int
    let numberOfRepayments: Int
    let repaymentEvery: Int
    let repaymentFrequencyType: Int
    let interestRatePerPeriod: Double
    let amortizationType: Int
    let interestType: Int
    let interestCalculationPeriodType: Int
    let submittedOnDate: String
    let expectedDisbursementDate: String
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
}

struct FineractApprovalRequest: Codable {
    let approvedOnDate: String
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
}

struct FineractRejectionRequest: Codable {
    let rejectedOnDate: String
    let note: String?
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
}

struct FineractInterestCalculationRequest: Codable {
    let fromDate: String
    let toDate: String
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
}

struct FineractInterestCalculationResponse: Codable {
    let interestCalculated: Double
}

struct FineractActivationRequest: Codable {
    let activatedOnDate: String
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
}

struct FineractSavingsTransactionRequest: Codable {
    let transactionDate: String
    let transactionAmount: Double
    let paymentTypeId: Int64?
    let note: String?
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
    let referenceNumber: String?
    let externalId: String?
}

struct FineractDisbursementRequest: Codable {
    let actualDisbursementDate: String
    let transactionAmount: Double?
    let paymentTypeId: Int64?
    let note: String?
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
}

struct FineractLoanRepaymentRequest: Codable {
    let transactionDate: String
    let transactionAmount: Double
    let paymentTypeId: Int64?
    let note: String?
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
}

struct FineractGroupCreateRequest: Codable {
    let name: String
    let officeId: Int64
    let submittedOnDate: String
    let dateFormat: String = "dd MMMM yyyy"
    let locale: String = "en"
    let active: Bool?
    let activationDate: String?
    let clientMembers: [Int64]?
}

struct FineractGroupClientAssociationRequest: Codable {
    let clientMembers: [Int64]
}

// MARK: - Fineract Response Models
struct FineractCommandResponse: Codable {
    let officeId: Int64?
    let clientId: Int64?
    let groupId: Int64?
    let loanId: Int64?
    let savingsId: Int64?
    let resourceId: Int64?
    let subResourceId: Int64?
    let transactionId: String?
    let resourceIdentifier: String?
    let subResourceIdentifier: String?
    let changes: [String: Any]?
    
    enum CodingKeys: String, CodingKey {
        case officeId, clientId, groupId, loanId, savingsId, resourceId, subResourceId
        case transactionId, resourceIdentifier, subResourceIdentifier, changes
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        officeId = try container.decodeIfPresent(Int64.self, forKey: .officeId)
        clientId = try container.decodeIfPresent(Int64.self, forKey: .clientId)
        groupId = try container.decodeIfPresent(Int64.self, forKey: .groupId)
        loanId = try container.decodeIfPresent(Int64.self, forKey: .loanId)
        savingsId = try container.decodeIfPresent(Int64.self, forKey: .savingsId)
        resourceId = try container.decodeIfPresent(Int64.self, forKey: .resourceId)
        subResourceId = try container.decodeIfPresent(Int64.self, forKey: .subResourceId)
        transactionId = try container.decodeIfPresent(String.self, forKey: .transactionId)
        resourceIdentifier = try container.decodeIfPresent(String.self, forKey: .resourceIdentifier)
        subResourceIdentifier = try container.decodeIfPresent(String.self, forKey: .subResourceIdentifier)
        
        // Handle changes as a flexible dictionary
        if let changesData = try container.decodeIfPresent(Data.self, forKey: .changes) {
            changes = try JSONSerialization.jsonObject(with: changesData) as? [String: Any]
        } else {
            changes = nil
        }
    }
}

