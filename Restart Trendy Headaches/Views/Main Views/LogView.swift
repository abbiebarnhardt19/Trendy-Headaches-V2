//
//  LogView.swift
//  Restart Trendy Headaches
//

import SwiftUI

struct LogView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ZStack {
            LogBackground()
            
            // --- CONTENT ---
            VStack(spacing: 20) {
                Spacer()
                
                AppTitleText(text: "Log View!")
                
                Spacer()
            }
        }
    }
}

#Preview {
    let themeManager = ThemeManager()
    themeManager.setTheme(.pink)  // Change to test different themes
    
    return LogView()
        .environmentObject(themeManager)
        .environmentObject(AppState())
}
