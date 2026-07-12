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
    
    @State private var hasAgreedToPolicy: Bool = false
    @State private var showDataPolicy: Bool = false
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            CreateAccountViewBackground()
            
            if showConfirmationScreen { ConfirmationView(email: email) { dismiss() }}
            
            else {
                VStack(spacing: 30) {
                    Spacer().frame(height: 90)
                    
                    AppTitleText(text: "Create Account", bottomPadding: 0)
                    
                    StyledField(label: "Email", text: $email, prompt: "", isSecure: false)
                    
                    StyledField(label: "Password", text: $password, prompt: "", isSecure: true)
                    
                    StyledField(label: "Confirm Password", text: $confirmPassword, prompt: "", isSecure: true)
                    
                    if let errorMessage = errorMessage { AppErrorText(text: errorMessage)}
                    
                    // Data Policy Agreement
                    HStack(spacing: 8) {
                        Button(action: { hasAgreedToPolicy.toggle() }) {
                            Image(systemName: hasAgreedToPolicy ? "checkmark.square.fill" : "square")
                                .font(.system(size: 22))
                                .foregroundColor(hasAgreedToPolicy ? AppColors.waveLight  : AppColors.cream.opacity(0.6))
                        }
                        .buttonStyle(.plain)
                        
                        Text("I agree to the")
                            .font(.system(size: 13))
                            .foregroundColor(AppColors.cream)
                        
                        Button(action: { showDataPolicy = true }) {
                            Text("Data & Privacy Policy")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(AppColors.waveLight)
                                .underline()
                        }
                        .buttonStyle(.plain)
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    
                    StyledLoadingButton( title: "Create Account", isLoading: isLoading,  isDisabled: (!hasAgreedToPolicy || !canSubmit) )
                        {  Task { await submitSignUp() }  }
                    
                    Spacer()
                }
                .sheet(isPresented: $showDataPolicy) {
                    DataPolicyView()
                }
                .padding(.horizontal, 15)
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
        
        let result = await CreateAccountFunctions.handleSignUp( email: email, password: password,  confirmPassword: confirmPassword )
        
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
