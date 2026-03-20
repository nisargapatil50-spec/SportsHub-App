// Models/Match.swift
// Contains: Match, SportsDB API models, IPLTeam, IPLMatch — all in one file

import SwiftUI
import Foundation

// MARK: - Match
struct Match: Identifiable, Codable {
    let id: String
    let homeTeam: String
    let awayTeam: String
    let homeScore: String
    let awayScore: String
    let status: MatchStatus
    let sport: String
    let league: String
    let date: String
    let venue: String?
    let homeTeamBadge: String?
    let awayTeamBadge: String?

    enum MatchStatus: String, Codable {
        case live = "LIVE"
        case finished = "FT"
        case upcoming = "NS"
        case halftime = "HT"
        case postponed = "PST"

        var displayText: String {
            switch self {
            case .live:      return "LIVE"
            case .finished:  return "Full Time"
            case .upcoming:  return "Upcoming"
            case .halftime:  return "Half Time"
            case .postponed: return "Postponed"
            }
        }

        var color: String {
            switch self {
            case .live:      return "red"
            case .finished:  return "gray"
            case .upcoming:  return "blue"
            case .halftime:  return "orange"
            case .postponed: return "purple"
            }
        }
    }
}

// MARK: - TheSportsDB API Response
struct SportsDBEventsResponse: Codable {
    let events: [SportsDBEvent]?
}

struct SportsDBEvent: Codable {
    let idEvent: String?
    let strHomeTeam: String?
    let strAwayTeam: String?
    let intHomeScore: String?
    let intAwayScore: String?
    let strStatus: String?
    let strSport: String?
    let strLeague: String?
    let dateEvent: String?
    let strVenue: String?
    let strHomeTeamBadge: String?
    let strAwayTeamBadge: String?

    func toMatch() -> Match {
        let status: Match.MatchStatus
        switch strStatus?.uppercased() {
        case "LIVE", "1H", "2H", "IN PROGRESS": status = .live
        case "FT", "AET", "FINISHED":           status = .finished
        case "HT":                               status = .halftime
        case "PST", "CANC", "POSTPONED":        status = .postponed
        default:                                 status = .upcoming
        }
        return Match(
            id: idEvent ?? UUID().uuidString,
            homeTeam: strHomeTeam ?? "TBD",
            awayTeam: strAwayTeam ?? "TBD",
            homeScore: intHomeScore ?? "-",
            awayScore: intAwayScore ?? "-",
            status: status,
            sport: strSport ?? "Cricket",
            league: strLeague ?? "Unknown",
            date: dateEvent ?? "",
            venue: strVenue,
            homeTeamBadge: strHomeTeamBadge,
            awayTeamBadge: strAwayTeamBadge
        )
    }
}

// MARK: - Match Sample Data
extension Match {
    static let cricketSamples: [Match] = [
        Match(id: "c1", homeTeam: "India", awayTeam: "Australia",
              homeScore: "287/6", awayScore: "240/10", status: .finished,
              sport: "Cricket", league: "ODI Series",
              date: "2026-03-19", venue: "MCG, Melbourne",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "c2", homeTeam: "Mumbai Indians", awayTeam: "Chennai Super Kings",
              homeScore: "186/4", awayScore: "142/8", status: .live,
              sport: "Cricket", league: "IPL 2026",
              date: "2026-03-19", venue: "Wankhede Stadium",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "c3", homeTeam: "England", awayTeam: "Pakistan",
              homeScore: "-", awayScore: "-", status: .upcoming,
              sport: "Cricket", league: "T20 Series",
              date: "2026-03-21", venue: "Lords, London",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "c4", homeTeam: "Royal Challengers", awayTeam: "Delhi Capitals",
              homeScore: "201/5", awayScore: "198/7", status: .finished,
              sport: "Cricket", league: "IPL 2026",
              date: "2026-03-18", venue: "Chinnaswamy Stadium",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "c5", homeTeam: "South Africa", awayTeam: "New Zealand",
              homeScore: "45/2", awayScore: "-", status: .live,
              sport: "Cricket", league: "Test Series",
              date: "2026-03-19", venue: "Newlands, Cape Town",
              homeTeamBadge: nil, awayTeamBadge: nil),
    ]

