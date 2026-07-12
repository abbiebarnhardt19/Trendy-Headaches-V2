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
            OnboardingThemeBackground(selectedTheme: selectedTheme)
            
            VStack(spacing: 12) {
                Spacer()
                
                AppTitleText(text: "Choose Your\nTheme")
                
                InstructionalSubtitle( "Pick a color you love — you can change it later in settings.",  fontSize: 14, horizontalPadding: 36)
                
                // Color swatch grid
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(AppTheme.allCases) { theme in
                        ThemeSwatchButton( theme: theme,  isSelected: selectedTheme == theme)
                            { withAnimation(.easeInOut(duration: 0.3)) { selectedTheme = theme } }
                    }
                }
                .padding(.horizontal, 40)
                .padding(.vertical, 20)
                
                if let errorMessage = errorMessage { AppErrorText(text: errorMessage) }
                
                StyledLoadingButton(title: "Continue",  isLoading: isLoading,  isDisabled: false)
                    { Task { await saveAndContinue() }}
                
                Spacer()
            }
            
            // Navigation to next onboarding step
            NavigationLink(destination: OnboardingSymptomsView(),  isActive: $navigateToSymptoms, label: { EmptyView() })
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


#Preview {
    OnboardingThemeView()
        .environmentObject(AppState())
        .environmentObject(ThemeManager())
}
