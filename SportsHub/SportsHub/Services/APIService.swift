// Services/APIService.swift

import Foundation

// MARK: - API Errors
enum APIError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case serverError(Int)
    case noData

    var errorDescription: String? {
        switch self {
        case .invalidURL:           return "Invalid URL."
        case .networkError(let e):  return "Network error: \(e.localizedDescription)"
        case .decodingError(let e): return "Failed to parse: \(e.localizedDescription)"
        case .serverError(let c):   return "Server error \(c)."
        case .noData:               return "No data."
        }
    }
}

// MARK: - TheSportsDB Service
final class APIService {
    static let shared = APIService()
    private init() {}
    private let baseURL = "https://www.thesportsdb.com/api/v1/json/3"

    private func fetch<T: Decodable>(_ urlString: String, as type: T.Type) async throws -> T {
        guard let url = URL(string: urlString) else { throw APIError.invalidURL }
        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse,
           !(200...299).contains(http.statusCode) {
            throw APIError.serverError(http.statusCode)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    func fetchLiveMatches() async throws -> [Match] {
        let r = try await fetch("\(baseURL)/livescore.php", as: SportsDBEventsResponse.self)
        return (r.events ?? []).map { $0.toMatch() }
    }

    func fetchLeagueEvents(leagueID: String) async throws -> [Match] {
        let r = try await fetch("\(baseURL)/eventsnextleague.php?id=\(leagueID)", as: SportsDBEventsResponse.self)
        return (r.events ?? []).map { $0.toMatch() }
    }

    func fetchLastLeagueEvents(leagueID: String) async throws -> [Match] {
        let r = try await fetch("\(baseURL)/eventspastleague.php?id=\(leagueID)", as: SportsDBEventsResponse.self)
        return (r.events ?? []).map { $0.toMatch() }
    }

    func searchPlayers(query: String) async throws -> [Player] {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let r = try await fetch("\(baseURL)/searchplayers.php?p=\(encoded)", as: SportsDBPlayerResponse.self)
        return (r.player ?? []).map { $0.toPlayer() }
    }

    func fetchPlayerDetails(playerID: String) async throws -> Player? {
        let r = try await fetch("\(baseURL)/lookupplayer.php?id=\(playerID)", as: SportsDBPlayerResponse.self)
        return r.player?.first?.toPlayer()
    }
}

// MARK: - CricAPI Models
struct CricAPIResponse<T: Codable>: Codable {
    let data: T?
    let status: String?
}

struct CricAPIMatchModel: Codable {
    let id: String
    let name: String?
    let status: String?
    let venue: String?
    let date: String?
    let dateTimeGMT: String?
    let teams: [String]?
    let teamInfo: [CricAPITeamInfo]?
    let score: [CricAPIScore]?
    let matchStarted: Bool?
    let matchEnded: Bool?
}

struct CricAPITeamInfo: Codable {
    let name: String?
    let shortname: String?
    let img: String?
}

struct CricAPIScore: Codable {
    let r: Int?
    let w: Int?
    let o: Double?
    let inning: String?
}

// MARK: - CricAPI Service
final class CricAPIService {
    static let shared = CricAPIService()
    private init() {}

    // ✅ Your CricAPI key
    let apiKey = "18a51b22-b6ff-4dba-91aa-4fbd9ee332cf"
    private let baseURL = "https://api.cricapi.com/v1"

    private func fetch<T: Codable>(_ endpoint: String,
                                    params: [String: String] = [:]) async throws -> T {
        var components = URLComponents(string: "\(baseURL)/\(endpoint)")!
        var items = [URLQueryItem(name: "apikey", value: apiKey)]
        params.forEach { items.append(URLQueryItem(name: $0.key, value: $0.value)) }
        components.queryItems = items
        guard let url = components.url else { throw APIError.invalidURL }
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(T.self, from: data)
    }

    // ✅ Fetch ALL cricket matches (current + upcoming)
    func fetchAllCricketMatches() async throws -> [CricAPIMatchModel] {
        let response: CricAPIResponse<[CricAPIMatchModel]> = try await fetch(
            "currentMatches", params: ["offset": "0"]
        )
        return response.data ?? []
    }

    // Fetch only live cricket matches
    func fetchLiveCricketMatches() async throws -> [CricAPIMatchModel] {
        let all = try await fetchAllCricketMatches()
        return all.filter { $0.matchStarted == true && $0.matchEnded == false }
    }

    // Fetch IPL schedule
    func fetchIPLSchedule() async throws -> [CricAPIMatchModel] {
        let response: CricAPIResponse<[CricAPIMatchModel]> = try await fetch(
            "matches", params: ["offset": "0"]
        )
        return (response.data ?? []).filter {
            ($0.name?.lowercased().contains("ipl") ?? false) ||
            ($0.name?.lowercased().contains("indian premier") ?? false)
        }
    }

    // Convert to app Match model
    func toMatch(_ m: CricAPIMatchModel) -> Match {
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

        // Status
        let matchStatus: Match.MatchStatus
        if m.matchStarted == true && m.matchEnded == false {
            matchStatus = .live
        } else if m.matchEnded == true {
            matchStatus = .finished
        } else {
            matchStatus = .upcoming
        }

        let date = String(m.dateTimeGMT?.prefix(10) ?? Substring(m.date ?? ""))

        return Match(
            id: m.id,
            homeTeam: teams.first ?? "TBD",
            awayTeam: teams.last ?? "TBD",
            homeScore: homeScore,
            awayScore: awayScore,
            status: matchStatus,
            sport: "Cricket",
            league: m.name ?? "Cricket",
            date: date,
            venue: m.venue,
            homeTeamBadge: m.teamInfo?.first?.img,
            awayTeamBadge: m.teamInfo?.last?.img
        )
    }

    // Convert to IPLMatch
    func toIPLMatch(_ m: CricAPIMatchModel, number: Int) -> IPLMatch {
        let teams = m.teams ?? ["TBD", "TBD"]
        let homeShort = m.teamInfo?.first?.shortname ?? String(teams.first?.prefix(4) ?? "TBD")
        let awayShort = m.teamInfo?.last?.shortname  ?? String(teams.last?.prefix(4)  ?? "TBD")
        let date = String(m.dateTimeGMT?.prefix(10) ?? Substring(m.date ?? "2026-01-01"))

        var time = "19:30"
        if let dt = m.dateTimeGMT, dt.count >= 16 {
            time = gmtToIST(String(dt.dropFirst(11).prefix(5)))
        }

        let name = m.name?.lowercased() ?? ""
        let matchType: IPLMatch.MatchType
        if      name.contains("final") && !name.contains("qualifier") { matchType = .final_ }
        else if name.contains("qualifier 1") { matchType = .qualifier1 }
        else if name.contains("qualifier 2") { matchType = .qualifier2 }
        else if name.contains("eliminator")  { matchType = .eliminator }
        else                                  { matchType = .league }

        return IPLMatch(
            id: m.id,
            matchNumber: number,
            homeTeam: IPLTeam.team(for: homeShort),
            awayTeam: IPLTeam.team(for: awayShort),
            date: date,
            time: time,
            venue: m.venue ?? "TBD",
            city: "",
            matchType: matchType,
            result: m.status
        )
    }

    private func gmtToIST(_ gmt: String) -> String {
        let parts = gmt.split(separator: ":").compactMap { Int($0) }
        guard parts.count >= 2 else { return gmt }
        var h = parts[0] + 5
        var m = parts[1] + 30
        if m >= 60 { h += 1; m -= 60 }
        if h >= 24 { h -= 24 }
        return String(format: "%02d:%02d", h, m)
    }
}
