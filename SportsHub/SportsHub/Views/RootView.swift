// Views/RootView.swift

import SwiftUI

struct RootView: View {
    // ✅ Use @ObservedObject with shared singleton instead of @EnvironmentObject
    // This avoids the ObservableObject conformance issue during indexing
    @ObservedObject private var auth = AuthService.shared

    var body: some View {
        Group {
            if auth.isLoggedIn {
                ContentView()
                    .environmentObject(auth)
            } else {
                LoginView()
                    .environmentObject(auth)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: auth.isLoggedIn)
    }
}

#Preview {
    RootView()
}
