import Foundation
import Combine
import Network

// MARK: - Network Service Protocol
protocol NetworkServiceProtocol {
    func request<T: Codable>(_ endpoint: APIEndpoint) -> AnyPublisher<T, NetworkError>
    func upload<T: Codable>(_ endpoint: APIEndpoint, data: Data) -> AnyPublisher<T, NetworkError>
    func download(_ endpoint: APIEndpoint) -> AnyPublisher<Data, NetworkError>
}

// MARK: - Network Service Implementation
class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    private let monitor: NWPathMonitor
    private let monitorQueue = DispatchQueue(label: "NetworkMonitor")
    
    init() {
        // Configure URLSession with proper security settings
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        config.waitsForConnectivity = true
        
        self.session = URLSession(configuration: config)
        self.monitor = NWPathMonitor()
        
        startNetworkMonitoring()
    }
    
    deinit {
        monitor.cancel()
    }
    
    // MARK: - Network Monitoring
    private func startNetworkMonitoring() {
        monitor.pathUpdateHandler = { path in
            DispatchQueue.main.async {
                if path.status == .satisfied {
                    print("Network is available")
                } else {
                    print("Network is unavailable")
                }
            }
        }
        monitor.start(queue: monitorQueue)
    }
    
    // MARK: - Request Methods
    func request<T: Codable>(_ endpoint: APIEndpoint) -> AnyPublisher<T, NetworkError> {
        guard let urlRequest = buildURLRequest(for: endpoint) else {
            return Fail(error: NetworkError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: urlRequest)
            .map(\.data)
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { error in
                if error is DecodingError {
                    return NetworkError.decodingError(error)
                } else {
                    return NetworkError.requestFailed(error)
                }
            }
            .eraseToAnyPublisher()
    }
    
    func upload<T: Codable>(_ endpoint: APIEndpoint, data: Data) -> AnyPublisher<T, NetworkError> {
        guard let urlRequest = buildURLRequest(for: endpoint) else {
            return Fail(error: NetworkError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: urlRequest)
            .map(\.data)
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { error in
                if error is DecodingError {
                    return NetworkError.decodingError(error)
                } else {
                    return NetworkError.requestFailed(error)
                }
            }
            .eraseToAnyPublisher()
    }
    
    func download(_ endpoint: APIEndpoint) -> AnyPublisher<Data, NetworkError> {
        guard let urlRequest = buildURLRequest(for: endpoint) else {
            return Fail(error: NetworkError.invalidURL)
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: urlRequest)
            .map(\.data)
            .mapError { NetworkError.requestFailed($0) }
            .eraseToAnyPublisher()
    }
    
    // MARK: - URL Request Builder
    private func buildURLRequest(for endpoint: APIEndpoint) -> URLRequest? {
        guard let url = URL(string: endpoint.baseURL + endpoint.path) else {
            return nil
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.allHTTPHeaderFields = endpoint.headers
        
        // Add authentication token if available
        if let token = getAuthToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // Add request body for POST/PUT/PATCH requests
        if let body = endpoint.body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        
        return request
    }
    
    // MARK: - Authentication Token
    private func getAuthToken() -> String? {
        // This will be implemented when we create the TokenManager
        return nil
    }
}

// MARK: - API Endpoint Protocol
protocol APIEndpoint {
    var baseURL: String { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: [String: String]? { get }
    var body: Data? { get }
    var queryParameters: [String: String]? { get }
}

// MARK: - HTTP Method
enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
    case PATCH = "PATCH"
}



// MARK: - API Response
struct APIResponse<T: Codable>: Codable {
    let success: Bool
    let data: T?
    let message: String?
    let errors: [String]?
    
    enum CodingKeys: String, CodingKey {
        case success, data, message, errors
    }
}

// MARK: - Paginated Response
struct PaginatedResponse<T: Codable>: Codable {
    let data: [T]
    let pagination: PaginationInfo
    
    enum CodingKeys: String, CodingKey {
        case data, pagination
    }
}

// MARK: - Pagination Info
struct PaginationInfo: Codable {
    let currentPage: Int
    let totalPages: Int
    let totalItems: Int
    let itemsPerPage: Int
    let hasNextPage: Bool
    let hasPreviousPage: Bool
    
    enum CodingKeys: String, CodingKey {
        case currentPage = "current_page"
        case totalPages = "total_pages"
        case totalItems = "total_items"
        case itemsPerPage = "items_per_page"
        case hasNextPage = "has_next_page"
        case hasPreviousPage = "has_previous_page"
    }
}

// MARK: - Retry Policy
struct RetryPolicy {
    let maxRetries: Int
    let retryDelay: TimeInterval
    let backoffMultiplier: Double
    
    static let `default` = RetryPolicy(
        maxRetries: 3,
        retryDelay: 1.0,
        backoffMultiplier: 2.0
    )
}

// MARK: - Network Service Extensions
extension NetworkService {
    func requestWithRetry<T: Codable>(
        _ endpoint: APIEndpoint,
        retryPolicy: RetryPolicy = .default
    ) -> AnyPublisher<T, NetworkError> {
        return request(endpoint)
            .catch { error -> AnyPublisher<T, NetworkError> in
                if case .noInternetConnection = error {
                    return Fail(error: error).eraseToAnyPublisher()
                }
                
                return Just(())
                    .delay(for: .seconds(retryPolicy.retryDelay), scheduler: DispatchQueue.main)
                    .flatMap { _ in
                        self.request(endpoint)
                    }
                    .retry(retryPolicy.maxRetries)
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
}

