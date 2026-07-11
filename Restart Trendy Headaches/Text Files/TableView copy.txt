//
//  TableView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//


import SwiftUI

struct TableView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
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
            
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.8, isTop: false)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            
            // --- CONTENT ---
            VStack(spacing: 20) {
                Spacer()
                
                AppTitleText(text: "Table View!")
                
                Spacer()
            }
        }
    }
}

#Preview {
    let themeManager = ThemeManager()
    themeManager.setTheme(.pink)  // Change to test different themes
    
    return TableView()
        .environmentObject(themeManager)
        .environmentObject(AppState())
}
