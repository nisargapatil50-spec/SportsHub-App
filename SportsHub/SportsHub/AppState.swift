

// Core/AppState.swift
// Global application state shared across the app
 
import SwiftUI
import Combine
 
class AppState: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var isOnline: Bool = true
    @Published var errorMessage: String? = nil
 
    func showError(_ message: String) {
        DispatchQueue.main.async {
            self.errorMessage = message
        }
    }
 
    func clearError() {
        errorMessage = nil
    }
}
