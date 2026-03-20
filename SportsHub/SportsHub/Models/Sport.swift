// Models/Sport.swift

import SwiftUI

struct Sport: Identifiable {
    let id: String
    let name: String
    let icon: String
    let emoji: String
    let gradientColors: [Color]
    let leagues: [String]
    let isFeatured: Bool

    static let all: [Sport] = [
        Sport(
            id: "cricket",
            name: "Cricket",
            icon: "cricket.ball.fill",
            emoji: "🏏",
            gradientColors: [
                Color(red: 0.1, green: 0.6, blue: 0.3),
                Color(red: 0.05, green: 0.35, blue: 0.15)
            ],
            leagues: ["IPL", "ICC World Cup", "Test Series", "ODI", "T20"],
            isFeatured: true
        ),
        Sport(
            id: "football",
            name: "Football",
            icon: "soccerball",
            emoji: "⚽",
            gradientColors: [
                Color(red: 0.1, green: 0.3, blue: 0.85),
                Color(red: 0.05, green: 0.15, blue: 0.5)
            ],
            leagues: ["Premier League", "La Liga", "Champions League", "Bundesliga"],
            isFeatured: false
        ),
        Sport(
            id: "basketball",
            name: "Basketball",
            icon: "basketball.fill",
            emoji: "🏀",
            gradientColors: [
                Color(red: 0.9, green: 0.4, blue: 0.05),
                Color(red: 0.65, green: 0.2, blue: 0.02)
            ],
            leagues: ["NBA", "EuroLeague", "NBL", "FIBA"],
            isFeatured: false
        ),
        Sport(
            id: "tennis",
            name: "Tennis",
            icon: "tennisball.fill",
            emoji: "🎾",
            gradientColors: [
                Color(red: 0.5, green: 0.75, blue: 0.1),
                Color(red: 0.3, green: 0.55, blue: 0.05)
            ],
            leagues: ["Wimbledon", "US Open", "French Open", "Australian Open"],
            isFeatured: false
        ),
        Sport(
            id: "hockey",
            name: "Hockey",
            icon: "figure.hockey",
            emoji: "🏑",
            gradientColors: [
                Color(red: 0.45, green: 0.1, blue: 0.8),
                Color(red: 0.25, green: 0.05, blue: 0.55)
            ],
            leagues: ["NHL", "FIH Pro League", "Champions Trophy", "Euro Hockey League"],
            isFeatured: false
        ),
    ]
}
