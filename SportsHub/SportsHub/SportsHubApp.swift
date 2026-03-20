// SportsHubApp.swift

import SwiftUI
import FirebaseCore
internal import CoreData

@main
struct SportsHubApp: App {
    @StateObject private var appState = AppState()
    let persistence = PersistenceController.shared

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environment(\.managedObjectContext, persistence.container.viewContext)
        }
    }
}
