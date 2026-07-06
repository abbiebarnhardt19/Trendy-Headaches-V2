import Foundation
import Supabase

/// Singleton manager for all Supabase interactions.
/// Reads credentials from .env via EnvLoader.
final class SupabaseManager {
    static let shared = SupabaseManager()

    let client: SupabaseClient

    private init() {
        // 🔐 Pull secrets from .env instead of hardcoding
        let urlString = EnvLoader.shared.require("SUPABASE_URL")
        let key = EnvLoader.shared.require("SUPABASE_ANON_KEY")
        
        guard let url = URL(string: urlString) else {
            fatalError("❌ Invalid SUPABASE_URL in .env file: \(urlString)")
        }
        
        self.client = SupabaseClient(supabaseURL: url, supabaseKey: key)

    }

    // MARK: - Authentication

    /// Sign in an existing user with email + password.
    func login(email: String, password: String) async throws -> Bool {
        let session = try await client.auth.signIn(
            email: email,
            password: password
        )

        return true
    }

    /// Create a new account with email + password.
    /// Throws if the email is already registered.
    func signUp(email: String, password: String) async throws -> Bool {
        let redirectURL = URL(string: "trendyheadaches://login-callback")!

        let response = try await client.auth.signUp(
            email: email,
            password: password,
            redirectTo: redirectURL
        )

        return response.user != nil
    }

    /// Send a password reset email. User resets via the Supabase-hosted page.
    func sendPasswordReset(email: String) async throws {
        try await client.auth.resetPasswordForEmail(email)

    }

    /// Sign out the currently logged-in user.
    func signOut() async throws {
        try await client.auth.signOut()

    }

    /// Returns the current user, if signed in.
    var currentUser: User? {
        return client.auth.currentUser
    }

    /// Returns true if a user is currently signed in.
    var isSignedIn: Bool {
        return client.auth.currentUser != nil
    }
    
    // Add this method inside your SupabaseManager class
    func resetPassword(email: String) async throws {
        try await client.auth.resetPasswordForEmail(
            email,
            redirectTo: URL(string: "trendyheadaches://reset-password")
            // Replace "trendyheadaches" with your app's URL scheme
        )
    }
    
    func handleResetPasswordLink(url: URL) async throws {
        try await client.auth.session(from: url)
        // User is now temporarily authenticated and can update their password
    }
    
    func updatePassword(newPassword: String) async throws {
        try await client.auth.update(user: UserAttributes(password: newPassword))
    }
    
    /// Handles email confirmation links using the PKCE flow (code exchange)
    func handleEmailConfirmationLink(url: URL) async throws {

        
        // Extract the 'code' query parameter
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let code = components.queryItems?.first(where: { $0.name == "code" })?.value else {
            throw NSError(
                domain: "SupabaseManager",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "No code parameter found in URL"]
            )
        }
        
        
        // Exchange the code for a session
        try await client.auth.exchangeCodeForSession(authCode: code)
        
    }
    
    // In SupabaseManager.swift
    func hasActiveSession() async -> Bool {
        do {
            _ = try await client.auth.session
            return true
        } catch {
            return false
        }
    }
}
