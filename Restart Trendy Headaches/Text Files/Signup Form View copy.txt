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
    
    @State private var hasAgreedToPolicy: Bool = false
    @State private var showDataPolicy: Bool = false
    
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
            
            // Data Policy Agreement
            HStack(spacing: 8) {
                Button(action: { hasAgreedToPolicy.toggle() }) {
                    Image(systemName: hasAgreedToPolicy ? "checkmark.square.fill" : "square")
                        .font(.system(size: 22))
                        .foregroundColor(hasAgreedToPolicy
                                         ? AppColors.waveLight
                                         : AppColors.cream.opacity(0.6))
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
            .padding(.horizontal, 40)
            
            StyledLoadingButton(
                title: "Create Account",
                isLoading: isLoading,
                isDisabled: (!hasAgreedToPolicy || !canSubmit)
            ) {
                onSubmit()
            }
            .padding(.top, 16)
            
            Spacer()
        }
        .sheet(isPresented: $showDataPolicy) {
            DataPolicyView()
        }
    }
}
