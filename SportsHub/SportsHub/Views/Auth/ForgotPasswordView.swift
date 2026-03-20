//
//  ForgotPasswordView.swift
//  SportsHub
//
//  Created by Nisarga Patil on 19/03/26.
//


// Views/Auth/ForgotPasswordView.swift

import SwiftUI

struct ForgotPasswordView: View {
    @EnvironmentObject var auth: AuthService
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var emailSent = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.05, green: 0.1, blue: 0.2),
                             Color(red: 0.1, green: 0.2, blue: 0.4)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                ).ignoresSafeArea()

                VStack(spacing: 24) {
                    Spacer()

                    Image(systemName: emailSent ? "checkmark.circle.fill" : "lock.rotation")
                        .font(.system(size: 60))
                        .foregroundStyle(emailSent ? .green : .white)

                    Text(emailSent ? "Email Sent!" : "Reset Password")
                        .font(.title.weight(.bold)).foregroundStyle(.white)

                    Text(emailSent
                         ? "Check your inbox for a password reset link."
                         : "Enter your email and we'll send you a reset link.")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.7))
                        .multilineTextAlignment(.center).padding(.horizontal)

                    if !emailSent {
                        HStack {
                            Image(systemName: "envelope.fill").foregroundStyle(.white.opacity(0.6))
                            TextField("Email", text: $email)
                                .foregroundStyle(.white).tint(.white)
                                .keyboardType(.emailAddress).autocapitalization(.none)
                        }
                        .padding()
                        .background(.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.2)))
                        .padding(.horizontal)

                        Button {
                            Task {
                                await auth.resetPassword(email: email)
                                if auth.errorMessage == nil { emailSent = true }
                            }
                        } label: {
                            HStack {
                                if auth.isLoading { ProgressView().tint(.white) }
                                else { Text("Send Reset Link").font(.headline).foregroundStyle(.white) }
                            }
                            .frame(maxWidth: .infinity).padding()
                            .background(AppColors.accentFallback)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal)
                        .disabled(email.isEmpty || auth.isLoading)
                    } else {
                        Button {
                            dismiss()
                        } label: {
                            Text("Back to Sign In")
                                .font(.headline).foregroundStyle(.white)
                                .frame(maxWidth: .infinity).padding()
                                .background(AppColors.accentFallback)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal)
                    }

                    Spacer()
                }
            }
            .navigationTitle("Forgot Password")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundStyle(.white)
                }
            }
        }
    }
}