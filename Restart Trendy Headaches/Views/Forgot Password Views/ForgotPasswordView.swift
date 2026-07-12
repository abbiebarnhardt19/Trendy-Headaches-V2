//
//  ForgotPasswordView.swift
//  Restart Trendy Headaches
//

import SwiftUI

struct ForgotPasswordView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var themeManager: ThemeManager
    
    @State private var email: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var showConfirmationScreen: Bool = false
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            ForgotPasswordBackground()
            
            if showConfirmationScreen {
                ResetLinkSentView(email: email) {
                    dismiss()
                }
            } else {
                ResetPasswordFormView(
                    email: $email,
                    isLoading: isLoading,
                    errorMessage: errorMessage,
                    onSubmit: {
                        Task { await submitReset() }
                    },
                    onBackToSignIn: {
                        dismiss()
                    }
                )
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
    
    // MARK: - Logic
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
            .environmentObject(AppState())
            .environmentObject(ThemeManager())
    }
}
