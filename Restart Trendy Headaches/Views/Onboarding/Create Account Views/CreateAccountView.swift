
//  CreateAccountView.swift
//  Restart Trendy Headaches
//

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
                ConfirmationView(email: email) {
                    dismiss()
                }
            } else {
                SignupFormView(
                    email: $email,
                    password: $password,
                    confirmPassword: $confirmPassword,
                    isLoading: isLoading,
                    errorMessage: errorMessage,
                    canSubmit: canSubmit,
                    onSubmit: {
                        Task { await submitSignUp() }
                    }
                )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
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
