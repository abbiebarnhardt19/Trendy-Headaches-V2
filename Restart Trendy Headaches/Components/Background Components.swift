//
//  Background Components.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/12/26.
//

import SwiftUI

// MARK: - Smooth Sine Wave Shape
// Reusable wave shape — calls into WaveFunctions for the math
struct SmoothWave: Shape {
    var amplitude: CGFloat
    var baseline: CGFloat
    var phase: CGFloat
    var isTop: Bool

    func path(in rect: CGRect) -> Path {
        return WaveFunctions.createWavePath(
            in: rect,
            amplitude: amplitude,
            baseline: baseline,
            phase: phase,
            isTop: isTop
        )
    }
}


struct ProfileBackground: View {
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        ZStack {
            themeManager.currentTheme.background
                .ignoresSafeArea()
            
            // --- TOP WAVES ---
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            
            // --- BOTTOM WAVES ---
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.3, isTop: false)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.8, isTop: false)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
        }
    }
}

struct ProfileImportBackground: View {
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        ZStack {
            themeManager.currentTheme.background.ignoresSafeArea()
            
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
        }
    }
}

struct ForgotPasswordBackground: View{
    var body: some View{
        AppColors.background.ignoresSafeArea()
        
        // --- WAVES ---
        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
            .fill(AppColors.waveDark.opacity(0.75))
            .ignoresSafeArea()
        
        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
            .fill(AppColors.waveLight.opacity(0.85))
            .ignoresSafeArea()
        
        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.3, isTop: false)
            .fill(AppColors.waveDark.opacity(0.75))
            .ignoresSafeArea()
        
        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.6, isTop: false)
            .fill(AppColors.waveLight.opacity(0.85))
            .ignoresSafeArea()
    }
}

struct ResetPasswordBackground: View{
    var body: some View{
        AppColors.background.ignoresSafeArea()

        // --- WAVES ---
        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
            .fill(AppColors.waveDark.opacity(0.75))
            .ignoresSafeArea()

        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
            .fill(AppColors.waveLight.opacity(0.85))
            .ignoresSafeArea()

        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.3, isTop: false)
            .fill(AppColors.waveDark.opacity(0.75))
            .ignoresSafeArea()

        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.6, isTop: false)
            .fill(AppColors.waveLight.opacity(0.85))
            .ignoresSafeArea()
    }
}

struct MedicationListViewBackground: View{
    
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View{
        themeManager.currentTheme.background.ignoresSafeArea()
        
        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
            .fill(themeManager.currentTheme.waveDark.opacity(0.75))
            .ignoresSafeArea()
    }
}

struct SymptomListViewBackground: View{
    
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View{
        themeManager.currentTheme.background.ignoresSafeArea()
        
        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
            .fill(themeManager.currentTheme.waveDark.opacity(0.75))
            .ignoresSafeArea()
    }
}

struct ThemeEditorBackground: View{
    
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View{
        themeManager.currentTheme.background.ignoresSafeArea()

        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
            .fill(themeManager.currentTheme.waveDark.opacity(0.75))
            .ignoresSafeArea()
        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
            .fill(themeManager.currentTheme.waveLight.opacity(0.85))
            .ignoresSafeArea()
    }
}

struct AnalyticsBackground: View{
    
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View{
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
        
        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.8, isTop: false)
            .fill(themeManager.currentTheme.waveLight.opacity(0.85))
            .ignoresSafeArea()
    }
}


struct LogBackground: View{
    
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View{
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
        
        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.8, isTop: false)
            .fill(themeManager.currentTheme.waveLight.opacity(0.85))
            .ignoresSafeArea()
    }
}

struct TableBackground: View{
    
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View{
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
        
        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.8, isTop: false)
            .fill(themeManager.currentTheme.waveLight.opacity(0.85))
            .ignoresSafeArea()
    }
}

struct CreateAccountViewBackground: View{
    
    
    
