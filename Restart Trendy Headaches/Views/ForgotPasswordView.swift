import SwiftUI

struct ForgotPasswordView: View {
    
    @EnvironmentObject var appState: AppState
    
    @State private var email: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var showConfirmationScreen: Bool = false

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            // --- WAVES ---
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                .fill(AppColors.waveDark.opacity(0.75))
                .ignoresSafeArea()

            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
                .fill(AppColors.waveLight.opacity(0.85))
                .ignoresSafeArea()

            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.3, isTop: false)
                .fill(AppColors.waveDark.opacity(0.75))
                .ignoresSafeArea()

            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.6, isTop: false)
                .fill(AppColors.waveLight.opacity(0.85))
                .ignoresSafeArea()

            if showConfirmationScreen {
                confirmationView
            } else {
                resetForm
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {

                
                // If somehow we appeared while flag is set, dismiss
                if appState.resetCompleted {
                    appState.resetCompleted = false
                    dismiss()
                    return
                }
                
                // Normal first-appearance reset
                showConfirmationScreen = false
                email = ""
                errorMessage = nil
            }
            .onChange(of: appState.resetCompleted) { _, newValue in

                if newValue {
                    appState.resetCompleted = false
                    dismiss()
                }
            }

    }

    // MARK: - Reset Form
    private var resetForm: some View {
        VStack(spacing: 20) {
            Spacer()

            AppTitleText(text: "Reset\nPassword")

            AppBodyText(text: "Enter the email associated with your account and we'll send you a link to reset your password.")
                .font(.system(size: 14))
                .opacity(0.8)
                .padding(.horizontal, 36)
                .padding(.bottom, 12)

            StyledField(label: "Email", text: $email, prompt: "", isSecure: false)
                .keyboardType(.emailAddress)
                .autocapitalization(.none)

            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .font(.system(size: 13))
                    .foregroundColor(AppColors.errorRed)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
            }

            StyledLoadingButton(
                title: "Send Reset Link",
                isLoading: isLoading,
                isDisabled: email.isEmpty
            ) {
                Task { await submitReset() }
            }
            .padding(.top, 16)

            Button(action: { dismiss() }) {
                Text("Back to Sign In")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppColors.cream.opacity(0.8))
                    .underline()
            }
            .buttonStyle(.plain) 
            .padding(.top, 8)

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

            AppBodyText(text: "We sent a password reset link to\n\(email)")
                .padding(.horizontal, 36)

            AppBodyText(text: "Tap the link in the email to set a new password, then return to sign in.")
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

    // MARK: - View Helper
    private func submitReset() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        let result = await ForgotPasswordFunctions.handlePasswordReset(email: email)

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
        ForgotPasswordView()
    }
}
