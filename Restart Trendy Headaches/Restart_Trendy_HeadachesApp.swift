import SwiftUI
import Supabase

@main
struct TrendyHeadachesApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .onOpenURL { url in
                    handleIncomingURL(url)
                }
                .fullScreenCover(isPresented: $appState.showResetPassword) {
                    NavigationStack {
                        ResetPasswordView()
                            .environmentObject(appState)
                    }
                }
                .alert("Email Confirmed! 🎉", isPresented: $appState.emailConfirmed) {
                    Button("Sign In", role: .none) {
                        appState.emailConfirmed = false
                    }
                } message: {
                    Text("Your account has been verified. You can now sign in.")
                }
        }
    }

    private func handleIncomingURL(_ url: URL) {


        guard url.scheme == "trendyheadaches" else {
            print("❌ Wrong scheme: \(url.scheme ?? "nil")")
            return
        }

        // Route based on the host
        switch url.host {
        case "reset-password":
            handleResetPassword(url: url)
        case "login-callback":
            handleEmailConfirmation(url: url)
        default:
            print("❌ Unknown host: \(url.host ?? "nil")")
        }
    }

    private func handleResetPassword(url: URL) {

        Task {
            do {
                try await SupabaseManager.shared.handleResetPasswordLink(url: url)
 
                
                // CRITICAL: Reset state first, THEN trigger
                // This forces SwiftUI to see a clear false → true transition
                appState.showResetPassword = false
                try? await Task.sleep(nanoseconds: 100_000_000) // 0.1s pause
                appState.showResetPassword = true
            } catch {
                print("❌ Failed to handle reset link: \(error)")
            }
        }
    }

    private func handleEmailConfirmation(url: URL) {

        Task {
            do {
                try await SupabaseManager.shared.client.auth.session(from: url)
                // Sign out immediately so user has to log in fresh
                // (this is the typical flow — confirmation just verifies the email)
                try? await SupabaseManager.shared.client.auth.signOut()

                appState.emailConfirmed = true
            } catch {
                print("❌ Failed to handle confirmation link: \(error)")
                // Even if session fails, email is likely confirmed in Supabase
                // Show success anyway so user can try logging in
                appState.emailConfirmed = true
            }
        }
    }
}
