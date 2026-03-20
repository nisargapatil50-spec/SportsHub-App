// ContentView.swift
// Main TabView — now includes Profile tab (5 tabs total)

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var auth: AuthService

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            LiveScoresView()
                .tabItem { Label("Live Scores", systemImage: "sportscourt.fill") }
                .tag(0)

            PlayerStatsView()
                .tabItem { Label("Players", systemImage: "person.fill") }
                .tag(1)

            FitnessView()
                .tabItem { Label("Fitness", systemImage: "figure.run") }
                .tag(2)

            EventsView()
                .tabItem { Label("Events", systemImage: "mappin.and.ellipse") }
                .tag(3)

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
                .tag(4)
        }
        .tint(AppColors.accentFallback)
        .overlay(alignment: .top) {
            if let error = appState.errorMessage {
                ErrorBannerView(message: error) {
                    appState.clearError()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .animation(.spring(), value: appState.errorMessage)
                .zIndex(999)
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .environmentObject(AuthService.shared)
}
