//  SignupFormView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//

import SwiftUI

struct SignupFormView: View {
    @Binding var email: String
    @Binding var password: String
    @Binding var confirmPassword: String
    
    let isLoading: Bool
    let errorMessage: String?
    let canSubmit: Bool
    let onSubmit: () -> Void
    
    var body: some View {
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
            
            StyledLoadingButton(
                title: "Create Account",
                isLoading: isLoading,
                isDisabled: !canSubmit
            ) {
                onSubmit()
            }
            .padding(.top, 16)
            
            Spacer()
        }
    }
}
