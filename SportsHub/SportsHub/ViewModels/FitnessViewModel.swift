// ViewModels/FitnessViewModel.swift

import SwiftUI
internal import CoreData
import Combine

struct WorkoutChartData: Identifiable {
    let id = UUID()
    let label: String
    let calories: Double
    let minutes: Double
    let date: Date
}

class FitnessViewModel: ObservableObject {
    @Published var workouts: [Workout] = []
    @Published var isShowingAddWorkout: Bool = false
    @Published var totalCalories: Int = 0
    @Published var totalMinutes: Int = 0
    @Published var weeklyWorkouts: Int = 0
    @Published var chartData: [WorkoutChartData] = []
    @Published var chartMode: ChartMode = .weekly

    enum ChartMode: String, CaseIterable {
        case weekly = "Week"
        case monthly = "Month"
    }

    private var _context: NSManagedObjectContext?
    private var context: NSManagedObjectContext {
        if let ctx = _context { return ctx }
        let ctx = PersistenceController.shared.container.viewContext
        _context = ctx
        return ctx
    }

    init() {}

    func fetchWorkouts() {
        let request: NSFetchRequest<WorkoutEntity> = WorkoutEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutEntity.date, ascending: false)]
        do {
            let entities = try context.fetch(request)
            self.workouts = entities.map { $0.toWorkout() }
            calculateStats()
            buildChartData()
        } catch {
            print("Failed to fetch workouts: \(error)")
        }
    }

    func addWorkout(name: String, duration: Int, calories: Int,
                    workoutType: Workout.WorkoutType, date: Date = Date()) {
        let entity = WorkoutEntity(context: context)
        entity.id = UUID()
        entity.name = name
        entity.duration = Int32(duration)
        entity.calories = Int32(calories)
        entity.date = date
        entity.workoutType = workoutType.rawValue
        saveContext()
        fetchWorkouts()
    }

    func deleteWorkout(at offsets: IndexSet) {
        let request: NSFetchRequest<WorkoutEntity> = WorkoutEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutEntity.date, ascending: false)]
        if let entities = try? context.fetch(request) {
            offsets.forEach { index in
                if index < entities.count { context.delete(entities[index]) }
            }
        }
        saveContext()
        fetchWorkouts()
    }

    private func calculateStats() {
        totalCalories = workouts.reduce(0) { $0 + $1.calories }
        totalMinutes = workouts.reduce(0) { $0 + $1.duration }
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents(
            [.yearForWeekOfYear, .weekOfYear], from: Date()))!
        weeklyWorkouts = workouts.filter { $0.date >= startOfWeek }.count
    }

    func buildChartData() {
        let calendar = Calendar.current
        let formatter = DateFormatter()

        if chartMode == .weekly {
            formatter.dateFormat = "EEE"
            let days = (0..<7).compactMap {
                calendar.date(byAdding: .day, value: -$0, to: Date())
            }.reversed() as [Date]
            chartData = days.map { day in
                let dw = workouts.filter { calendar.isDate($0.date, inSameDayAs: day) }
                return WorkoutChartData(
                    label: formatter.string(from: day),
                    calories: Double(dw.reduce(0) { $0 + $1.calories }),
                    minutes: Double(dw.reduce(0) { $0 + $1.duration }),
                    date: day
                )
            }
        } else {
            formatter.dateFormat = "MMM d"
            let weeks = (0..<4).compactMap {
                calendar.date(byAdding: .weekOfYear, value: -$0, to: Date())
            }.reversed() as [Date]
            chartData = weeks.map { weekStart in
                let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart
                let ww = workouts.filter { $0.date >= weekStart && $0.date < weekEnd }
                return WorkoutChartData(
                    label: formatter.string(from: weekStart),
                    calories: Double(ww.reduce(0) { $0 + $1.calories }),
                    minutes: Double(ww.reduce(0) { $0 + $1.duration }),
                    date: weekStart
                )
            }
        }
    }

    private func saveContext() {
        guard context.hasChanges else { return }
        try? context.save()
    }
}
