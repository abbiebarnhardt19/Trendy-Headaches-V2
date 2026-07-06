//
//  ResetPasswordFormView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//

import SwiftUI

struct ResetPasswordFormView: View {
    @Binding var email: String
    
    let isLoading: Bool
    let errorMessage: String?
    let onSubmit: () -> Void
    let onBackToSignIn: () -> Void
    
    var body: some View {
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
                onSubmit()
            }
            .padding(.top, 16)
            
            Button(action: onBackToSignIn) {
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
}
