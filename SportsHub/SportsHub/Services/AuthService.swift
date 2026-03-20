// Services/AuthService.swift
// Firebase Auth — Email, Google, Guest

import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import GoogleSignIn
import FirebaseCore
import Combine

@MainActor
final class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var currentUser: UserProfile? = nil
    @Published var isLoggedIn: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private let db = Firestore.firestore()
    private var stateListener: AuthStateDidChangeListenerHandle?

    private init() {
        listenToAuthState()
    }

    // MARK: - Auth State Listener
    private func listenToAuthState() {
        stateListener = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self else { return }
            Task { @MainActor in
                if let user {
                    await self.fetchOrCreateProfile(for: user)
                    self.isLoggedIn = true
                } else {
                    self.currentUser = nil
                    self.isLoggedIn = false
                }
            }
        }
    }

    // MARK: - Email Sign Up
    func signUp(email: String, password: String, displayName: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let changeRequest = result.user.createProfileChangeRequest()
            changeRequest.displayName = displayName
            try await changeRequest.commitChanges()
            await fetchOrCreateProfile(for: result.user)
            isLoggedIn = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Email Sign In
    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            await fetchOrCreateProfile(for: result.user)
            isLoggedIn = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Google Sign In (fixed root view controller lookup)
    func signInWithGoogle() async {
        isLoading = true
        errorMessage = nil

        guard let clientID = FirebaseApp.app()?.options.clientID else {
            errorMessage = "Firebase configuration error"
            isLoading = false
            return
        }

        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        // ✅ Fixed: use connectedScenes to find key window on iOS 15+
        guard let rootVC = await getRootViewController() else {
            errorMessage = "Cannot present Google Sign-In"
            isLoading = false
            return
        }

        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
            guard let idToken = result.user.idToken?.tokenString else {
                errorMessage = "Missing Google ID token"
                isLoading = false
                return
            }
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: result.user.accessToken.tokenString
            )
            let authResult = try await Auth.auth().signIn(with: credential)
            await fetchOrCreateProfile(for: authResult.user)
            isLoggedIn = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Get Root View Controller (iOS 15+ safe)
    private func getRootViewController() async -> UIViewController? {
        // Find the active foreground scene
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
            ?? UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first

        guard let windowScene = scene else { return nil }

        // Get the key window's root view controller
        let rootVC = windowScene.windows
            .first { $0.isKeyWindow }?
            .rootViewController
            ?? windowScene.windows.first?.rootViewController

        // If there's a presented VC, use that instead
        var topVC = rootVC
        while let presented = topVC?.presentedViewController {
            topVC = presented
        }
        return topVC
    }

    // MARK: - Guest
    func continueAsGuest() {
        currentUser = UserProfile.guest
        isLoggedIn = true
    }

    // MARK: - Sign Out
    func signOut() {
        do {
            try Auth.auth().signOut()
            GIDSignIn.sharedInstance.signOut()
            currentUser = nil
            isLoggedIn = false
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Password Reset
    func resetPassword(email: String) async {
        isLoading = true
        errorMessage = nil
        do {
            try await Auth.auth().sendPasswordReset(withEmail: email)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Update Profile
    func updateProfile(displayName: String, favouriteSport: String?,
                       favouriteTeam: String?) async {
        guard var profile = currentUser, !profile.isGuest else { return }
        isLoading = true
        profile.displayName = displayName
        profile.favouriteSport = favouriteSport
        profile.favouriteTeam = favouriteTeam
        do {
            try await db.collection("users").document(profile.id)
                .setData(profile.dictionary, merge: true)
            currentUser = profile
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Delete Account
    func deleteAccount() async {
        guard let profile = currentUser, !profile.isGuest else { return }
        isLoading = true
        do {
            try await db.collection("users").document(profile.id).delete()
            try await Auth.auth().currentUser?.delete()
            currentUser = nil
            isLoggedIn = false
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // MARK: - Fetch or Create Firestore Profile
    private func fetchOrCreateProfile(for user: FirebaseAuth.User) async {
        let docRef = db.collection("users").document(user.uid)
        do {
            let doc = try await docRef.getDocument()
            if doc.exists,
               let data = doc.data(),
               let profile = UserProfile(from: data, id: user.uid) {
                self.currentUser = profile
            } else {
                let newProfile = UserProfile(
                    id: user.uid,
                    displayName: user.displayName ?? "SportsHub User",
                    email: user.email ?? "",
                    photoURL: user.photoURL?.absoluteString
                )
                try await docRef.setData(newProfile.dictionary)
                self.currentUser = newProfile
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
