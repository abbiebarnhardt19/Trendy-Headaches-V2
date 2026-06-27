import SwiftUI

struct LoginView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var navigateToLog: Bool = false

    // Shared color tokens (matches landing page)
    private let bgGreen = Color(red: 0.05, green: 0.13, blue: 0.06)
    private let cream = Color(red: 0.88, green: 0.86, blue: 0.80)
    private let darkGreen = Color(red: 0.10, green: 0.20, blue: 0.11)
    private let waveDark = Color(red: 0.25, green: 0.38, blue: 0.24)
    private let waveLight = Color(red: 0.38, green: 0.52, blue: 0.34)

    var body: some View {
        ZStack {
            bgGreen.ignoresSafeArea()

            // Top waves
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.3, isTop: true)
                .fill(waveDark.opacity(0.75))
                .ignoresSafeArea()

            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.8, isTop: true)
                .fill(waveLight.opacity(0.85))
                .ignoresSafeArea()

            // Bottom waves
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.6, isTop: false)
                .fill(waveDark.opacity(0.75))
                .ignoresSafeArea()

            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.1, isTop: false)
                .fill(waveLight.opacity(0.85))
                .ignoresSafeArea()

            // Form
            VStack(spacing: 20) {
                Spacer()

                Text("Welcome\nBack")
                    .font(.system(size: 38, weight: .light, design: .serif))
                    .foregroundColor(cream)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.bottom, 20)

                // Email field
                VStack(alignment: .leading, spacing: 6) {
                    Text("Email")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(cream.opacity(0.85))

                    TextField("", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .foregroundColor(cream)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.08))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(cream.opacity(0.25), lineWidth: 1)
                                )
                        )
                }
                .padding(.horizontal, 36)

                // Password field
                VStack(alignment: .leading, spacing: 6) {
                    Text("Password")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(cream.opacity(0.85))

                    SecureField("", text: $password)
                        .foregroundColor(cream)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.08))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(cream.opacity(0.25), lineWidth: 1)
                                )
                        )
                }
                .padding(.horizontal, 36)

                // Forgot password link
                HStack {
                    Spacer()
                    NavigationLink(destination: ForgotPasswordView()) {
                        Text("Forgot Password?")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(cream.opacity(0.80))
                            .underline()
                    }
                }
                .padding(.horizontal, 36)
                .padding(.top, 4)

                // Error message
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 13))
                        .foregroundColor(Color(red: 0.95, green: 0.70, blue: 0.65))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 36)
                        .padding(.top, 4)
                }

                // Log In button
                Button(action: {
                    Task { await handleLogin() }
                }) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: darkGreen))
                        } else {
                            Text("Log In")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(darkGreen)
                        }
                    }
                    .frame(width: 220, height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 25).fill(cream)
                    )
                }
                .disabled(isLoading || email.isEmpty || password.isEmpty)
                .opacity((email.isEmpty || password.isEmpty) ? 0.6 : 1.0)
                .padding(.top, 16)

                Spacer()
            }

            // Hidden navigation to LogView on success
            NavigationLink(
                destination: LogView(),
                isActive: $navigateToLog,
                label: { EmptyView() }
            )
            .hidden()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    // MARK: - Login Handler
    @MainActor
    private func handleLogin() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            let success = try await SupabaseManager.shared.login(
                email: cleanEmail,
                password: password
            )
            if success {
                navigateToLog = true
            }
        } catch {
            // Friendly error messages for common Supabase Auth errors
            let msg = error.localizedDescription.lowercased()
            if msg.contains("invalid") || msg.contains("credentials") {
                errorMessage = "Invalid email or password."
            } else if msg.contains("confirm") || msg.contains("not confirmed") {
                errorMessage = "Please check your email and confirm your account first."
            } else if msg.contains("network") || msg.contains("connection") {
                errorMessage = "Network error. Check your connection and try again."
            } else {
                errorMessage = "Login failed: \(error.localizedDescription)"
            }
        }
    }
}

#Preview {
    NavigationStack {
        LoginView()
    }
}
