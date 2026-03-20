//
//  Workout.swift
//  SportsHub
//
//  Created by Nisarga Patil on 18/03/26.
//


// Models/Workout.swift
// Model representing a fitness workout entry
 
import Foundation
internal import CoreData
 
// MARK: - Swift Model (used in UI)
struct Workout: Identifiable {
    let id: UUID
    var name: String
    var duration: Int        // in minutes
    var calories: Int
    var date: Date
    var workoutType: WorkoutType
 
    enum WorkoutType: String, CaseIterable {
        case running = "Running"
        case cycling = "Cycling"
        case swimming = "Swimming"
        case weightlifting = "Weightlifting"
        case yoga = "Yoga"
        case football = "Football"
        case basketball = "Basketball"
        case other = "Other"
 
        var icon: String {
            switch self {
            case .running: return "figure.run"
            case .cycling: return "bicycle"
            case .swimming: return "figure.pool.swim"
            case .weightlifting: return "dumbbell.fill"
            case .yoga: return "figure.mind.and.body"
            case .football: return "soccerball"
            case .basketball: return "basketball.fill"
            case .other: return "bolt.heart.fill"
            }
        }
    }
 
    init(id: UUID = UUID(), name: String, duration: Int, calories: Int,
         date: Date = Date(), workoutType: WorkoutType = .other) {
        self.id = id
        self.name = name
        self.duration = duration
        self.calories = calories
        self.date = date
        self.workoutType = workoutType
    }
}
 
// MARK: - CoreData Entity Conversion
extension WorkoutEntity {
    func toWorkout() -> Workout {
        Workout(
            id: id ?? UUID(),
            name: name ?? "Unnamed",
            duration: Int(duration),
            calories: Int(calories),
            date: date ?? Date(),
            workoutType: Workout.WorkoutType(rawValue: workoutType ?? "Other") ?? .other
        )
    }
}
 
// MARK: - Sample Data
extension Workout {
    static let samples: [Workout] = [
        Workout(name: "Morning Run", duration: 45, calories: 380,
                date: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
                workoutType: .running),
        Workout(name: "Gym Session", duration: 60, calories: 520,
                date: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
                workoutType: .weightlifting),
        Workout(name: "Yoga Flow", duration: 30, calories: 180,
                date: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
                workoutType: .yoga),
    ]
}
 
