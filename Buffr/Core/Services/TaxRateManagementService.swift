import Foundation
import Combine

/**
 * Tax Rate Management Service
 * Manages tax rate configurations for multiple years
 * Integrates with Fineract for dynamic tax rate updates
 */

// MARK: - Tax Rate Management Service

class TaxRateManagementService: ObservableObject {
    private let apiClient: APIClient
    private let fineractService: FineractAPIService
    private var cancellables = Set<AnyCancellable>()
    
    @Published var isLoading = false
    @Published var error: Error?
    @Published var availableTaxYears: [Int] = []
    @Published var currentTaxYear: Int = Calendar.current.component(.year, from: Date())
    
    // Cache for tax configurations
    private var taxConfigurations: [Int: TaxYearConfiguration] = [:]
    
    init(apiClient: APIClient, fineractService: FineractAPIService) {
        self.apiClient = apiClient
        self.fineractService = fineractService
        loadAvailableTaxYears()
    }
    
    // MARK: - Public Methods
    
    /// Get available tax years
    func getAvailableTaxYears() -> AnyPublisher<[Int], Error> {
        return Just(availableTaxYears)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    /// Get tax configuration for a specific year
    func getTaxConfiguration(for year: Int) -> AnyPublisher<TaxYearConfiguration, Error> {
        if let cached = taxConfigurations[year] {
            return Just(cached)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        
        return loadTaxConfiguration(for: year)
    }
    
    /// Add new tax year configuration
    func addTaxYearConfiguration(_ config: TaxYearConfiguration) -> AnyPublisher<Void, Error> {
        taxConfigurations[config.year] = config
        
        if !availableTaxYears.contains(config.year) {
            availableTaxYears.append(config.year)
            availableTaxYears.sort { $0 > $1 }
        }
        
        return saveTaxConfiguration(config)
    }
    
    /// Update existing tax year configuration
    func updateTaxYearConfiguration(_ config: TaxYearConfiguration) -> AnyPublisher<Void, Error> {
        taxConfigurations[config.year] = config
        return saveTaxConfiguration(config)
    }
    
    /// Sync tax rates with Fineract
    func syncWithFineract() -> AnyPublisher<Void, Error> {
        isLoading = true
        
        return fineractService.getTaxComponents()
            .flatMap { [weak self] components -> AnyPublisher<Void, Error> in
                guard let self = self else {
                    return Fail(error: TaxRateManagementError.serviceUnavailable)
                        .eraseToAnyPublisher()
                }
                
                return self.updateTaxConfigurationsFromFineract(components: components)
            }
            .handleEvents(
                receiveCompletion: { [weak self] _ in
                    self?.isLoading = false
                }
            )
            .eraseToAnyPublisher()
    }
    
    /// Get tax rate history for a specific year range
    func getTaxRateHistory(from startYear: Int, to endYear: Int) -> AnyPublisher<[TaxYearConfiguration], Error> {
        let years = Array(startYear...endYear)
        let publishers = years.map { year in
            getTaxConfiguration(for: year)
        }
        
        return Publishers.MergeMany(publishers)
            .collect()
            .eraseToAnyPublisher()
    }
    
    /// Predict tax rates for future years based on historical data
    func predictTaxRates(for year: Int) -> AnyPublisher<TaxYearConfiguration, Error> {
        return getTaxRateHistory(from: year - 5, to: year - 1)
            .map { [weak self] configurations in
                self?.createPredictedTaxConfiguration(for: year, basedOn: configurations) ?? TaxYearConfiguration(
                    id: "predicted_\(year)",
                    year: year,
                    startDate: Date(),
                    endDate: Date(),
                    individualBrackets: [],
                    corporateRate: 0.30,
                    sezRate: 0.20,
                    dividendTaxRate: 0.10,
                    vatRate: 0.15,
                    keyChanges: ["Predicted rates based on historical data"],
                    isActive: false,
                    lastUpdated: Date()
                )
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Private Methods
    
    private func loadAvailableTaxYears() {
        // Load available tax years from storage or API
        let currentYear = Calendar.current.component(.year, from: Date())
        availableTaxYears = Array((currentYear - 5)...(currentYear + 5))
    }
    
    private func loadTaxConfiguration(for year: Int) -> AnyPublisher<TaxYearConfiguration, Error> {
        // Try to load from Fineract first, then fall back to defaults
        return fineractService.getTaxComponents()
            .map { [weak self] components in
                self?.createTaxConfigFromFineract(year: year, components: components)
            }
            .catch { [weak self] _ in
                // Fall back to default configuration
                Just(self?.createDefaultTaxConfig(year: year) ?? TaxYearConfiguration(
                    id: "default_\(year)",
                    year: year,
                    startDate: Date(),
                    endDate: Date(),
                    individualBrackets: [],
                    corporateRate: 0.30,
                    sezRate: 0.20,
                    dividendTaxRate: 0.10,
                    vatRate: 0.15,
                    keyChanges: [],
                    isActive: false,
                    lastUpdated: Date()
                ))
            }
            .eraseToAnyPublisher()
    }
    
    private func createDefaultTaxConfig(year: Int) -> TaxYearConfiguration {
        let startDate = Calendar.current.date(from: DateComponents(year: year, month: 1, day: 1)) ?? Date()
        let endDate = Calendar.current.date(from: DateComponents(year: year, month: 12, day: 31)) ?? Date()
        
        // Default tax brackets based on year
        let brackets = getDefaultTaxBrackets(for: year)
        
        return TaxYearConfiguration(
            id: "default_\(year)",
            year: year,
            startDate: startDate,
            endDate: endDate,
            individualBrackets: brackets,
            corporateRate: getDefaultCorporateRate(for: year),
            sezRate: 0.20,
            dividendTaxRate: 0.10,
            vatRate: 0.15,
            keyChanges: getKeyChangesForYear(year),
            isActive: year >= Calendar.current.component(.year, from: Date()),
            lastUpdated: Date()
        )
    }
    
    private func getDefaultTaxBrackets(for year: Int) -> [TaxBracket] {
        switch year {
        case 2024:
            return [
                TaxBracket(minIncome: 0, maxIncome: 50000, rate: 0.00, description: "Tax-free threshold", isActive: true),
                TaxBracket(minIncome: 50001, maxIncome: 100000, rate: 0.18, description: "18% bracket", isActive: true),
                TaxBracket(minIncome: 100001, maxIncome: 300000, rate: 0.25, description: "25% bracket", isActive: true),
                TaxBracket(minIncome: 300001, maxIncome: 500000, rate: 0.28, description: "28% bracket", isActive: true),
                TaxBracket(minIncome: 500001, maxIncome: 1000000, rate: 0.30, description: "30% bracket", isActive: true),
                TaxBracket(minIncome: 1000001, maxIncome: nil, rate: 0.32, description: "32% bracket", isActive: true)
            ]
        case 2025:
            return [
                TaxBracket(minIncome: 0, maxIncome: 50000, rate: 0.00, description: "Tax-free threshold", isActive: true),
                TaxBracket(minIncome: 50001, maxIncome: 100000, rate: 0.18, description: "18% bracket", isActive: true),
                TaxBracket(minIncome: 100001, maxIncome: 300000, rate: 0.25, description: "25% bracket", isActive: true),
                TaxBracket(minIncome: 300001, maxIncome: 500000, rate: 0.28, description: "28% bracket", isActive: true),
                TaxBracket(minIncome: 500001, maxIncome: 1000000, rate: 0.30, description: "30% bracket", isActive: true),
                TaxBracket(minIncome: 1000001, maxIncome: nil, rate: 0.32, description: "32% bracket", isActive: true)
            ]
        case 2026:
            return [
                TaxBracket(minIncome: 0, maxIncome: 55000, rate: 0.00, description: "Tax-free threshold (increased)", isActive: true),
                TaxBracket(minIncome: 55001, maxIncome: 110000, rate: 0.18, description: "18% bracket", isActive: true),
                TaxBracket(minIncome: 110001, maxIncome: 320000, rate: 0.25, description: "25% bracket", isActive: true),
                TaxBracket(minIncome: 320001, maxIncome: 520000, rate: 0.28, description: "28% bracket", isActive: true),
                TaxBracket(minIncome: 520001, maxIncome: 1050000, rate: 0.30, description: "30% bracket", isActive: true),
                TaxBracket(minIncome: 1050001, maxIncome: nil, rate: 0.32, description: "32% bracket", isActive: true)
            ]
        default:
            // For future years, use inflation-adjusted brackets
            return getInflatedTaxBrackets(for: year)
        }
    }
    
    private func getInflatedTaxBrackets(for year: Int) -> [TaxBracket] {
        let baseYear = 2025
        let inflationRate = 0.05 // 5% annual inflation assumption
        let yearsDifference = year - baseYear
        let inflationMultiplier = pow(1 + inflationRate, Double(yearsDifference))
        
        let baseBrackets = getDefaultTaxBrackets(for: baseYear)
        
        return baseBrackets.map { bracket in
            let inflatedMin = bracket.minIncome * Decimal(inflationMultiplier)
            let inflatedMax = bracket.maxIncome.map { $0 * Decimal(inflationMultiplier) }
            
            return TaxBracket(
                minIncome: inflatedMin,
                maxIncome: inflatedMax,
                rate: bracket.rate,
                description: "\(bracket.description) (inflation-adjusted)",
                isActive: bracket.isActive
            )
        }
    }
    
    private func getDefaultCorporateRate(for year: Int) -> Decimal {
        switch year {
        case 2024:
            return 0.32 // 32% for 2024
        case 2025...:
            return 0.30 // 30% for 2025 and beyond
        default:
            return 0.30
        }
    }
    
    private func getKeyChangesForYear(_ year: Int) -> [String] {
        switch year {
        case 2024:
            return ["Standard corporate tax rate: 32%", "SEZ rate: 20%"]
        case 2025:
            return ["Corporate tax rate reduced to 30%", "New tax brackets implemented"]
        case 2026:
            return ["Tax-free threshold increased to N$55,000", "Bracket adjustments for inflation"]
        case 2027:
            return ["Expected digital tax implementation", "SEZ benefits extended"]
        default:
            return ["Tax rates adjusted for inflation", "Future reforms planned"]
        }
    }
    
    private func createTaxConfigFromFineract(year: Int, components: [FineractTaxComponent]) -> TaxYearConfiguration {
        let startDate = Calendar.current.date(from: DateComponents(year: year, month: 1, day: 1)) ?? Date()
        let endDate = Calendar.current.date(from: DateComponents(year: year, month: 12, day: 31)) ?? Date()
        
        // Extract tax brackets from Fineract components
        let brackets = components
            .filter { $0.taxType == .income && $0.isActive }
            .map { component in
                TaxBracket(
                    minIncome: 0, // This would need to be extracted from Fineract data
                    maxIncome: nil,
                    rate: component.percentage,
                    description: component.name,
                    isActive: component.isActive
                )
            }
        
        // Extract rates from Fineract
        let corporateComponent = components.first { $0.taxType == .corporate }
        let sezComponent = components.first { $0.taxType == .sez }
        let vatComponent = components.first { $0.taxType == .vat }
        let dividendComponent = components.first { $0.taxType == .dividend }
        
        return TaxYearConfiguration(
            id: "fineract_\(year)",
            year: year,
            startDate: startDate,
            endDate: endDate,
            individualBrackets: brackets.isEmpty ? getDefaultTaxBrackets(for: year) : brackets,
            corporateRate: corporateComponent?.percentage ?? getDefaultCorporateRate(for: year),
            sezRate: sezComponent?.percentage ?? 0.20,
            dividendTaxRate: dividendComponent?.percentage ?? 0.10,
            vatRate: vatComponent?.percentage ?? 0.15,
            keyChanges: ["Loaded from Fineract"],
            isActive: true,
            lastUpdated: Date()
        )
    }
    
    private func updateTaxConfigurationsFromFineract(components: [FineractTaxComponent]) -> AnyPublisher<Void, Error> {
        // Update existing configurations with Fineract data
        for year in availableTaxYears {
            let updatedConfig = createTaxConfigFromFineract(year: year, components: components)
            taxConfigurations[year] = updatedConfig
        }
        
        return saveAllTaxConfigurations()
    }
    
    private func createPredictedTaxConfiguration(for year: Int, basedOn configurations: [TaxYearConfiguration]) -> TaxYearConfiguration {
        let startDate = Calendar.current.date(from: DateComponents(year: year, month: 1, day: 1)) ?? Date()
        let endDate = Calendar.current.date(from: DateComponents(year: year, month: 12, day: 31)) ?? Date()
        
        // Calculate average rates from historical data
        let avgCorporateRate = configurations.map { $0.corporateRate }.reduce(0, +) / Decimal(configurations.count)
        let avgSezRate = configurations.map { $0.sezRate }.reduce(0, +) / Decimal(configurations.count)
        let avgVatRate = configurations.map { $0.vatRate }.reduce(0, +) / Decimal(configurations.count)
        
        // Predict brackets based on inflation
        let predictedBrackets = getInflatedTaxBrackets(for: year)
        
        return TaxYearConfiguration(
            id: "predicted_\(year)",
            year: year,
            startDate: startDate,
            endDate: endDate,
            individualBrackets: predictedBrackets,
            corporateRate: avgCorporateRate,
            sezRate: avgSezRate,
            dividendTaxRate: 0.10,
            vatRate: avgVatRate,
            keyChanges: ["Predicted rates based on historical data and inflation"],
            isActive: false,
            lastUpdated: Date()
        )
    }
    
    private func saveTaxConfiguration(_ config: TaxYearConfiguration) -> AnyPublisher<Void, Error> {
        // Save to local storage or API
        return Future<Void, Error> { promise in
            // Implementation would save to Core Data or API
            promise(.success(()))
        }
        .eraseToAnyPublisher()
    }
    
    private func saveAllTaxConfigurations() -> AnyPublisher<Void, Error> {
        // Save all configurations
        return Future<Void, Error> { promise in
            // Implementation would save to Core Data or API
            promise(.success(()))
        }
        .eraseToAnyPublisher()
    }
}

// MARK: - Errors

enum TaxRateManagementError: Error, LocalizedError {
    case serviceUnavailable
    case invalidTaxYear
    case configurationNotFound
    case fineractIntegrationFailed
    case predictionFailed
    
    var errorDescription: String? {
        switch self {
        case .serviceUnavailable:
            return "Tax rate management service is currently unavailable"
        case .invalidTaxYear:
            return "Invalid tax year specified"
        case .configurationNotFound:
            return "Tax configuration not found for the specified year"
        case .fineractIntegrationFailed:
            return "Failed to integrate with Fineract tax system"
        case .predictionFailed:
            return "Failed to predict tax rates for the specified year"
        }
    }
}
