// Views/LiveScoresView.swift

import SwiftUI

struct LiveScoresView: View {
    @StateObject private var viewModel = LiveScoresViewModel()
    @State private var showIPLSchedule = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.groupedBackground.ignoresSafeArea()
                if viewModel.selectedSport == nil {
                    SportSelectionView(viewModel: viewModel, showIPLSchedule: $showIPLSchedule)
                } else {
                    SportMatchesView(viewModel: viewModel, showIPLSchedule: $showIPLSchedule)
                }
            }
            .navigationTitle(viewModel.selectedSport == nil ? "Sports" : viewModel.selectedSport!.name)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if viewModel.selectedSport != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            withAnimation(.spring()) { viewModel.goBack() }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("Sports")
                            }
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            Task {
                                if let sport = viewModel.selectedSport {
                                    await viewModel.loadMatches(for: sport)
                                }
                            }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .disabled(viewModel.isLoading)
                    }
                }
            }
            .sheet(isPresented: $showIPLSchedule) {
                IPLScheduleView()
            }
        }
    }
}

// MARK: - Sport Selection Home Screen
struct SportSelectionView: View {
    @ObservedObject var viewModel: LiveScoresViewModel
    @Binding var showIPLSchedule: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                // Featured Cricket Card (NO IPL button attached)
                if let featured = Sport.all.first(where: { $0.isFeatured }) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Featured")
                            .font(.title3.weight(.bold))
                            .padding(.horizontal)

                        FeaturedSportCard(sport: featured) {
                            withAnimation(.spring()) {
                                viewModel.selectSport(featured)
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                // ✅ Standalone IPL Schedule banner card
                Button {
                    showIPLSchedule = true
                } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(Color(red: 0.1, green: 0.6, blue: 0.3).opacity(0.15))
                                .frame(width: 48, height: 48)
                            Text("🏏").font(.title2)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("IPL 2026 Schedule")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(AppColors.primaryText)
                            Text("\(IPLMatch.upcomingMatches.count) upcoming matches")
                                .font(.caption)
                                .foregroundStyle(AppColors.secondaryText)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.subheadline)
                            .foregroundStyle(AppColors.tertiaryText)
                    }
                    .padding(14)
                    .background(AppColors.secondaryBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.05), radius: 6)
                }
                .buttonStyle(.plain)
                .padding(.horizontal)

                // All Sports Grid
                VStack(alignment: .leading, spacing: 10) {
                    Text("All Sports")
                        .font(.title3.weight(.bold))
                        .padding(.horizontal)

                    LazyVGrid(
                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                        spacing: 14
                    ) {
                        ForEach(Sport.all.filter { !$0.isFeatured }) { sport in
                            SportCard(sport: sport) {
                                withAnimation(.spring()) {
                                    viewModel.selectSport(sport)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                Spacer(minLength: 20)
            }
            .padding(.vertical)
        }
    }
}

// MARK: - Featured Sport Card (NO IPL button)
struct FeaturedSportCard: View {
    let sport: Sport
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 20)
                    .fill(LinearGradient(
                        colors: sport.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(height: 190)

                Text(sport.emoji)
                    .font(.system(size: 110))
                    .opacity(0.15)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 10)
                    .padding(.bottom, 10)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("⭐ FEATURED")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white.opacity(0.9))
                            .padding(.horizontal, 10).padding(.vertical, 4)
                            .background(.white.opacity(0.2))
                            .clipShape(Capsule())
                        Spacer()
                    }
                    Text(sport.emoji + " " + sport.name)
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.white)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(sport.leagues.prefix(3), id: \.self) { league in
                                Text(league)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(.white.opacity(0.2))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    HStack {
                        Text("View Matches")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Image(systemName: "arrow.right")
                            .foregroundStyle(.white)
                            .font(.subheadline)
                    }
                }
                .padding(18)
            }
        }
        .buttonStyle(.plain)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(
            color: sport.gradientColors.first?.opacity(0.4) ?? .clear,
            radius: 12, x: 0, y: 6
        )
    }
}

// MARK: - Sport Card (grid)
struct SportCard: View {
    let sport: Sport
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(
                        colors: sport.gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(height: 140)

                Text(sport.emoji)
                    .font(.system(size: 60))
                    .opacity(0.2)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 8).padding(.bottom, 8)

                VStack(alignment: .leading, spacing: 4) {
                    Text(sport.emoji).font(.title2)
                    Text(sport.name)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                    Text("\(sport.leagues.count) leagues")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(14)
            }
        }
        .buttonStyle(.plain)
        .shadow(
            color: sport.gradientColors.first?.opacity(0.3) ?? .clear,
            radius: 8, x: 0, y: 4
        )
    }
}

