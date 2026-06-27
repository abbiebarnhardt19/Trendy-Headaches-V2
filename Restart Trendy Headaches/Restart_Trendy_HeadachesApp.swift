import SwiftUI

@main
struct TrendyHeadachesApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var themeManager = ThemeManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environmentObject(themeManager)
                .onOpenURL { url in
                    handleIncomingURL(url)
                }
        }
    }
    
    private func handleIncomingURL(_ url: URL) {

        
        guard url.scheme == "trendyheadaches" else { return }

        let urlString = url.absoluteString.lowercased()
        
        let isResetLink = urlString.contains("reset-password") || urlString.contains("type=recovery")
        
        let hasCode = urlString.contains("?code=") || urlString.contains("&code=")
        let isConfirmLink = urlString.contains("type=signup") || urlString.contains("confirm") || hasCode
        
        if isResetLink {

            Task {
                do {
                    try await SupabaseManager.shared.handleResetPasswordLink(url: url)
                    await MainActor.run {
                        appState.showResetPassword = true
                    }
                } catch {
                    print("❌ Failed to handle reset link: \(error)")
                }
            }
        } else if isConfirmLink || urlString.contains("access_token") {

            Task {
                do {
                    try await SupabaseManager.shared.handleEmailConfirmationLink(url: url)
                    try? await Task.sleep(nanoseconds: 300_000_000)
                    await MainActor.run {
                        appState.showPostConfirmationOnboarding = true
                    }
                } catch {
                    print("Failed to handle confirmation link: \(error)")
                }
            }
        }
    }
}