    var body: some View{
        AppColors.background.ignoresSafeArea()

        // --- WAVES ---
        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.5, isTop: true)
            .fill(AppColors.waveDark.opacity(0.75))
            .ignoresSafeArea()

        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 1.0, isTop: true)
            .fill(AppColors.waveLight.opacity(0.85))
            .ignoresSafeArea()

        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.2, isTop: false)
            .fill(AppColors.waveDark.opacity(0.75))
            .ignoresSafeArea()

        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.7, isTop: false)
            .fill(AppColors.waveLight.opacity(0.85))
            .ignoresSafeArea()
    }
}

struct EmailConfirmedViewBackground: View{
    
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View{
        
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
    }
}

struct OnboardingImportBackground: View{
    
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View{
        themeManager.currentTheme.background.ignoresSafeArea()
        
        // Waves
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
    }
}

struct OnboardingMedicationsBackground: View{
    
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View{
        themeManager.currentTheme.background.ignoresSafeArea()
        
        // Waves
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
    }
}

struct OnboardingThemeBackground: View{
     var selectedTheme: AppTheme
    
    var body: some View{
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
    }
}

struct OnboardingSymptomsBackground: View{
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View{
        
        themeManager.currentTheme.background.ignoresSafeArea()
        
        // --- WAVES ---
        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.2, isTop: true)
            .fill(themeManager.currentTheme.waveDark.opacity(0.75))
            .ignoresSafeArea()
        
        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.7, isTop: true)
            .fill(themeManager.currentTheme.waveLight.opacity(0.85))
            .ignoresSafeArea()
        
        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.5, isTop: false)
            .fill(themeManager.currentTheme.waveDark.opacity(0.75))
            .ignoresSafeArea()
        
        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.1, isTop: false)
            .fill(themeManager.currentTheme.waveLight.opacity(0.85))
            .ignoresSafeArea()
    }
}

struct LandingPageBackground: View{
    var body: some View{
        AppColors.background.ignoresSafeArea()
            .ignoresSafeArea()
        
        // --- TOP WAVES ---
        SmoothWave(amplitude: 0.04, baseline: 0.22, phase: 0.0, isTop: true)
            .fill(Color(red: 0.20, green: 0.32, blue: 0.20).opacity(0.75))
        
        SmoothWave(amplitude: 0.05, baseline: 0.17, phase: 0.5, isTop: true)
            .fill(Color(red: 0.30, green: 0.44, blue: 0.28).opacity(0.80))
        
        SmoothWave(amplitude: 0.035, baseline: 0.11, phase: 1.0, isTop: true)
            .fill(Color(red: 0.42, green: 0.56, blue: 0.38).opacity(0.85))
        
        // --- BOTTOM WAVES ---
        SmoothWave(amplitude: 0.04, baseline: 0.22, phase: 0.5, isTop: false)
            .fill(Color(red: 0.20, green: 0.32, blue: 0.20).opacity(0.75))
        
        SmoothWave(amplitude: 0.05, baseline: 0.17, phase: 0.0, isTop: false)
            .fill(Color(red: 0.30, green: 0.44, blue: 0.28).opacity(0.80))
        
        SmoothWave(amplitude: 0.035, baseline: 0.11, phase: 0.75, isTop: false)
            .fill(Color(red: 0.42, green: 0.56, blue: 0.38).opacity(0.85))
    }
}

struct LoginBackground: View{
    
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        themeManager.currentTheme.background.ignoresSafeArea()

        // --- WAVES ---
        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.3, isTop: true)
            .fill(themeManager.currentTheme.waveDark.opacity(0.75))
            .ignoresSafeArea()

        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.8, isTop: true)
            .fill(themeManager.currentTheme.waveLight.opacity(0.85))
            .ignoresSafeArea()

        SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.6, isTop: false)
            .fill(themeManager.currentTheme.waveDark.opacity(0.75))
            .ignoresSafeArea()

        SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.1, isTop: false)
            .fill(themeManager.currentTheme.waveLight.opacity(0.85))
            .ignoresSafeArea()
    }
}



