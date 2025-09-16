import CoreData
import Foundation

class PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Only create sample data for SwiftUI previews
        #if DEBUG
        createSampleData(in: viewContext)
        #endif
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Buffr")
        
        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }
        
        // Configure persistent store
        let storeDescription = container.persistentStoreDescriptions.first
        storeDescription?.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        storeDescription?.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
        
        container.loadPersistentStores(completionHandler: { [weak self] (storeDescription, error) in
            if let error = error as NSError? {
                // Production error handling
                print("Core Data error: \(error), \(error.userInfo)")
                
                // Log to analytics service
                #if !DEBUG
                // AnalyticsService.shared.logError("CoreData_LoadStore_Failed", error: error)
                #endif
                
                // Attempt recovery for production
                if !inMemory {
                    self?.attemptStoreRecovery()
                }
            }
        })
        
        // Configure view context
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        // Set up background context for heavy operations
        setupBackgroundContext()
    }
    
    // MARK: - Background Context Setup
    private func setupBackgroundContext() {
        let backgroundContext = container.newBackgroundContext()
        backgroundContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        backgroundContext.automaticallyMergesChangesFromParent = true
    }
    
    // MARK: - Store Recovery for Production
    private func attemptStoreRecovery() {
        // Production store recovery strategy
        print("Attempting Core Data store recovery...")
        
        // Try to remove corrupted store and recreate
        if let storeURL = container.persistentStoreDescriptions.first?.url {
            do {
                // Remove corrupted store
                try FileManager.default.removeItem(at: storeURL)
                print("Removed corrupted store, recreating...")
                
                // Reload with clean store
                container.loadPersistentStores { [weak self] _, error in
                    if let error = error {
                        print("Store recovery failed: \(error)")
                        // Last resort: use in-memory store
                        self?.setupInMemoryFallback()
                    } else {
                        print("Store recovery successful")
                    }
                }
            } catch {
                print("Failed to remove corrupted store: \(error)")
                setupInMemoryFallback()
            }
        } else {
            setupInMemoryFallback()
        }
    }
    
    private func setupInMemoryFallback() {
        // Last resort: in-memory store for production
        print("Setting up in-memory fallback store")
        let fallbackDescription = NSPersistentStoreDescription()
        fallbackDescription.type = NSInMemoryStoreType
        fallbackDescription.url = URL(fileURLWithPath: "/dev/null")
        
        container.persistentStoreDescriptions = [fallbackDescription]
        container.loadPersistentStores { _, error in
            if let error = error {
                print("In-memory fallback failed: \(error)")
                // This is a critical failure - app cannot function
            } else {
                print("In-memory fallback successful")
            }
        }
    }
    
    static func createSampleData(in context: NSManagedObjectContext) {
        // Dummy implementation for sample data creation
    }
}
