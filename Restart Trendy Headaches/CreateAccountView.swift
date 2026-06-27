import SwiftUI

struct CreateAccountView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var showConfirmationScreen: Bool = false

    @Environment(\.dismiss) private var dismiss

    // Shared color tokens (matches landing + login pages)
    private let bgGreen = Color(red: 0.05, green: 0.13, blue: 0.06)
    private let cream = Color(red: 0.88, green: 0.86, blue: 0.80)
    private let darkGreen = Color(red: 0.10, green: 0.20, blue: 0.11)
    private let waveDark = Color(red: 0.25, green: 0.38, blue: 0.24)
    private let waveLight = Color(red: 0.38, green: 0.52, blue: 0.34)

    var body: some View {
        ZStack {
            bgGreen.ignoresSafeArea()

            // Top waves
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.5, isTop: true)
                .fill(waveDark.opacity(0.75))
                .ignoresSafeArea()

            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 1.0, isTop: true)
                .fill(waveLight.opacity(0.85))
                .ignoresSafeArea()

            // Bottom waves
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.2, isTop: false)
                .fill(waveDark.opacity(0.75))
                .ignoresSafeArea()

            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.7, isTop: false)
                .fill(waveLight.opacity(0.85))
                .ignoresSafeArea()

            if showConfirmationScreen {
                confirmationView
            } else {
                signupForm
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    // MARK: - Signup Form

    private var signupForm: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("Creat Account")
                .font(.system(size: 38, weight: .light, design: .serif))
                .foregroundColor(cream)
                .padding(.bottom, 20)

            // Email field
            fieldLabel("Email")
            TextField("", text: $email)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .disableAutocorrection(true)
                .foregroundColor(cream)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(fieldBackground)
                .padding(.horizontal, 36)

            // Password field
            fieldLabel("Password")
            SecureField("", text: $password)
                .textContentType(.oneTimeCode)  // 👈 prevents strong password suggestion
                .foregroundColor(cream)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(fieldBackground)
                .padding(.horizontal, 36)

            // Confirm password field
            fieldLabel("Confirm Password")
            SecureField("", text: $confirmPassword)
                .textContentType(.oneTimeCode)
                .foregroundColor(cream)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(fieldBackground)
                .padding(.horizontal, 36)

            // Error message
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .font(.system(size: 13))
                    .foregroundColor(Color(red: 0.95, green: 0.70, blue: 0.65))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
                    .padding(.top, 4)
            }

            // Create Account button
            Button(action: {
                Task { await handleSignUp() }
            }) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: darkGreen))
                    } else {
                        Text("Create Account")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(darkGreen)
                    }
                }
                .frame(width: 240, height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 25).fill(cream)
                )
            }
            .disabled(isLoading || !canSubmit)
            .opacity(canSubmit ? 1.0 : 0.6)
            .padding(.top, 16)

            Spacer()
        }
    }

    // MARK: - Email Confirmation Screen

    private var confirmationView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "envelope.badge")
                .font(.system(size: 64, weight: .light))
                .foregroundColor(cream)

            Text("Check Your Email")
                .font(.system(size: 30, weight: .light, design: .serif))
                .foregroundColor(cream)
                .multilineTextAlignment(.center)

            Text("We sent a confirmation link to\n\(email)")
                .font(.system(size: 15))
                .foregroundColor(cream.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)

            Text("Tap the link in the email to verify your account, then come back and sign in.")
                .font(.system(size: 14))
                .foregroundColor(cream.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 36)
                .padding(.top, 4)

            Button(action: { dismiss() }) {
                Text("Back to Sign In")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(darkGreen)
                    .frame(width: 220, height: 50)
                    .background(RoundedRectangle(cornerRadius: 25).fill(cream))
            }
            .padding(.top, 16)

            Spacer()
        }
    }

    // MARK: - Helper Views

    private func fieldLabel(_ text: String) -> some View {
        HStack {
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(cream.opacity(0.85))
            Spacer()
        }
        .padding(.horizontal, 36)
    }

    private var fieldBackground: some View {
        RoundedRectangle(cornerRadius: 14)
            .fill(Color.white.opacity(0.08))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(cream.opacity(0.25), lineWidth: 1)
            )
    }

    // MARK: - Validation

    private var canSubmit: Bool {
        !email.isEmpty &&
        !password.isEmpty &&
        !confirmPassword.isEmpty &&
        email.contains("@")
    }

    // MARK: - Signup Handler

    @MainActor
    private func handleSignUp() async {
        errorMessage = nil

        // Client-side validation
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard cleanEmail.contains("@"), cleanEmail.contains(".") else {
            errorMessage = "Please enter a valid email address."
            return
        }

        guard password.count >= 6 else {
            errorMessage = "Password must be at least 6 characters."
            return
        }

        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let success = try await SupabaseManager.shared.signUp(
                email: cleanEmail,
                password: password
            )
            if success {
                showConfirmationScreen = true
            }
        } catch {
            let msg = error.localizedDescription.lowercased()
            if msg.contains("already registered") || msg.contains("already exists") || msg.contains("user already") {
                errorMessage = "An account with this email already exists. Try signing in instead."
            } else if msg.contains("invalid") && msg.contains("email") {
                errorMessage = "Please enter a valid email address."
            } else if msg.contains("password") {
                errorMessage = "Password is too weak. Try a longer one."
            } else if msg.contains("network") || msg.contains("connection") {
                errorMessage = "Network error. Check your connection and try again."
            } else {
                errorMessage = "Sign up failed: \(error.localizedDescription)"
            }
        }
    }
}

#Preview {
    NavigationStack {
        CreateAccountView()
    }
}
