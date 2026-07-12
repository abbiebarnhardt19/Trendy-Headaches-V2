//
//  EmailConfirmedView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

struct EmailConfirmedView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
    @State private var navigateToOnboarding: Bool = false
    
    var body: some View {
        ZStack {
            EmailConfirmedViewBackground()
            
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 72, weight: .light))
                    .foregroundColor(AppColors.cream)
                
                AppTitleText(text: "Success!")
                
                AppBodyText(text: "Your email has been confirmed. Continue to finish setting up your account. ")
                
                StyledActionButton(title: "Continue") { navigateToOnboarding = true }
                    .padding(.top, 16)
                
                Spacer()
            }
            
            // Hidden navigation to onboarding
            NavigationLink( destination: OnboardingThemeView(),  isActive: $navigateToOnboarding,  label: { EmptyView() } )
            .hidden()
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

#Preview {
    NavigationStack {
        EmailConfirmedView()
            .environmentObject(ThemeManager())
            .environmentObject(AppState())
    }
}
