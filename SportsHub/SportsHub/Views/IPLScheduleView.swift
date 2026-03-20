// Views/IPLScheduleView.swift

import SwiftUI

struct IPLScheduleView: View {
    @StateObject private var viewModel = IPLScheduleViewModel()
    @State private var selectedFilter: ScheduleFilter = .upcoming
    @State private var selectedTeam: String = "All"

    enum ScheduleFilter: String, CaseIterable {
        case upcoming = "Upcoming"
        case past     = "Results"
        case all      = "All Matches"
    }

    var filteredMatches: [IPLMatch] {
        switch selectedFilter {
        case .upcoming: return viewModel.upcomingMatches(team: selectedTeam)
        case .past:     return viewModel.pastMatches(team: selectedTeam)
        case .all:      return viewModel.allMatches(team: selectedTeam)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.groupedBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    // Header stats
                    headerBanner

                    // Real data badge
                    if viewModel.isUsingRealData {
                        HStack(spacing: 6) {
                            Circle().fill(.green).frame(width: 8, height: 8)
                            Text("Live data from CricAPI")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.green)
                            if let updated = viewModel.lastUpdated {
                                Text("· Updated \(updated, style: .relative) ago")
                                    .font(.caption)
                                    .foregroundStyle(AppColors.secondaryText)
                            }
                            Spacer()
                        }
                        .padding(.horizontal).padding(.vertical, 6)
                        .background(Color.green.opacity(0.08))
                    } else {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.caption).foregroundStyle(.orange)
                            Text("Sample data — Add CricAPI key for real schedule")
                                .font(.caption).foregroundStyle(.orange)
                            Spacer()
                        }
                        .padding(.horizontal).padding(.vertical, 6)
                        .background(Color.orange.opacity(0.08))
                    }

                    // Filter tabs
                    Picker("", selection: $selectedFilter) {
                        ForEach(ScheduleFilter.allCases, id: \.self) {
                            Text($0.rawValue).tag($0)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    // Team filter
                    teamFilter

                    // Match list
                    if viewModel.isLoading {
                        LoadingView(message: "Fetching IPL schedule...")
                    } else if filteredMatches.isEmpty {
                        EmptyStateView(
                            icon: "cricket.ball",
                            title: "No Matches",
                            subtitle: "No matches found for selected filter."
                        )
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredMatches) { match in
                                    IPLMatchCard(match: match)
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 20)
                        }
                        .refreshable {
                            await viewModel.fetchRealSchedule()
                        }
                    }
                }
            }
            .navigationTitle("🏏 IPL 2026")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await viewModel.fetchRealSchedule() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .task {
                await viewModel.fetchRealSchedule()
            }
        }
    }

    // MARK: - Header Banner
    private var headerBanner: some View {
        HStack(spacing: 0) {
            statCell(value: "\($viewModel.matches.count)", label: "Matches")
            Divider().frame(height: 40)
            statCell(value: "10", label: "Teams")
            Divider().frame(height: 40)
            statCell(value: "\(viewModel.upcomingMatches().count)", label: "Upcoming")
            Divider().frame(height: 40)
            statCell(value: "Mar–May", label: "Season")
        }
        .padding(.vertical, 12)
        .background(LinearGradient(
            colors: [Color(red: 0.1, green: 0.6, blue: 0.3),
                     Color(red: 0.05, green: 0.35, blue: 0.15)],
            startPoint: .leading, endPoint: .trailing))
    }

    private func statCell(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.headline.weight(.bold)).foregroundStyle(.white)
            Text(label).font(.caption2).foregroundStyle(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Team Filter
    private var teamFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.allTeams, id: \.self) { team in
                    Button {
                        selectedTeam = team
                    } label: {
                        Text(team)
                            .font(.caption.weight(selectedTeam == team ? .bold : .regular))
                            .foregroundStyle(selectedTeam == team ? .white : AppColors.primaryText)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(
                                selectedTeam == team
                                ? Color(red: 0.1, green: 0.6, blue: 0.3)
                                : AppColors.secondaryBackground)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }
}

// MARK: - IPL Match Card
struct IPLMatchCard: View {
    let match: IPLMatch

    var body: some View {
        CardView {
            VStack(spacing: 10) {
                // Top: match number, type, today badge
                HStack {
                    Text("Match \(match.matchNumber)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColors.secondaryText)
                    Spacer()
                    Text(match.matchType.rawValue)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(match.matchType.color)
                        .clipShape(Capsule())
                    if match.isToday {
                        Text("TODAY")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(Color.red)
                            .clipShape(Capsule())
                    }
                }

                Divider()

                // Teams
                HStack(spacing: 0) {
                    // Home team
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    colors: [match.homeTeam.primaryColor,
                                             match.homeTeam.secondaryColor],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing))
                                .frame(width: 50, height: 50)
                            Text(match.homeTeam.emoji).font(.title2)
                        }
                        Text(match.homeTeam.shortName)
                            .font(.subheadline.weight(.bold))
                        Text(match.homeTeam.name)
                            .font(.caption2)
                            .foregroundStyle(AppColors.secondaryText)
                            .lineLimit(1)
                        // Show score if past match
                        if let score = match.homeScore {
                            Text(score)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppColors.primaryText)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    // Centre
                    VStack(spacing: 4) {
                        Text("VS")
                            .font(.caption.weight(.black))
                            .foregroundStyle(AppColors.secondaryText)
                        if match.isPast {
                            Text("FT")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.gray)
                        } else {
                            Text(match.time + " IST")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(match.isToday ? .red : AppColors.secondaryText)
                        }
                    }
                    .frame(width: 60)

                    // Away team
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    colors: [match.awayTeam.primaryColor,
                                             match.awayTeam.secondaryColor],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing))
                                .frame(width: 50, height: 50)
                            Text(match.awayTeam.emoji).font(.title2)
                        }
                        Text(match.awayTeam.shortName)
                            .font(.subheadline.weight(.bold))
                        Text(match.awayTeam.name)
                            .font(.caption2)
                            .foregroundStyle(AppColors.secondaryText)
                            .lineLimit(1)
                        if let score = match.awayScore {
                            Text(score)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(AppColors.primaryText)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                // Result (if past)
                if let result = match.result, match.isPast {
                    Text(result)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(Color.green.opacity(0.8))
                        .clipShape(Capsule())
                }

                Divider()

                // Venue & Date
                HStack {
                    Label(match.venue, systemImage: "mappin.circle.fill")
                        .font(.caption)
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                    Spacer()
                    Text(match.formattedDate)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(match.isToday ? .red : AppColors.tertiaryText)
                }
            }
            .padding(14)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(match.isToday ? Color.red.opacity(0.5) : .clear, lineWidth: 2)
        )
    }
}

#Preview {
    IPLScheduleView()
}
