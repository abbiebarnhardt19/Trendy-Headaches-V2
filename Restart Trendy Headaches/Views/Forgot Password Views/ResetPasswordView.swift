//
//  ResetPasswordView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

struct ResetPasswordView: View {
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var showSuccess: Bool = false
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var themeManager: ThemeManager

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

            if showSuccess {
                successView
            } else {
                resetForm
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private var resetForm: some View {
        VStack(spacing: 20) {
            Spacer()

            AppTitleText(text: "Set New\nPassword")

            StyledField(label: "New Password", text: $newPassword, prompt: "", isSecure: true)

            StyledField(label: "Confirm Password", text: $confirmPassword, prompt: "", isSecure: true)

            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .font(.system(size: 13))
                    .foregroundColor(AppColors.errorRed)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
            }

            StyledLoadingButton(
                title: "Update Password",
                isLoading: isLoading,
                isDisabled: newPassword.isEmpty || confirmPassword.isEmpty
            ) {
                Task { await submitNewPassword() }
            }
            .padding(.top, 16)

            Spacer()
        }
    }

    private var successView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "checkmark.circle")
                .font(.system(size: 64, weight: .light))
                .foregroundColor(AppColors.cream)

            AppTitleText(text: "Password Updated")

            AppBodyText(text: "Your password has been changed successfully.")
                .padding(.horizontal, 36)

            StyledActionButton(title: "Return to Sign In") {
                Task {

                    try? await SupabaseManager.shared.signOut()

                    appState.resetCompleted = true

                    appState.showResetPassword = false
                }
            }
            .padding(.top, 16)

            Spacer()
        }
    }

    private func submitNewPassword() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        let result = await ResetPasswordFunctions.updatePassword(
            newPassword: newPassword,
            confirmPassword: confirmPassword
        )

        switch result {
        case .success:
            showSuccess = true
        case .failure(let message):
            errorMessage = message
        }
    }
}

#Preview {
    NavigationStack {
        ForgotPasswordView()
            .environmentObject(AppState())
            .environmentObject(ThemeManager())
    }
}