// MARK: - Sport Matches Screen
struct SportMatchesView: View {
    @ObservedObject var viewModel: LiveScoresViewModel
    @Binding var showIPLSchedule: Bool

    var body: some View {
        VStack(spacing: 0) {

            // IPL Schedule banner inside Cricket only
            if viewModel.selectedSport?.id == "cricket" {
                Button {
                    showIPLSchedule = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "calendar.badge.clock")
                            .foregroundStyle(.white)
                        Text("IPL 2026 Schedule — \(IPLMatch.upcomingMatches.count) upcoming")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color(red: 0.1, green: 0.6, blue: 0.3))
                }
                .buttonStyle(.plain)
            }

            // Offline banner
            if viewModel.isOffline {
                HStack(spacing: 8) {
                    Image(systemName: "wifi.slash").font(.caption)
                    Text("Showing sample data").font(.caption.weight(.medium))
                    Spacer()
                    Text("Pull to refresh").font(.caption2).opacity(0.8)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 16).padding(.vertical, 8)
                .background(Color.orange)
            }

            if viewModel.isLoading && viewModel.matches.isEmpty {
                LoadingView(message: "Loading matches...")
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(LiveScoresViewModel.MatchFilter.allCases, id: \.rawValue) { filter in
                                    Button {
                                        viewModel.selectedFilter = filter
                                    } label: {
                                        Text(filter.rawValue)
                                            .font(.subheadline.weight(
                                                viewModel.selectedFilter == filter ? .semibold : .regular))
                                            .foregroundStyle(
                                                viewModel.selectedFilter == filter
                                                ? .white : AppColors.primaryText)
                                            .padding(.horizontal, 16).padding(.vertical, 8)
                                            .background(
                                                viewModel.selectedFilter == filter
                                                ? AppColors.accentFallback
                                                : AppColors.secondaryBackground)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal).padding(.vertical, 10)
                        }

                        if viewModel.filteredMatches.isEmpty {
                            EmptyStateView(
                                icon: "sportscourt",
                                title: viewModel.selectedFilter == .favourites
                                    ? "No Saved Matches" : "No Matches",
                                subtitle: viewModel.selectedFilter == .favourites
                                    ? "Tap ⭐ on any match to save it."
                                    : "No matches found."
                            )
                            .frame(height: 280)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.filteredMatches) { match in
                                    NavigationLink(destination: MatchDetailView(
                                        match: match, viewModel: viewModel)) {
                                        MatchRowView(match: match, viewModel: viewModel)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 20)
                        }
                    }
                }
                .refreshable {
                    if let sport = viewModel.selectedSport {
                        await viewModel.loadMatches(for: sport)
                    }
                }
                .searchable(text: $viewModel.searchText, prompt: "Search teams or leagues")
            }
        }
        .onAppear { viewModel.startAutoRefresh() }
        .onDisappear { viewModel.stopAutoRefresh() }
    }
}

// MARK: - Match Row
struct MatchRowView: View {
    let match: Match
    @ObservedObject var viewModel: LiveScoresViewModel

    var body: some View {
        CardView {
            VStack(spacing: 10) {
                HStack {
                    Label(match.league, systemImage: "trophy.fill")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppColors.secondaryText)
                        .lineLimit(1)
                    Spacer()
                    StatusBadge(status: match.status)
                    Button {
                        viewModel.toggleFavourite(match)
                    } label: {
                        Image(systemName: viewModel.isFavourited(match) ? "star.fill" : "star")
                            .foregroundStyle(viewModel.isFavourited(match) ? .yellow : AppColors.secondaryText)
                            .font(.subheadline)
                    }
                    .buttonStyle(.plain)
                }
                Divider()
                ScoreDisplay(
                    homeTeam: match.homeTeam,
                    awayTeam: match.awayTeam,
                    homeScore: match.homeScore,
                    awayScore: match.awayScore,
                    status: match.status
                )
                HStack {
                    if let venue = match.venue {
                        Label(venue, systemImage: "mappin")
                            .font(.caption)
                            .foregroundStyle(AppColors.tertiaryText)
                            .lineLimit(1)
                    }
                    Spacer()
                    Text(match.date)
                        .font(.caption)
                        .foregroundStyle(AppColors.tertiaryText)
                }
            }
            .padding(14)
        }
    }
}

#Preview {
    LiveScoresView()
}
