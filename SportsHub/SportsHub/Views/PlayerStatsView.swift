// Views/PlayerStatsView.swift

import SwiftUI

struct PlayerStatsView: View {
    @StateObject private var viewModel = PlayerStatsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.groupedBackground.ignoresSafeArea()
                VStack(spacing: 0) {
                    Picker("", selection: $viewModel.selectedTab) {
                        ForEach(PlayerStatsViewModel.PlayerTab.allCases, id: \.self) {
                            Text($0.rawValue).tag($0)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding()

                    if viewModel.selectedTab == .search {
                        searchTab
                    } else {
                        favouritesTab
                    }
                }
            }
            .navigationTitle("Players")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $viewModel.searchText, prompt: "Search player name")
            .onSubmit(of: .search) { Task { await viewModel.search() } }
            .toolbar {
                if viewModel.hasSearched {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear") { viewModel.clearSearch() }
                    }
                }
            }
            .task { viewModel.loadSamples() }
        }
    }

    @ViewBuilder
    private var searchTab: some View {
        if viewModel.isLoading {
            LoadingView(message: "Searching players...")
        } else if let error = viewModel.errorMessage, viewModel.players.isEmpty {
            ErrorView(message: error) { Task { await viewModel.search() } }
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !viewModel.hasSearched {
                        SectionHeader(title: "Featured Players").padding(.top, 8)
                    }
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.players) { player in
                            NavigationLink(destination: PlayerDetailView(player: player, viewModel: viewModel)) {
                                PlayerRowView(player: player, viewModel: viewModel)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 20)
            }
        }
    }

    @ViewBuilder
    private var favouritesTab: some View {
        if viewModel.favouritePlayers.isEmpty {
            EmptyStateView(
                icon: "star.slash",
                title: "No Saved Players",
                subtitle: "Tap ⭐ on any player to save them here."
            )
        } else {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.favouritePlayers) { player in
                        NavigationLink(destination: PlayerDetailView(player: player, viewModel: viewModel)) {
                            PlayerRowView(player: player, viewModel: viewModel)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
    }
}

// MARK: - PlayerRowView
struct PlayerRowView: View {
    let player: Player
    @ObservedObject var viewModel: PlayerStatsViewModel

    var body: some View {
        CardView {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(AppColors.cricketBlue.opacity(0.15))
                        .frame(width: 52, height: 52)
                    Text(player.name.prefix(2).uppercased())
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AppColors.cricketBlue)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(player.name).font(.headline).foregroundStyle(AppColors.primaryText)
                    HStack(spacing: 6) {
                        if let position = player.position {
                            Text(position)
                                .font(.caption).foregroundStyle(.white)
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(AppColors.accentFallback).clipShape(Capsule())
                        }
                        Text(player.team).font(.caption).foregroundStyle(AppColors.secondaryText)
                    }
                    if let nationality = player.nationality {
                        Text(nationality).font(.caption).foregroundStyle(AppColors.tertiaryText)
                    }
                }
                Spacer()
                Button {
                    viewModel.toggleFavourite(player)
                } label: {
                    Image(systemName: viewModel.isFavourited(player) ? "star.fill" : "star")
                        .foregroundStyle(viewModel.isFavourited(player) ? .yellow : AppColors.secondaryText)
                }
                .buttonStyle(.plain)
                Image(systemName: "chevron.right")
                    .font(.caption).foregroundStyle(AppColors.tertiaryText)
            }
            .padding(14)
        }
    }
}

#Preview {
    PlayerStatsView()
}
