//
//  OnboardingView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

struct OnboardingThemeView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
    @State private var selectedTheme: AppTheme = .green
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var navigateToSymptoms: Bool = false
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        ZStack {
            selectedTheme.background.ignoresSafeArea()
            
            // --- WAVES (preview of selected theme) ---
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                .fill(selectedTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
                .fill(selectedTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.3, isTop: false)
                .fill(selectedTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.6, isTop: false)
                .fill(selectedTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            
            VStack(spacing: 12) {
                Spacer()
                
                AppTitleText(text: "Choose Your\nTheme")
                
                AppBodyText(text: "Pick a color you love — you can change it later in settings.")
                    .font(.system(size: 14))
                    .opacity(0.8)
                    .padding(.horizontal, 36)
                    .padding(.bottom, 8)
                
                // Color swatch grid
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(AppTheme.allCases) { theme in
                        ThemeSwatchButton(
                            theme: theme,
                            isSelected: selectedTheme == theme
                        ) {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                selectedTheme = theme
                            }
                        }
                    }
                }
                .padding(.horizontal, 40)
                
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 13))
                        .foregroundColor(AppColors.errorRed)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 36)
                }
                
                StyledLoadingButton(
                    title: "Continue",
                    isLoading: isLoading,
                    isDisabled: false
                ) {
                    Task { await saveAndContinue() }
                }
                .padding(.top, 16)
                
                Spacer()
            }
            
            // Navigation to next onboarding step
            NavigationLink(
                destination: OnboardingSymptomsView(),
                isActive: $navigateToSymptoms,
                label: { EmptyView() }
            )
            .hidden()
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
    
    private func saveAndContinue() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        
        let result = await OnboardingFunctions.saveTheme(selectedTheme)
        
        switch result {
        case .success:
            themeManager.setTheme(selectedTheme)
            navigateToSymptoms = true
        case .failure(let message):
            errorMessage = "Couldn't save theme: \(message)"
        }
    }
}

// MARK: - Theme Swatch Button
struct ThemeSwatchButton: View {
    let theme: AppTheme
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // The main color circle (using the theme's background color)
                Circle()
                    .fill(theme.background)
                    .frame(width: 80, height: 80)
                    // The constant cream border
                    .overlay(
                        Circle()
                            .stroke(AppColors.cream.opacity(0.8), lineWidth: 2)
                    )
                
                // Selection indicator
                if isSelected {
                    
                    // Checkmark
                    Image(systemName: "checkmark")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(AppColors.cream)
                }
            }
        }
        .buttonStyle(.plain)
    }
}


#Preview {
    OnboardingThemeView()
        .environmentObject(AppState())
        .environmentObject(ThemeManager())
}
