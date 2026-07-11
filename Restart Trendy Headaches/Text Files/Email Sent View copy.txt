//
//  ResetLinkSentView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//

import SwiftUI

struct ResetLinkSentView: View {
    let email: String
    let onBackToSignIn: () -> Void
    
    var body: some View {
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
                onBackToSignIn()
            }
            .padding(.top, 16)
            
            Spacer()
        }
    }
}
