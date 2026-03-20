// Views/ProfileView.swift

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var auth: AuthService
    @State private var showEditProfile = false
    @State private var showSignOutConfirm = false
    @State private var showDeleteConfirm = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.groupedBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        profileHeader
                        if let profile = auth.currentUser {
                            if !profile.isGuest {
                                infoCard(profile: profile)
                                preferencesCard(profile: profile)
                            } else {
                                guestCard
                            }
                        }
                        actionsCard
                    }
                    .padding()
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if !(auth.currentUser?.isGuest ?? true) {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Edit") { showEditProfile = true }
                    }
                }
            }
            .sheet(isPresented: $showEditProfile) {
                EditProfileView()
            }

            // ✅ Sign Out confirmation
            .confirmationDialog(
                "Sign Out",
                isPresented: $showSignOutConfirm,
                titleVisibility: .visible
            ) {
                Button("Sign Out", role: .destructive) {
                    auth.signOut()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to sign out of SportsHub?")
            }

            // Delete Account confirmation
            .confirmationDialog(
                "Delete Account",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete Account", role: .destructive) {
                    Task { await auth.deleteAccount() }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will permanently delete your account and all data. This cannot be undone.")
            }
        }
    }

    // MARK: - Profile Header
    private var profileHeader: some View {
        CardView {
            VStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [AppColors.accentFallback, AppColors.cricketBlue],
                            startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 88, height: 88)
                    Text(initials)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                }

                VStack(spacing: 4) {
                    Text(auth.currentUser?.displayName ?? "SportsHub User")
                        .font(.title2.weight(.bold))
                    if let email = auth.currentUser?.email, !email.isEmpty {
                        Text(email)
                            .font(.subheadline)
                            .foregroundStyle(AppColors.secondaryText)
                    }
                }

                if auth.currentUser?.isGuest == true {
                    Text("Guest Account")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12).padding(.vertical, 4)
                        .background(Color.orange)
                        .clipShape(Capsule())
                }

                if let joined = auth.currentUser?.joinedDate {
                    Text("Member since \(joined, format: .dateTime.month().year())")
                        .font(.caption)
                        .foregroundStyle(AppColors.tertiaryText)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(20)
        }
    }

    // MARK: - Info Card
    private func infoCard(profile: UserProfile) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Account Info").font(.headline).padding(.bottom, 12)
                StatRow(label: "Name", value: profile.displayName, icon: "person.fill")
                Divider().padding(.vertical, 6)
                StatRow(label: "Email", value: profile.email, icon: "envelope.fill")
            }
            .padding(16)
        }
    }

    // MARK: - Preferences Card
    private func preferencesCard(profile: UserProfile) -> some View {
        CardView {
            VStack(alignment: .leading, spacing: 0) {
                Text("Preferences").font(.headline).padding(.bottom, 12)
                StatRow(
                    label: "Favourite Sport",
                    value: profile.favouriteSport ?? "Not set",
                    icon: "sportscourt.fill"
                )
                Divider().padding(.vertical, 6)
                StatRow(
                    label: "Favourite Team",
                    value: profile.favouriteTeam ?? "Not set",
                    icon: "shield.fill"
                )
            }
            .padding(16)
        }
    }

    // MARK: - Guest Card
    private var guestCard: some View {
        CardView {
            VStack(spacing: 12) {
                Image(systemName: "person.crop.circle.badge.questionmark")
                    .font(.system(size: 40))
                    .foregroundStyle(AppColors.secondaryText)
                Text("You're browsing as a guest")
                    .font(.headline)
                Text("Create an account to save your favourites, sync across devices, and access all features.")
                    .font(.subheadline)
                    .foregroundStyle(AppColors.secondaryText)
                    .multilineTextAlignment(.center)
                Button {
                    auth.signOut()
                } label: {
                    Text("Create Account")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity).padding()
                        .background(AppColors.accentFallback)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(20)
        }
    }

    // MARK: - Actions Card
    private var actionsCard: some View {
        CardView {
            VStack(spacing: 0) {
                // ✅ Sign Out — now shows confirmation dialog
                Button {
                    showSignOutConfirm = true
                } label: {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundStyle(.orange)
                        Text("Sign Out")
                            .foregroundStyle(.orange)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(AppColors.tertiaryText)
                    }
                    .padding(16)
                }

                if !(auth.currentUser?.isGuest ?? true) {
                    Divider()
                    // Delete Account — also shows confirmation dialog
                    Button {
                        showDeleteConfirm = true
                    } label: {
                        HStack {
                            Image(systemName: "trash.fill").foregroundStyle(.red)
                            Text("Delete Account").foregroundStyle(.red)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(AppColors.tertiaryText)
                        }
                        .padding(16)
                    }
                }
            }
        }
    }

    // MARK: - Initials helper
    private var initials: String {
        let name = auth.currentUser?.displayName ?? "G"
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))".uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }
}

// MARK: - EditProfileView
struct EditProfileView: View {
    @EnvironmentObject var auth: AuthService
    @Environment(\.dismiss) private var dismiss

    @State private var displayName: String = ""
    @State private var favouriteSport: String = ""
    @State private var favouriteTeam: String = ""

    let sports = ["Football", "Cricket", "Basketball", "Tennis",
                  "Baseball", "Rugby", "Cycling", "Running", "Other"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Personal Info") {
                    HStack {
                        Text("Name")
                        Spacer()
                        TextField("Display Name", text: $displayName)
                            .multilineTextAlignment(.trailing)
                    }
                }
                Section("Preferences") {
                    Picker("Favourite Sport", selection: $favouriteSport) {
                        Text("None").tag("")
                        ForEach(sports, id: \.self) { Text($0).tag($0) }
                    }
                    HStack {
                        Text("Favourite Team")
                        Spacer()
                        TextField("e.g. Arsenal", text: $favouriteTeam)
                            .multilineTextAlignment(.trailing)
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        Task {
                            await auth.updateProfile(
                                displayName: displayName,
                                favouriteSport: favouriteSport.isEmpty ? nil : favouriteSport,
                                favouriteTeam: favouriteTeam.isEmpty ? nil : favouriteTeam
                            )
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                    .disabled(auth.isLoading)
                }
            }
            .onAppear {
                displayName = auth.currentUser?.displayName ?? ""
                favouriteSport = auth.currentUser?.favouriteSport ?? ""
                favouriteTeam = auth.currentUser?.favouriteTeam ?? ""
            }
        }
    }
}

#Preview {
    ProfileView().environmentObject(AuthService.shared)
}