    static let footballSamples: [Match] = [
        Match(id: "f1", homeTeam: "Arsenal", awayTeam: "Chelsea",
              homeScore: "2", awayScore: "1", status: .live,
              sport: "Football", league: "Premier League",
              date: "2026-03-19", venue: "Emirates Stadium",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "f2", homeTeam: "Barcelona", awayTeam: "Real Madrid",
              homeScore: "1", awayScore: "1", status: .halftime,
              sport: "Football", league: "La Liga",
              date: "2026-03-19", venue: "Camp Nou",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "f3", homeTeam: "Bayern Munich", awayTeam: "Dortmund",
              homeScore: "3", awayScore: "0", status: .finished,
              sport: "Football", league: "Bundesliga",
              date: "2026-03-18", venue: "Allianz Arena",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "f4", homeTeam: "PSG", awayTeam: "Lyon",
              homeScore: "-", awayScore: "-", status: .upcoming,
              sport: "Football", league: "Ligue 1",
              date: "2026-03-20", venue: "Parc des Princes",
              homeTeamBadge: nil, awayTeamBadge: nil),
    ]

    static let basketballSamples: [Match] = [
        Match(id: "b1", homeTeam: "Lakers", awayTeam: "Warriors",
              homeScore: "98", awayScore: "102", status: .live,
              sport: "Basketball", league: "NBA",
              date: "2026-03-19", venue: "Crypto.com Arena",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "b2", homeTeam: "Bulls", awayTeam: "Celtics",
              homeScore: "110", awayScore: "108", status: .finished,
              sport: "Basketball", league: "NBA",
              date: "2026-03-18", venue: "United Center",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "b3", homeTeam: "Nets", awayTeam: "Heat",
              homeScore: "-", awayScore: "-", status: .upcoming,
              sport: "Basketball", league: "NBA",
              date: "2026-03-20", venue: "Barclays Center",
              homeTeamBadge: nil, awayTeamBadge: nil),
    ]

    static let tennisSamples: [Match] = [
        Match(id: "t1", homeTeam: "Djokovic", awayTeam: "Alcaraz",
              homeScore: "6-4", awayScore: "3-6", status: .live,
              sport: "Tennis", league: "Wimbledon 2026",
              date: "2026-03-19", venue: "Centre Court",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "t2", homeTeam: "Swiatek", awayTeam: "Sabalenka",
              homeScore: "7-5", awayScore: "6-3", status: .finished,
              sport: "Tennis", league: "French Open",
              date: "2026-03-18", venue: "Roland Garros",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "t3", homeTeam: "Sinner", awayTeam: "Medvedev",
              homeScore: "-", awayScore: "-", status: .upcoming,
              sport: "Tennis", league: "Australian Open",
              date: "2026-03-22", venue: "Rod Laver Arena",
              homeTeamBadge: nil, awayTeamBadge: nil),
    ]

    static let hockeySamples: [Match] = [
        Match(id: "h1", homeTeam: "India", awayTeam: "Belgium",
              homeScore: "3", awayScore: "2", status: .live,
              sport: "Hockey", league: "FIH Pro League",
              date: "2026-03-19", venue: "Major Dhyan Chand Stadium",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "h2", homeTeam: "Toronto Maple Leafs", awayTeam: "Boston Bruins",
              homeScore: "4", awayScore: "1", status: .finished,
              sport: "Hockey", league: "NHL",
              date: "2026-03-18", venue: "Scotiabank Arena",
              homeTeamBadge: nil, awayTeamBadge: nil),
        Match(id: "h3", homeTeam: "Netherlands", awayTeam: "Germany",
              homeScore: "-", awayScore: "-", status: .upcoming,
              sport: "Hockey", league: "Champions Trophy",
              date: "2026-03-21", venue: "Amsterdam",
              homeTeamBadge: nil, awayTeamBadge: nil),
    ]

    static func samples(for sport: String) -> [Match] {
        switch sport.lowercased() {
        case "cricket":    return cricketSamples
        case "football":   return footballSamples
        case "basketball": return basketballSamples
        case "tennis":     return tennisSamples
        case "hockey":     return hockeySamples
        default:           return cricketSamples
        }
    }
}

