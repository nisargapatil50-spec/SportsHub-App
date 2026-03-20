//
//  Player.swift
//  SportsHub
//
//  Created by Nisarga Patil on 18/03/26.
//


// Models/Player.swift
// Model representing an athlete/player with stats
 
import Foundation
 
struct Player: Identifiable, Codable {
    let id: String
    let name: String
    let team: String
    let sport: String
    let nationality: String?
    let position: String?
    let dateOfBirth: String?
    let height: String?
    let weight: String?
    let thumbURL: String?
    let description: String?
    let stats: PlayerStats?
}
 
struct PlayerStats: Codable {
    let appearances: Int?
    let goals: Int?
    let assists: Int?
    let yellowCards: Int?
    let redCards: Int?
    let rating: Double?
}
 
// MARK: - TheSportsDB API Response
struct SportsDBPlayerResponse: Codable {
    let player: [SportsDBPlayer]?
}
 
struct SportsDBPlayer: Codable {
    let idPlayer: String?
    let strPlayer: String?
    let strTeam: String?
    let strSport: String?
    let strNationality: String?
    let strPosition: String?
    let dateBorn: String?
    let strHeight: String?
    let strWeight: String?
    let strThumb: String?
    let strDescriptionEN: String?
 
    func toPlayer() -> Player {
        Player(
            id: idPlayer ?? UUID().uuidString,
            name: strPlayer ?? "Unknown",
            team: strTeam ?? "Unknown",
            sport: strSport ?? "Football",
            nationality: strNationality,
            position: strPosition,
            dateOfBirth: dateBorn,
            height: strHeight,
            weight: strWeight,
            thumbURL: strThumb,
            description: strDescriptionEN,
            stats: nil
        )
    }
}
 
// MARK: - Sample Data
extension Player {
    static let samples: [Player] = [
        Player(id: "1", name: "Erling Haaland", team: "Manchester City",
               sport: "Football", nationality: "Norwegian",
               position: "Forward", dateOfBirth: "2000-07-21",
               height: "194 cm", weight: "88 kg",
               thumbURL: nil, description: "One of the most prolific strikers of his generation.",
               stats: PlayerStats(appearances: 32, goals: 28, assists: 5, yellowCards: 2, redCards: 0, rating: 8.9)),
        Player(id: "2", name: "Jude Bellingham", team: "Real Madrid",
               sport: "Football", nationality: "English",
               position: "Midfielder", dateOfBirth: "2003-06-29",
               height: "186 cm", weight: "75 kg",
               thumbURL: nil, description: "Dynamic midfielder known for his box-to-box play.",
               stats: PlayerStats(appearances: 30, goals: 12, assists: 10, yellowCards: 4, redCards: 0, rating: 8.6)),
        Player(id: "3", name: "Virat Kohli", team: "India",
               sport: "Cricket", nationality: "Indian",
               position: "Batsman", dateOfBirth: "1988-11-05",
               height: "175 cm", weight: "69 kg",
               thumbURL: nil, description: "Former India captain and one of cricket's greatest batsmen.",
               stats: PlayerStats(appearances: 274, goals: nil, assists: nil, yellowCards: nil, redCards: nil, rating: nil)),
    ]
}