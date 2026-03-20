//
//  SignUpView.swift
//  SportsHub
//
//  Created by Nisarga Patil on 19/03/26.
//


// Views/Auth/SignUpView.swift

import SwiftUI

struct SignUpView: View {
    @EnvironmentObject var auth: AuthService
    @Environment(\.dismiss) private var dismiss

    @State private var displayName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isPasswordVisible = false
    @State private var validationError: String? = nil

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.1, blue: 0.2),
                         Color(red: 0.1, green: 0.2, blue: 0.4)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()

            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 6) {
                        Text("Create Account")
                            .font(.system(size: 30, weight: .bold)).foregroundStyle(.white)
                        Text("Join SportsHub today")
                            .font(.subheadline).foregroundStyle(.white.opacity(0.6))
                    }
                    .padding(.top, 40)

                    VStack(spacing: 14) {
                        authField(icon: "person.fill", placeholder: "Full Name", text: $displayName)
                        authField(icon: "envelope.fill", placeholder: "Email", text: $email,
                                  keyboard: .emailAddress)
                        passwordField(placeholder: "Password", text: $password)
                        passwordField(placeholder: "Confirm Password", text: $confirmPassword)
                    }

                    if let error = validationError ?? auth.errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                            Text(error).font(.caption).foregroundStyle(.orange)
                        }
                        .padding(10)
                        .background(.orange.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    Button {
                        signUp()
                    } label: {
                        HStack {
                            if auth.isLoading { ProgressView().tint(.white) }
                            else { Text("Create Account").font(.headline).foregroundStyle(.white) }
                        }
                        .frame(maxWidth: .infinity).padding()
                        .background(AppColors.accentFallback)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(auth.isLoading)

                    Button("Already have an account? Sign In") { dismiss() }
                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                        .padding(.bottom, 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func signUp() {
        validationError = nil
        auth.errorMessage = nil

        guard !displayName.trimmingCharacters(in: .whitespaces).isEmpty else {
            validationError = "Please enter your name."; return
        }
        guard email.contains("@") else {
            validationError = "Please enter a valid email."; return
        }
        guard password.count >= 6 else {
            validationError = "Password must be at least 6 characters."; return
        }
        guard password == confirmPassword else {
            validationError = "Passwords do not match."; return
        }
        Task {
            await auth.signUp(email: email, password: password,
                              displayName: displayName.trimmingCharacters(in: .whitespaces))
        }
    }

    private func authField(icon: String, placeholder: String,
                            text: Binding<String>,
                            keyboard: UIKeyboardType = .default) -> some View {
        HStack {
            Image(systemName: icon).foregroundStyle(.white.opacity(0.6)).frame(width: 20)
            TextField(placeholder, text: text)
                .foregroundStyle(.white).tint(.white)
                .keyboardType(keyboard).autocapitalization(.none)
        }
        .padding()
        .background(.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.2)))
    }

    private func passwordField(placeholder: String, text: Binding<String>) -> some View {
        HStack {
            Image(systemName: "lock.fill").foregroundStyle(.white.opacity(0.6)).frame(width: 20)
            if isPasswordVisible {
                TextField(placeholder, text: text).foregroundStyle(.white).tint(.white)
            } else {
                SecureField(placeholder, text: text).foregroundStyle(.white).tint(.white)
            }
            Button {
                isPasswordVisible.toggle()
            } label: {
                Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding()
        .background(.white.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.2)))
    }
}