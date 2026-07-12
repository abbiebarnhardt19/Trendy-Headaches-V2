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
            TableBackground()
            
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
