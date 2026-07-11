//
//  ConfirmationView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//

import SwiftUI

struct ConfirmationView: View {
    let email: String
    let onBackToSignIn: () -> Void
    
    var body: some View {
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
                onBackToSignIn()
            }
            .padding(.top, 16)
            
            Spacer()
        }
    }
}
