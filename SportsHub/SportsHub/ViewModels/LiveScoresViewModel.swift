// ViewModels/LiveScoresViewModel.swift

import SwiftUI
import Combine

class LiveScoresViewModel: ObservableObject {
    @Published var selectedSport: Sport? = nil
    @Published var matches: [Match] = []
    @Published var filteredMatches: [Match] = []
    @Published var favouriteMatches: [Match] = []
    @Published var isLoading: Bool = false
    @Published var isOffline: Bool = false
    @Published var selectedFilter: MatchFilter = .all {
        didSet { applyFilter() }
    }
    @Published var searchText: String = "" {
        didSet { applyFilter() }
    }

    enum MatchFilter: String, CaseIterable {
        case all        = "All"
        case live       = "Live"
        case upcoming   = "Upcoming"
        case finished   = "Finished"
        case favourites = "⭐ Saved"
    }

    private var currentSportID: String = ""
    private var refreshTask: Task<Void, Never>?
    let favourites = FavouritesService.shared

    init() {}

    // MARK: - Select Sport
    func selectSport(_ sport: Sport) {
        currentSportID = sport.id
        selectedSport = sport
        selectedFilter = .all
        searchText = ""

        // ✅ Set BOTH matches and filteredMatches immediately
        // so the list shows right away without needing a refresh
        let samples = Match.samples(for: sport.id)
        matches = samples
        filteredMatches = samples  // ← this was missing before
        loadFavouriteMatches()

        // Fetch real cricket data in background
        if sport.id == "cricket" {
            Task { await loadCricketMatches() }
        }
    }

    func goBack() {
        currentSportID = ""
        selectedSport = nil
        matches = []
        filteredMatches = []
        searchText = ""
        selectedFilter = .all
        stopAutoRefresh()
    }

    // MARK: - Load Cricket from CricAPI
    func loadCricketMatches() async {
        guard currentSportID == "cricket" else { return }
        await MainActor.run { self.isLoading = true }

        do {
            var components = URLComponents(string: "https://api.cricapi.com/v1/currentMatches")!
            components.queryItems = [
                URLQueryItem(name: "apikey", value: "18a51b22-b6ff-4dba-91aa-4fbd9ee332cf"),
                URLQueryItem(name: "offset", value: "0")
            ]
            guard let url = components.url else { return }
            let (data, _) = try await URLSession.shared.data(from: url)
            let response = try JSONDecoder().decode(
                CricAPIResponse<[CricAPIMatchModel]>.self, from: data
            )
            let converted = (response.data ?? []).map { convertCricMatch($0) }

            await MainActor.run {
                guard self.currentSportID == "cricket" else { return }
                if !converted.isEmpty {
                    self.matches = converted
                    self.filteredMatches = converted  // ✅ set directly
                    self.isOffline = false
                } else {
                    self.matches = Match.cricketSamples
                    self.filteredMatches = Match.cricketSamples
                    self.isOffline = true
                }
                self.isLoading = false
                self.loadFavouriteMatches()
                self.applyFilter()
            }
        } catch {
            await MainActor.run {
                guard self.currentSportID == "cricket" else { return }
                self.matches = Match.cricketSamples
                self.filteredMatches = Match.cricketSamples
                self.isOffline = true
                self.isLoading = false
            }
        }
    }

    // MARK: - Reload (pull to refresh)
    func loadMatches(for sport: Sport) async {
        if sport.id == "cricket" {
            await loadCricketMatches()
        } else {
            await MainActor.run {
                let samples = Match.samples(for: sport.id)
                self.matches = samples
                self.filteredMatches = samples
                self.applyFilter()
            }
        }
    }

    // MARK: - Convert CricAPI match
    private func convertCricMatch(_ m: CricAPIMatchModel) -> Match {
        let teams = m.teams ?? ["TBD", "TBD"]
        var homeScore = "-"
        var awayScore = "-"
        if let scores = m.score {
            if scores.count >= 1,
               let r = scores[0].r, let w = scores[0].w, let o = scores[0].o {
                homeScore = "\(r)/\(w) (\(String(format: "%.1f", o)) ov)"
            }
            if scores.count >= 2,
               let r = scores[1].r, let w = scores[1].w, let o = scores[1].o {
                awayScore = "\(r)/\(w) (\(String(format: "%.1f", o)) ov)"
            }
        }
        let status: Match.MatchStatus
        if m.matchStarted == true && m.matchEnded == false { status = .live }
        else if m.matchEnded == true { status = .finished }
        else { status = .upcoming }

        return Match(
            id: m.id,
            homeTeam: teams.first ?? "TBD",
            awayTeam: teams.last ?? "TBD",
            homeScore: homeScore,
            awayScore: awayScore,
            status: status,
            sport: "Cricket",
            league: m.name ?? "Cricket",
            date: String(m.dateTimeGMT?.prefix(10) ?? Substring(m.date ?? "")),
            venue: m.venue,
            homeTeamBadge: m.teamInfo?.first?.img,
            awayTeamBadge: m.teamInfo?.last?.img
        )
    }

    // MARK: - Favourites
    func loadFavouriteMatches() {
        favouriteMatches = favourites.fetchFavouriteMatches()
    }

    func toggleFavourite(_ match: Match) {
        favourites.toggleFavourite(match: match)
        loadFavouriteMatches()
        applyFilter()
    }

    func isFavourited(_ match: Match) -> Bool {
        favourites.isMatchFavourited(match)
    }

    // MARK: - Filter
    func applyFilter() {
        var result: [Match]
        switch selectedFilter {
        case .all:        result = matches
        case .live:       result = matches.filter { $0.status == .live || $0.status == .halftime }
        case .upcoming:   result = matches.filter { $0.status == .upcoming }
        case .finished:   result = matches.filter { $0.status == .finished }
        case .favourites: result = favouriteMatches
        }
        if !searchText.isEmpty {
            result = result.filter {
                $0.homeTeam.localizedCaseInsensitiveContains(searchText) ||
                $0.awayTeam.localizedCaseInsensitiveContains(searchText) ||
                $0.league.localizedCaseInsensitiveContains(searchText)
            }
        }
        // ✅ Set directly on main thread — no DispatchQueue needed
        // since applyFilter is always called from @Published didSet
        // which is already on main thread
        filteredMatches = result
    }

    // MARK: - Auto Refresh
    func startAutoRefresh() {
        guard let sport = selectedSport else { return }
        refreshTask = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 30_000_000_000)
                await loadMatches(for: sport)
            }
        }
    }

    func stopAutoRefresh() { refreshTask?.cancel() }
}
