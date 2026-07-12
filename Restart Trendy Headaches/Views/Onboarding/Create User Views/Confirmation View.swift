//
//  Confirmation View.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/12/26.
//

import SwiftUI

struct ConfirmationView: View {
    let email: String
    let onBackToSignIn: () -> Void
    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ZStack {
                    LandingPageBackground()
                    
                    // --- CENTER CONTENT ---
                    VStack(spacing: 24) {
                        Spacer()
                        
                        Image(systemName: "envelope.badge")
                            .font(.system(size: 64, weight: .light))
                            .foregroundColor(AppColors.cream)
                        
                        AppTitleText(text: "Check Your Email")
                        
                        AppBodyText(text: "We sent a confirmation link to\n\(email)")

                        
                        InstructionalSubtitle( "We sent a confirmation link to\n\(email). Tap the link to confirm your account and finish setup.", fontSize: 14, horizontalPadding: 36)
                        
                        StyledActionButton(title: "Back to Sign In") { onBackToSignIn() }
                            .padding(.top, 16)
                        
                        Spacer()
                    }
                }
            }
            .ignoresSafeArea()
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    ConfirmationView(email: "abigail@example.com") {
        print("Back to Sign In tapped")
    }
}
