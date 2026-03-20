// ViewModels/PlayerStatsViewModel.swift

import SwiftUI
import Combine

class PlayerStatsViewModel: ObservableObject {
    @Published var players: [Player] = []
    @Published var favouritePlayers: [Player] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var searchText: String = ""
    @Published var hasSearched: Bool = false
    @Published var selectedTab: PlayerTab = .search

    enum PlayerTab: String, CaseIterable {
        case search = "Search"
        case favourites = "⭐ Saved"
    }

    private var searchTask: Task<Void, Never>?
    let favourites = FavouritesService.shared

    init() {}

    func search() async {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        searchTask?.cancel()
        searchTask = Task {
            await MainActor.run {
                self.isLoading = true
                self.errorMessage = nil
                self.hasSearched = true
            }
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }
            do {
                let results = try await APIService.shared.searchPlayers(query: searchText)
                await MainActor.run {
                    self.players = results
                    if results.isEmpty {
                        self.errorMessage = "No players found for \"\(self.searchText)\""
                    }
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.players = []
                    self.isLoading = false
                }
            }
        }
    }

    func loadSamples() {
        players = Player.samples
        hasSearched = false
        loadFavouritePlayers()
    }

    func loadFavouritePlayers() {
        favouritePlayers = favourites.fetchFavouritePlayers()
    }

    func toggleFavourite(_ player: Player) {
        favourites.toggleFavourite(player: player)
        loadFavouritePlayers()
        objectWillChange.send()
    }

    func isFavourited(_ player: Player) -> Bool {
        favourites.isPlayerFavourited(player)
    }

    func clearSearch() {
        searchText = ""
        players = Player.samples
        hasSearched = false
        errorMessage = nil
    }
}
