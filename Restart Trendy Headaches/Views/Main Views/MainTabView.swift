//
//  MainTabView.swift
//  Restart Trendy Headaches
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
    @State private var selectedTab: Tab = .log
    
    enum Tab {
        case log, table, analytics, profile
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            
            LogView()
                .tabItem {
                    Label("Log", systemImage: "square.and.pencil")
                }
                .tag(Tab.log)
            
            TableView()
                .tabItem {
                    Label("Table", systemImage: "tablecells")
                }
                .tag(Tab.table)
            
            AnalyticsView()
                .tabItem {
                    Label("Analytics", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(Tab.analytics)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
                .tag(Tab.profile)
        }
        .tint(themeManager.currentTheme.waveLight)
        .onAppear {
            TabBarAppearance.apply(theme: themeManager.currentTheme)
        }
        .onChange(of: themeManager.currentTheme) { _, newTheme in
            TabBarAppearance.apply(theme: newTheme)
        }
    }
}

// MARK: - Preview
#Preview {
    let themeManager = ThemeManager()
    let appState = AppState()
    
    appState.isLoggedIn = true
    themeManager.setTheme(.pink)
    
    return MainTabView()
        .environmentObject(themeManager)
        .environmentObject(appState)
}