// MARK: - ✅ IPL Team (moved here so it's always compiled)
struct IPLTeam {
    let name: String
    let shortName: String
    let primaryColor: Color
    let secondaryColor: Color
    let emoji: String
    let homeGround: String

    static let mi   = IPLTeam(name: "Mumbai Indians",        shortName: "MI",   primaryColor: Color(red: 0.0, green: 0.27, blue: 0.67), secondaryColor: .yellow,                                  emoji: "🔵", homeGround: "Wankhede Stadium")
    static let csk  = IPLTeam(name: "Chennai Super Kings",   shortName: "CSK",  primaryColor: Color(red: 1.0, green: 0.75, blue: 0.0),  secondaryColor: Color(red: 0.0, green: 0.27, blue: 0.67), emoji: "🟡", homeGround: "MA Chidambaram Stadium")
    static let rcb  = IPLTeam(name: "Royal Challengers",     shortName: "RCB",  primaryColor: Color(red: 0.8, green: 0.0,  blue: 0.0),  secondaryColor: .black,                                   emoji: "🔴", homeGround: "M. Chinnaswamy Stadium")
    static let kkr  = IPLTeam(name: "Kolkata Knight Riders", shortName: "KKR",  primaryColor: Color(red: 0.3, green: 0.0,  blue: 0.5),  secondaryColor: Color(red: 0.8, green: 0.6, blue: 0.0),  emoji: "🟣", homeGround: "Eden Gardens")
    static let dc   = IPLTeam(name: "Delhi Capitals",        shortName: "DC",   primaryColor: Color(red: 0.0, green: 0.2,  blue: 0.6),  secondaryColor: Color(red: 0.8, green: 0.0, blue: 0.0),  emoji: "🔵", homeGround: "Arun Jaitley Stadium")
    static let srh  = IPLTeam(name: "Sunrisers Hyderabad",   shortName: "SRH",  primaryColor: Color(red: 1.0, green: 0.35, blue: 0.0),  secondaryColor: .black,                                   emoji: "🟠", homeGround: "Rajiv Gandhi Stadium")
    static let rr   = IPLTeam(name: "Rajasthan Royals",      shortName: "RR",   primaryColor: Color(red: 0.8, green: 0.2,  blue: 0.5),  secondaryColor: .blue,                                    emoji: "🩷", homeGround: "Sawai Mansingh Stadium")
    static let pbks = IPLTeam(name: "Punjab Kings",          shortName: "PBKS", primaryColor: Color(red: 0.8, green: 0.0,  blue: 0.1),  secondaryColor: Color(red: 0.8, green: 0.7, blue: 0.5),  emoji: "🔴", homeGround: "HPCA Stadium")
    static let lsg  = IPLTeam(name: "Lucknow Super Giants",  shortName: "LSG",  primaryColor: Color(red: 0.0, green: 0.6,  blue: 0.5),  secondaryColor: Color(red: 0.8, green: 0.6, blue: 0.0),  emoji: "🩵", homeGround: "BRSABV Ekana Stadium")
    static let gt   = IPLTeam(name: "Gujarat Titans",        shortName: "GT",   primaryColor: Color(red: 0.0, green: 0.25, blue: 0.45), secondaryColor: Color(red: 0.7, green: 0.6, blue: 0.3),  emoji: "🔵", homeGround: "Narendra Modi Stadium")

    static func team(for shortName: String) -> IPLTeam {
        switch shortName.uppercased() {
        case "MI":   return .mi
        case "CSK":  return .csk
        case "RCB":  return .rcb
        case "KKR":  return .kkr
        case "DC":   return .dc
        case "SRH":  return .srh
        case "RR":   return .rr
        case "PBKS": return .pbks
        case "LSG":  return .lsg
        case "GT":   return .gt
        default:
            return IPLTeam(
                name: shortName, shortName: shortName,
                primaryColor: .gray, secondaryColor: .gray,
                emoji: "🏏", homeGround: "TBD"
            )
        }
    }
}

// MARK: - ✅ IPL Match (moved here so it's always compiled)
struct IPLMatch: Identifiable {
    let id: String
    let matchNumber: Int
    let homeTeam: IPLTeam
    let awayTeam: IPLTeam
    let date: String
    let time: String
    let venue: String
    let city: String
    let matchType: MatchType
    var result: String?
    var homeScore: String?
    var awayScore: String?

