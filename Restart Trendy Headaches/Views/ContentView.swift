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
                landingPage
            }
        }
        .task {
            // 👇 On app launch, if user has an active session, load their theme
            if await SupabaseManager.shared.hasActiveSession() {
                if let savedTheme = await OnboardingFunctions.loadUserTheme() {
                    themeManager.setTheme(savedTheme)
                }
                appState.isLoggedIn = true
            }
        }
    }
    
    // MARK: - Landing Page
    private var landingPage: some View {
        NavigationStack {
            GeometryReader { geo in
                ZStack {
                    Color(red: 0.05, green: 0.13, blue: 0.06)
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
                    
                    // --- CENTER CONTENT ---
                    VStack(spacing: 18) {
                        Spacer()
                        
                        AppTitleText(text: "Trendy\nHeadaches")
                        
                        StyledNavigationButton(
                            title: "Sign In",
                            destination: LoginView()
                        )
                        
                        StyledNavigationButton(
                            title: "Sign Up",
                            destination: CreateAccountView()
                        )
                        
                        Spacer()
                    }
                }
            }
            .ignoresSafeArea()
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
        .environmentObject(ThemeManager())
}
