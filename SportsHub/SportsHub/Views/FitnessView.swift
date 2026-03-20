// Views/FitnessView.swift

import SwiftUI
import Charts

struct FitnessView: View {
    @StateObject private var viewModel = FitnessViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.groupedBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        statsRow
                            .padding(.horizontal)
                            .padding(.top, 8)
                        chartSection
                            .padding(.horizontal)
                        workoutList
                    }
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("Fitness")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.isShowingAddWorkout = true
                    } label: {
                        Image(systemName: "plus.circle.fill").font(.title3)
                    }
                }
            }
            // ✅ Fix: call fetchWorkouts() here, NOT in init
            .task {
                viewModel.fetchWorkouts()
            }
            .onChange(of: viewModel.chartMode) { _, _ in
                viewModel.buildChartData()
            }
            .sheet(isPresented: $viewModel.isShowingAddWorkout, onDismiss: {
                viewModel.fetchWorkouts()
            }) {
                AddWorkoutSheet(viewModel: viewModel)
            }
        }
    }

    // MARK: - Stats Row
    private var statsRow: some View {
        HStack(spacing: 12) {
            StatSummaryCard(icon: "flame.fill", value: "\(viewModel.totalCalories)",
                            label: "Total Cal", color: .orange)
            StatSummaryCard(icon: "clock.fill", value: "\(viewModel.totalMinutes)m",
                            label: "Total Time", color: AppColors.accentFallback)
            StatSummaryCard(icon: "calendar", value: "\(viewModel.weeklyWorkouts)",
                            label: "This Week", color: .green)
        }
    }

    // MARK: - Chart Section
    private var chartSection: some View {
        CardView {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Activity").font(.headline)
                    Spacer()
                    Picker("", selection: $viewModel.chartMode) {
                        ForEach(FitnessViewModel.ChartMode.allCases, id: \.self) {
                            Text($0.rawValue).tag($0)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 130)
                }

                if viewModel.chartData.isEmpty ||
                    viewModel.chartData.allSatisfy({ $0.calories == 0 && $0.minutes == 0 }) {
                    Text("Log workouts to see your activity chart.")
                        .font(.subheadline)
                        .foregroundStyle(AppColors.secondaryText)
                        .frame(maxWidth: .infinity, minHeight: 120, alignment: .center)
                } else {
                    // Calories Bar Chart
                    Chart(viewModel.chartData) { item in
                        BarMark(
                            x: .value("Day", item.label),
                            y: .value("Calories", item.calories)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AppColors.fitnessOrange, AppColors.fitnessOrange.opacity(0.5)],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                        .cornerRadius(6)
                    }
                    .chartYAxis { AxisMarks(position: .leading) }
                    .frame(height: 160)

                    // Duration Line Chart
                    Chart(viewModel.chartData) { item in
                        LineMark(
                            x: .value("Day", item.label),
                            y: .value("Minutes", item.minutes)
                        )
                        .foregroundStyle(AppColors.accentFallback)
                        .lineStyle(StrokeStyle(lineWidth: 2.5))

                        PointMark(
                            x: .value("Day", item.label),
                            y: .value("Minutes", item.minutes)
                        )
                        .foregroundStyle(AppColors.accentFallback)
                        .symbolSize(40)
                    }
                    .chartYAxis { AxisMarks(position: .leading) }
                    .frame(height: 100)

                    // Legend
                    HStack(spacing: 16) {
                        HStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(AppColors.fitnessOrange)
                                .frame(width: 12, height: 12)
                            Text("Calories").font(.caption).foregroundStyle(AppColors.secondaryText)
                        }
                        HStack(spacing: 4) {
                            Circle()
                                .fill(AppColors.accentFallback)
                                .frame(width: 10, height: 10)
                            Text("Minutes").font(.caption).foregroundStyle(AppColors.secondaryText)
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    // MARK: - Workout List
    @ViewBuilder
    private var workoutList: some View {
        if viewModel.workouts.isEmpty {
            EmptyStateView(
                icon: "figure.run.circle",
                title: "No Workouts Yet",
                subtitle: "Tap + to log your first workout."
            )
            .frame(height: 200)
        } else {
            VStack(spacing: 0) {
                SectionHeader(title: "Recent Workouts")
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.workouts) { workout in
                        WorkoutRowView(workout: workout)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    if let idx = viewModel.workouts.firstIndex(where: { $0.id == workout.id }) {
                                        viewModel.deleteWorkout(at: IndexSet([idx]))
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - StatSummaryCard
struct StatSummaryCard: View {
    var icon: String
    var value: String
    var label: String
    var color: Color

    var body: some View {
        CardView {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.title2).foregroundStyle(color)
                Text(value)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .foregroundStyle(AppColors.primaryText)
                Text(label).font(.caption2).foregroundStyle(AppColors.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
    }
}

// MARK: - WorkoutRowView
struct WorkoutRowView: View {
    let workout: Workout

    var body: some View {
        CardView {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppColors.fitnessOrange.opacity(0.15))
                        .frame(width: 50, height: 50)
                    Image(systemName: workout.workoutType.icon)
                        .font(.title3)
                        .foregroundStyle(AppColors.fitnessOrange)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(workout.name).font(.headline).foregroundStyle(AppColors.primaryText)
                    HStack(spacing: 10) {
                        Label("\(workout.duration) min", systemImage: "clock")
                        Label("\(workout.calories) cal", systemImage: "flame")
                    }
                    .font(.caption).foregroundStyle(AppColors.secondaryText)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(workout.date, style: .date)
                        .font(.caption2).foregroundStyle(AppColors.tertiaryText)
                    Text(workout.workoutType.rawValue)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(AppColors.fitnessOrange)
                        .clipShape(Capsule())
                }
            }
            .padding(14)
        }
    }
}

// MARK: - AddWorkoutSheet
struct AddWorkoutSheet: View {
    @ObservedObject var viewModel: FitnessViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name: String = ""
    @State private var duration: String = ""
    @State private var calories: String = ""
    @State private var selectedType: Workout.WorkoutType = .running
    @State private var showValidationError = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Workout Details") {
                    TextField("Workout name (e.g. Morning Run)", text: $name)
                    Picker("Type", selection: $selectedType) {
                        ForEach(Workout.WorkoutType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon).tag(type)
                        }
                    }
                }
                Section("Metrics") {
                    HStack {
                        Text("Duration")
                        Spacer()
                        TextField("minutes", text: $duration)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                    HStack {
                        Text("Calories")
                        Spacer()
                        TextField("kcal", text: $calories)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                if showValidationError {
                    Section {
                        Label("Please fill in all fields with valid values.",
                              systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("New Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { saveWorkout() }.fontWeight(.semibold)
                }
            }
        }
    }

    private func saveWorkout() {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
              let dur = Int(duration), dur > 0,
              let cal = Int(calories), cal >= 0 else {
            showValidationError = true
            return
        }
        viewModel.addWorkout(
            name: name.trimmingCharacters(in: .whitespaces),
            duration: dur,
            calories: cal,
            workoutType: selectedType
        )
        dismiss()
    }
}

#Preview {
    FitnessView()
}
