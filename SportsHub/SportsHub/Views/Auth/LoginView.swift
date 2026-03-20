//
//  LoginView.swift
//  SportsHub
//
//  Created by Nisarga Patil on 19/03/26.
//


// Views/Auth/LoginView.swift
// Login with Email, Google, and Guest only (no Apple — requires paid dev account)

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var auth: AuthService
    @State private var showSignUp = false
    @State private var showForgotPassword = false
    @State private var email = ""
    @State private var password = ""
    @State private var isPasswordVisible = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.05, green: 0.1, blue: 0.2),
                             Color(red: 0.1, green: 0.2, blue: 0.4)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 28) {
                        logoSection.padding(.top, 60)
                        emailSection

                        // Sign In button
                        Button {
                            Task { await auth.signIn(email: email, password: password) }
                        } label: {
                            primaryButton(title: "Sign In", isLoading: auth.isLoading)
                        }
                        .disabled(email.isEmpty || password.isEmpty || auth.isLoading)

                        Button("Forgot Password?") { showForgotPassword = true }
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.7))

                        divider

                        // Google Sign-In
                        Button {
                            Task { await auth.signInWithGoogle() }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "g.circle.fill")
                                    .font(.title3).foregroundStyle(.red)
                                Text("Continue with Google")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.black)
                            }
                            .frame(maxWidth: .infinity).padding()
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        // Guest
                        Button {
                            auth.continueAsGuest()
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "person.fill")
                                    .font(.title3).foregroundStyle(.white.opacity(0.7))
                                Text("Continue as Guest")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                            }
                            .frame(maxWidth: .infinity).padding()
                            .background(.white.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.3)))
                        }

                        // Sign Up link
                        HStack {
                            Text("Don't have an account?")
                                .foregroundStyle(.white.opacity(0.6))
                            Button("Sign Up") { showSignUp = true }
                                .foregroundStyle(.white).fontWeight(.semibold)
                        }
                        .font(.subheadline)
                        .padding(.bottom, 40)
                    }
                    .padding(.horizontal, 24)
                }
            }
            .navigationDestination(isPresented: $showSignUp) { SignUpView() }
            .sheet(isPresented: $showForgotPassword) { ForgotPasswordView() }
            .alert("Error", isPresented: .constant(auth.errorMessage != nil)) {
                Button("OK") { auth.errorMessage = nil }
            } message: {
                Text(auth.errorMessage ?? "")
            }
        }
    }

    // MARK: - Logo
    private var logoSection: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle().fill(.white.opacity(0.15)).frame(width: 90, height: 90)
                Image(systemName: "sportscourt.fill")
                    .font(.system(size: 40)).foregroundStyle(.white)
            }
            Text("SportsHub")
                .font(.system(size: 34, weight: .bold)).foregroundStyle(.white)
            Text("Your ultimate sports companion")
                .font(.subheadline).foregroundStyle(.white.opacity(0.7))
        }
    }

    // MARK: - Email Fields
    private var emailSection: some View {
        VStack(spacing: 14) {
            HStack {
                Image(systemName: "envelope.fill")
                    .foregroundStyle(.white.opacity(0.6)).frame(width: 20)
                TextField("Email", text: $email)
                    .foregroundStyle(.white).keyboardType(.emailAddress)
                    .autocapitalization(.none).tint(.white)
            }
            .padding()
            .background(.white.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.2)))

            HStack {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.white.opacity(0.6)).frame(width: 20)
                Group {
                    if isPasswordVisible {
                        TextField("Password", text: $password)
                    } else {
                        SecureField("Password", text: $password)
                    }
                }
                .foregroundStyle(.white).tint(.white)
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

    // MARK: - Divider
    private var divider: some View {
        HStack {
            Rectangle().fill(.white.opacity(0.2)).frame(height: 1)
            Text("or").font(.caption).foregroundStyle(.white.opacity(0.5)).padding(.horizontal, 8)
            Rectangle().fill(.white.opacity(0.2)).frame(height: 1)
        }
    }

    // MARK: - Primary Button
    private func primaryButton(title: String, isLoading: Bool) -> some View {
        HStack {
            if isLoading { ProgressView().tint(.white) }
            else { Text(title).font(.headline).foregroundStyle(.white) }
        }
        .frame(maxWidth: .infinity).padding()
        .background(AppColors.accentFallback)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    LoginView().environmentObject(AuthService.shared)
}