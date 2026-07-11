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
            themeManager.currentTheme.background.ignoresSafeArea()
            
            // --- WAVES ---
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.3, isTop: false)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.6, isTop: false)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Spacer()
                
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 72, weight: .light))
                    .foregroundColor(AppColors.cream)
                
                AppTitleText(text: "Success!")
                
                AppBodyText(text: "Your email has been confirmed.")
                    .opacity(0.85)
                    .padding(.horizontal, 36)
                
                AppBodyText(text: "Continue to finish setting up your account.")
                    .font(.system(size: 14))
                    .opacity(0.7)
                    .padding(.horizontal, 36)
                
                StyledActionButton(title: "Continue") {
                    navigateToOnboarding = true
                }
                .padding(.top, 16)
                
                Spacer()
            }
            
            // Hidden navigation to onboarding
            NavigationLink(
                destination: OnboardingThemeView(),
                isActive: $navigateToOnboarding,
                label: { EmptyView() }
            )
            .hidden()
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
