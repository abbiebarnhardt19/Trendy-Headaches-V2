//
//  AnalyticsView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//


import SwiftUI

struct AnalyticsView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ZStack {
            AnalyticsBackground()
            
            // --- CONTENT ---
            VStack(spacing: 20) {
                Spacer()
                
                AppTitleText(text: "Analytics View!")
                
                Spacer()
            }
        }
    }
}

#Preview {
    let themeManager = ThemeManager()
    themeManager.setTheme(.pink)  // Change to test different themes
    
    return AnalyticsView()
        .environmentObject(themeManager)
        .environmentObject(AppState())
}