    enum MatchType: String {
        case league     = "League"
        case qualifier1 = "Qualifier 1"
        case qualifier2 = "Qualifier 2"
        case eliminator = "Eliminator"
        case final_     = "Final"

        var color: Color {
            switch self {
            case .league:              return .blue
            case .qualifier1,
                 .qualifier2:          return .orange
            case .eliminator:          return .red
            case .final_:              return Color(red: 0.8, green: 0.6, blue: 0.0)
            }
        }
    }

    var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        guard let d = f.date(from: date) else { return date }
        f.dateFormat = "EEE, MMM d"
        return f.string(from: d)
    }

    var isToday: Bool {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        guard let d = f.date(from: date) else { return false }
        return Calendar.current.isDateInToday(d)
    }

    var isPast: Bool {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        guard let d = f.date(from: date) else { return false }
        return d < Calendar.current.startOfDay(for: Date())
    }

    var isUpcoming: Bool { !isPast && !isToday }

    // MARK: - Sample Schedule
    static let sampleSchedule: [IPLMatch] = [
        IPLMatch(id: "ipl1",  matchNumber: 1,  homeTeam: .mi,   awayTeam: .csk,  date: "2026-03-22", time: "19:30", venue: "Wankhede Stadium",       city: "Mumbai",     matchType: .league),
        IPLMatch(id: "ipl2",  matchNumber: 2,  homeTeam: .rcb,  awayTeam: .kkr,  date: "2026-03-23", time: "19:30", venue: "M. Chinnaswamy Stadium", city: "Bangalore",  matchType: .league),
        IPLMatch(id: "ipl3",  matchNumber: 3,  homeTeam: .srh,  awayTeam: .rr,   date: "2026-03-24", time: "19:30", venue: "Rajiv Gandhi Stadium",   city: "Hyderabad",  matchType: .league),
        IPLMatch(id: "ipl4",  matchNumber: 4,  homeTeam: .dc,   awayTeam: .pbks, date: "2026-03-25", time: "19:30", venue: "Arun Jaitley Stadium",   city: "Delhi",      matchType: .league),
        IPLMatch(id: "ipl5",  matchNumber: 5,  homeTeam: .gt,   awayTeam: .lsg,  date: "2026-03-26", time: "19:30", venue: "Narendra Modi Stadium",  city: "Ahmedabad",  matchType: .league),
        IPLMatch(id: "ipl6",  matchNumber: 6,  homeTeam: .csk,  awayTeam: .rcb,  date: "2026-03-27", time: "19:30", venue: "MA Chidambaram Stadium", city: "Chennai",    matchType: .league),
        IPLMatch(id: "ipl7",  matchNumber: 7,  homeTeam: .kkr,  awayTeam: .mi,   date: "2026-03-28", time: "15:30", venue: "Eden Gardens",           city: "Kolkata",    matchType: .league),
        IPLMatch(id: "ipl8",  matchNumber: 8,  homeTeam: .rr,   awayTeam: .dc,   date: "2026-03-28", time: "19:30", venue: "Sawai Mansingh Stadium", city: "Jaipur",     matchType: .league),
        IPLMatch(id: "ipl9",  matchNumber: 9,  homeTeam: .pbks, awayTeam: .srh,  date: "2026-03-29", time: "15:30", venue: "HPCA Stadium",           city: "Dharamsala", matchType: .league),
        IPLMatch(id: "ipl10", matchNumber: 10, homeTeam: .lsg,  awayTeam: .gt,   date: "2026-03-29", time: "19:30", venue: "BRSABV Ekana Stadium",   city: "Lucknow",    matchType: .league),
        IPLMatch(id: "ipl11", matchNumber: 11, homeTeam: .mi,   awayTeam: .rcb,  date: "2026-03-30", time: "19:30", venue: "Wankhede Stadium",       city: "Mumbai",     matchType: .league),
        IPLMatch(id: "ipl12", matchNumber: 12, homeTeam: .csk,  awayTeam: .kkr,  date: "2026-03-31", time: "19:30", venue: "MA Chidambaram Stadium", city: "Chennai",    matchType: .league),
        IPLMatch(id: "ipl13", matchNumber: 13, homeTeam: .srh,  awayTeam: .gt,   date: "2026-04-01", time: "19:30", venue: "Rajiv Gandhi Stadium",   city: "Hyderabad",  matchType: .league),
        IPLMatch(id: "ipl14", matchNumber: 14, homeTeam: .rr,   awayTeam: .lsg,  date: "2026-04-02", time: "19:30", venue: "Sawai Mansingh Stadium", city: "Jaipur",     matchType: .league),
        IPLMatch(id: "ipl15", matchNumber: 15, homeTeam: .dc,   awayTeam: .mi,   date: "2026-04-03", time: "19:30", venue: "Arun Jaitley Stadium",   city: "Delhi",      matchType: .league),
        IPLMatch(id: "ipl16", matchNumber: 16, homeTeam: .rcb,  awayTeam: .pbks, date: "2026-04-04", time: "15:30", venue: "M. Chinnaswamy Stadium", city: "Bangalore",  matchType: .league),
        IPLMatch(id: "ipl17", matchNumber: 17, homeTeam: .kkr,  awayTeam: .srh,  date: "2026-04-04", time: "19:30", venue: "Eden Gardens",           city: "Kolkata",    matchType: .league),
        IPLMatch(id: "ipl18", matchNumber: 18, homeTeam: .gt,   awayTeam: .csk,  date: "2026-04-05", time: "15:30", venue: "Narendra Modi Stadium",  city: "Ahmedabad",  matchType: .league),
        IPLMatch(id: "ipl19", matchNumber: 19, homeTeam: .lsg,  awayTeam: .mi,   date: "2026-04-05", time: "19:30", venue: "BRSABV Ekana Stadium",   city: "Lucknow",    matchType: .league),
        IPLMatch(id: "ipl20", matchNumber: 20, homeTeam: .pbks, awayTeam: .rr,   date: "2026-04-06", time: "19:30", venue: "HPCA Stadium",           city: "Dharamsala", matchType: .league),
        IPLMatch(id: "ipl21", matchNumber: 21, homeTeam: .mi,   awayTeam: .dc,   date: "2026-04-07", time: "19:30", venue: "Wankhede Stadium",       city: "Mumbai",     matchType: .league),
        IPLMatch(id: "ipl22", matchNumber: 22, homeTeam: .csk,  awayTeam: .srh,  date: "2026-04-08", time: "19:30", venue: "MA Chidambaram Stadium", city: "Chennai",    matchType: .league),
        IPLMatch(id: "ipl23", matchNumber: 23, homeTeam: .kkr,  awayTeam: .rr,   date: "2026-04-09", time: "19:30", venue: "Eden Gardens",           city: "Kolkata",    matchType: .league),
        IPLMatch(id: "ipl24", matchNumber: 24, homeTeam: .rcb,  awayTeam: .lsg,  date: "2026-04-10", time: "19:30", venue: "M. Chinnaswamy Stadium", city: "Bangalore",  matchType: .league),
        // Playoffs
        IPLMatch(id: "ipl69", matchNumber: 69, homeTeam: .mi,  awayTeam: .csk,   date: "2026-05-19", time: "19:30", venue: "Narendra Modi Stadium",  city: "Ahmedabad",  matchType: .qualifier1),
        IPLMatch(id: "ipl70", matchNumber: 70, homeTeam: .rcb, awayTeam: .kkr,   date: "2026-05-20", time: "19:30", venue: "Narendra Modi Stadium",  city: "Ahmedabad",  matchType: .eliminator),
        IPLMatch(id: "ipl71", matchNumber: 71, homeTeam: .mi,  awayTeam: .rcb,   date: "2026-05-22", time: "19:30", venue: "Narendra Modi Stadium",  city: "Ahmedabad",  matchType: .qualifier2),
        IPLMatch(id: "ipl72", matchNumber: 72, homeTeam: .mi,  awayTeam: .csk,   date: "2026-05-24", time: "19:30", venue: "Narendra Modi Stadium",  city: "Ahmedabad",  matchType: .final_),
    ]

    static var upcomingMatches: [IPLMatch] {
        sampleSchedule.filter { $0.isUpcoming || $0.isToday }
    }

    static var pastMatches: [IPLMatch] {
        sampleSchedule.filter { $0.isPast }
    }
}
