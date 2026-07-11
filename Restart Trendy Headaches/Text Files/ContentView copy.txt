import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        Group {
            if appState.isLoggedIn {
                // User finished onboarding OR logged in → show main app
                NavigationStack {
                    MainTabView()
                }
            } else if appState.showPostConfirmationOnboarding {
                NavigationStack {
                    EmailConfirmedView()
                }
            } else if appState.showResetPassword {
                NavigationStack {
                    ResetPasswordView()
                }
            } else {
                NavigationStack{
                    LandingPageView()
                }
            }
        }
        .task {
            if await SupabaseManager.shared.hasActiveSession() {
                if let savedTheme = await OnboardingFunctions.loadUserTheme() {
                    themeManager.setTheme(savedTheme)
                }
                appState.isLoggedIn = true
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .environmentObject(ThemeManager())
}
