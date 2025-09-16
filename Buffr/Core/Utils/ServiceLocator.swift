import Foundation
import CoreData

// MARK: - Service Locator Protocol
protocol ServiceLocatorProtocol {
    func register<T>(_ service: T, for type: T.Type)
    func resolve<T>(_ type: T.Type) -> T?
    func unregister<T>(_ type: T.Type)
}

// MARK: - Service Locator Implementation
class ServiceLocator: ServiceLocatorProtocol {
    static let shared = ServiceLocator()
    
    private var services: [String: Any] = [:]
    private let queue = DispatchQueue(label: "ServiceLocator", attributes: .concurrent)
    
    private init() {}
    
    func register<T>(_ service: T, for type: T.Type) {
        let key = String(describing: type)
        queue.async(flags: .barrier) {
            self.services[key] = service
        }
    }
    
    func resolve<T>(_ type: T.Type) -> T? {
        let key = String(describing: type)
        return queue.sync {
            return services[key] as? T
        }
    }
    
    func unregister<T>(_ type: T.Type) {
        let key = String(describing: type)
        queue.async(flags: .barrier) {
            self.services.removeValue(forKey: key)
        }
    }
}

// MARK: - Dependency Container
class DependencyContainer {
    static let shared = DependencyContainer()
    
    private let serviceLocator = ServiceLocator.shared
    private let persistentContainer: NSPersistentContainer
    
    private init() {
        // Initialize Core Data stack
        self.persistentContainer = NSPersistentContainer(name: "Buffr")
        self.persistentContainer.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data error: \(error)")
            }
        }
        
        // Register core services
        registerCoreServices()
    }
    
    private func registerCoreServices() {
        // Core Data Context
        serviceLocator.register(persistentContainer.viewContext, for: NSManagedObjectContext.self)
        
        // Network Services - Only register services that actually exist
        let networkService = NetworkService()
        serviceLocator.register(networkService, for: NetworkServiceProtocol.self)
        
        let apiClient = APIClient(networkService: networkService)
        serviceLocator.register(apiClient, for: APIClientProtocol.self)
        
        // Note: Other services will be registered as they are implemented
    }
    
    // MARK: - Service Resolution Helpers
    func resolve<T>(_ type: T.Type) -> T {
        guard let service = serviceLocator.resolve(type) else {
            fatalError("Service of type \(type) not registered")
        }
        return service
    }
    
    // MARK: - Core Data Context
    var viewContext: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    var backgroundContext: NSManagedObjectContext {
        return persistentContainer.newBackgroundContext()
    }
    
    // MARK: - Save Context
    func saveContext() {
        let context = persistentContainer.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
}

// MARK: - Service Protocol Extensions
extension ServiceLocator {
    // Convenience methods for common services - only include services that exist
    var networkService: NetworkServiceProtocol {
        return resolve(NetworkServiceProtocol.self)!
    }
    
    var apiClient: APIClientProtocol {
        return resolve(APIClientProtocol.self)!
    }
    
    // Note: Other service convenience methods will be added as services are implemented
}

// MARK: - Service Protocols (to be implemented)
// Note: These protocols are defined in their respective service files

