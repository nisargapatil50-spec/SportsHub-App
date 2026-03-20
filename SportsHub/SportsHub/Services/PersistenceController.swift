//
//  PersistenceController.swift
//  SportsHub
//
//  Created by Nisarga Patil on 18/03/26.
//


// Services/PersistenceController.swift
// CoreData stack for local workout storage
 
internal import CoreData
 
struct PersistenceController {
    static let shared = PersistenceController()
 
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let context = result.container.viewContext
        // Insert sample workouts for previews
        for sample in Workout.samples {
            let entity = NSEntityDescription.insertNewObject(forEntityName: "Workout", into: context)
            entity.setValue(sample.id, forKey: "id")
            entity.setValue(sample.name, forKey: "name")
            entity.setValue(Int32(sample.duration), forKey: "duration")
            entity.setValue(Int32(sample.calories), forKey: "calories")
            entity.setValue(sample.date, forKey: "date")
            entity.setValue(sample.workoutType.rawValue, forKey: "workoutType")
        }
        try? context.save()
        return result
    }()
 
    let container: NSPersistentContainer
 
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "SportsHub")
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                // In production, handle gracefully
                fatalError("CoreData failed to load: \(error.localizedDescription)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
}
 

