import SwiftUI

struct CreateAccountView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var showConfirmationScreen: Bool = false

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            // --- WAVES ---
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.5, isTop: true)
                .fill(AppColors.waveDark.opacity(0.75))
                .ignoresSafeArea()

            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 1.0, isTop: true)
                .fill(AppColors.waveLight.opacity(0.85))
                .ignoresSafeArea()

            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.2, isTop: false)
                .fill(AppColors.waveDark.opacity(0.75))
                .ignoresSafeArea()

            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.7, isTop: false)
                .fill(AppColors.waveLight.opacity(0.85))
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

            AppTitleText(text: "Create Account")

            StyledField(label: "Email", text: $email, prompt: "", isSecure: false)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)

            StyledField(label: "Password", text: $password, prompt: "", isSecure: true)

            StyledField(label: "Confirm Password", text: $confirmPassword, prompt: "", isSecure: true)

            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .font(.system(size: 13))
                    .foregroundColor(AppColors.errorRed)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
            }

            StyledLoadingButton(title: "Create Account", isLoading: isLoading, isDisabled: !canSubmit) {
                Task { await submitSignUp() }
            }
            .padding(.top, 16)

            Spacer()
        }
    }

    // MARK: - Confirmation View
    private var confirmationView: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "envelope.badge")
                .font(.system(size: 64, weight: .light))
                .foregroundColor(AppColors.cream)
            
            AppTitleText(text: "Check Your Email")
            
            AppBodyText(text: "We sent a confirmation link to\n\(email)")
                .padding(.horizontal, 36)
            
            AppBodyText(text: "Tap the link to confirm your account and finish setup.")
                .font(.system(size: 14))
                .opacity(0.7)
                .padding(.horizontal, 36)
            
            StyledActionButton(title: "Back to Sign In") {
                dismiss()
            }
            .padding(.top, 16)
            
            Spacer()
        }
    }

    // MARK: - View-Level Helpers
    private var canSubmit: Bool {
        !email.isEmpty && !password.isEmpty && !confirmPassword.isEmpty && email.contains("@")
    }

    // Thin wrapper that calls the function file and updates UI state
    private func submitSignUp() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        let result = await CreateAccountFunctions.handleSignUp(
            email: email,
            password: password,
            confirmPassword: confirmPassword
        )

        switch result {
        case .success:
            showConfirmationScreen = true
        case .failure(let message):
            errorMessage = message
        }
    }
}

#Preview {
    NavigationStack {
        CreateAccountView()
    }
}
