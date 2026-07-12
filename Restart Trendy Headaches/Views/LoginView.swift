import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState  // NEW
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var navigateToLog: Bool = false
    @State private var navigationPath = NavigationPath()
    
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        ZStack {
            LoginBackground()

            // --- FORM ---
            VStack(spacing: 20) {
                Spacer()

                AppTitleText(text: "Welcome Back")

                StyledField(label: "Email", text: $email, prompt: "", isSecure: false, horizontalPadding: 36)
                    .keyboardType(.emailAddress)

                VStack(spacing: 4) {
                    StyledField(label: "Password", text: $password, prompt: "", isSecure: true, horizontalPadding: 36)
                    
                    // Forgot Password Link
                    HStack {
                        Spacer()
                        AppNavigationLink(text: "Forgot Password?") {
                            ForgotPasswordView()
                        }
                    }
                    .padding(.horizontal, 36)
                }

                if let errorMessage = errorMessage {
                    AppErrorText(text: errorMessage)
                }

                StyledLoadingButton(title: "Log In", isLoading: isLoading, isDisabled: email.isEmpty || password.isEmpty)
                    { Task { await submitLogin() }}

                Spacer()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .contentShape(Rectangle())
        .onTapGesture { dismissKeyboard()}
    }

    // MARK: - View Helper
    private func submitLogin() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        let result = await LoginFunctions.handleLogin(email: email, password: password)

        switch result {
        case .success:
            // View layer flips the AppState flag
            
            if let savedTheme = await OnboardingFunctions.loadUserTheme() {
                themeManager.setTheme(savedTheme)
            }
            
            appState.isLoggedIn = true
        case .failure(let message):
            errorMessage = message
        }
    }
}

#Preview {
    NavigationStack {
        LoginView()
            .environmentObject(AppState())
            .environmentObject(ThemeManager())
    }
}
