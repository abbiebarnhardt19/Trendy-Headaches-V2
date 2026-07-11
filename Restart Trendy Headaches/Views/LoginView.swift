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

            // --- FORM ---
            VStack(spacing: 20) {
                Spacer()

                AppTitleText(text: "Welcome\nBack")

                StyledField(label: "Email", text: $email, prompt: "", isSecure: false)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)

                VStack(spacing: 4) {
                    StyledField(label: "Password", text: $password, prompt: "", isSecure: true)
                    
                    // Forgot Password Link
                    HStack {
                        Spacer()
                        NavigationLink(destination: ForgotPasswordView()) { // Replace with ForgotPasswordView()
                            Text("Forgot Password?")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(AppColors.cream.opacity(0.80))
                                .underline()
                        }
                        .buttonStyle(.plain) 
                    }
                    .padding(.horizontal, 36)
                    .padding(.top, 10)
                }

                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 13))
                        .foregroundColor(AppColors.errorRed)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 36)
                }

                StyledLoadingButton(
                    title: "Log In",
                    isLoading: isLoading,
                    isDisabled: email.isEmpty || password.isEmpty
                ) {
                    Task { await submitLogin() }
                }
                .padding(.top, 16)

                Spacer()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .contentShape(Rectangle())      // 👈 ADD THIS
        .onTapGesture {                  // 👈 ADD THIS
            hideKeyboard()
        }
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
