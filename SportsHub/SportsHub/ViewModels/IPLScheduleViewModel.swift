// ViewModels/IPLScheduleViewModel.swift

import SwiftUI
import Combine

class IPLScheduleViewModel: ObservableObject {
    @Published var matches: [IPLMatch] = IPLMatch.sampleSchedule
    @Published var isLoading: Bool = false
    @Published var isUsingRealData: Bool = false
    @Published var lastUpdated: Date? = nil
    @Published var errorMessage: String? = nil

    // MARK: - Fetch real IPL schedule from CricAPI
    func fetchRealSchedule() async {
        await MainActor.run { self.isLoading = true }

        do {
            let apiMatches = try await CricAPIService.shared.fetchIPLSchedule()

            if !apiMatches.isEmpty {
                let converted = apiMatches.enumerated().map { i, m in
                    CricAPIService.shared.toIPLMatch(m, number: i + 1)
                }
                await MainActor.run {
                    self.matches = converted
                    self.isUsingRealData = true
                    self.lastUpdated = Date()
                    self.isLoading = false
                    self.errorMessage = nil
                }
            } else {
                // API returned empty — use sample
                await MainActor.run {
                    self.matches = IPLMatch.sampleSchedule
                    self.isUsingRealData = false
                    self.isLoading = false
                    self.errorMessage = "No IPL matches found from API — showing sample schedule"
                }
            }
        } catch {
            // Network/API error — fall back to sample
            await MainActor.run {
                self.matches = IPLMatch.sampleSchedule
                self.isUsingRealData = false
                self.isLoading = false
                self.errorMessage = "Could not fetch schedule: \(error.localizedDescription)"
            }
        }
    }

    // MARK: - Filtered matches
    func upcomingMatches(team: String = "All") -> [IPLMatch] {
        matches.filter {
            let t = team == "All" ||
                $0.homeTeam.shortName == team ||
                $0.awayTeam.shortName == team
            return ($0.isUpcoming || $0.isToday) && t
        }
    }

    func pastMatches(team: String = "All") -> [IPLMatch] {
        matches.filter {
            let t = team == "All" ||
                $0.homeTeam.shortName == team ||
                $0.awayTeam.shortName == team
            return $0.isPast && t
        }.reversed()
    }

    func allMatches(team: String = "All") -> [IPLMatch] {
        guard team != "All" else { return matches }
        return matches.filter {
            $0.homeTeam.shortName == team ||
            $0.awayTeam.shortName == team
        }
    }

    var allTeams: [String] {
        let names = matches.flatMap {
            [$0.homeTeam.shortName, $0.awayTeam.shortName]
        }
        return ["All"] + Array(Set(names)).sorted()
    }
}
