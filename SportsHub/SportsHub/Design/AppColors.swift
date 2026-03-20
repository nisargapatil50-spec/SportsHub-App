//
//  AppColors.swift
//  SportsHub
//
//  Created by Nisarga Patil on 18/03/26.
//


// Design/AppColors.swift
// Centralized color palette for the SportsHub app
 
import SwiftUI
 
enum AppColors {
    // Brand
    static let accent = Color("AccentColor")               // set in Assets.xcassets
    static let accentFallback = Color(red: 0.0, green: 0.48, blue: 1.0)   // iOS blue
 
    // Backgrounds
    static let background = Color(.systemBackground)
    static let secondaryBackground = Color(.secondarySystemBackground)
    static let tertiaryBackground = Color(.tertiarySystemBackground)
    static let groupedBackground = Color(.systemGroupedBackground)
 
    // Text
    static let primaryText = Color(.label)
    static let secondaryText = Color(.secondaryLabel)
    static let tertiaryText = Color(.tertiaryLabel)
 
    // Status colors
    static let live = Color.red
    static let liveGlow = Color.red.opacity(0.2)
    static let finished = Color(.systemGray)
    static let upcoming = Color.blue
    static let halftime = Color.orange
 
    // Sports palette
    static let footballGreen = Color(red: 0.18, green: 0.55, blue: 0.34)
    static let cricketBlue = Color(red: 0.12, green: 0.35, blue: 0.66)
    static let fitnessOrange = Color(red: 1.0, green: 0.45, blue: 0.0)
    static let eventsViolet = Color(red: 0.45, green: 0.22, blue: 0.85)
 
    // Gradient helpers
    static func tabGradient(for tab: Int) -> LinearGradient {
        switch tab {
        case 0: return LinearGradient(colors: [footballGreen, footballGreen.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 1: return LinearGradient(colors: [cricketBlue, cricketBlue.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 2: return LinearGradient(colors: [fitnessOrange, fitnessOrange.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case 3: return LinearGradient(colors: [eventsViolet, eventsViolet.opacity(0.6)], startPoint: .topLeading, endPoint: .bottomTrailing)
        default: return LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
 
    static func statusColor(for status: Match.MatchStatus) -> Color {
        switch status {
        case .live: return live
        case .finished: return finished
        case .upcoming: return upcoming
        case .halftime: return halftime
        case .postponed: return .purple
        }
    }
}
 