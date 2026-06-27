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
        print("✅ SupabaseManager initialized")
    }

    // MARK: - Authentication

    /// Sign in an existing user with email + password.
    func login(email: String, password: String) async throws -> Bool {
        let session = try await client.auth.signIn(
            email: email,
            password: password
        )
        print("✅ Logged in as: \(session.user.email ?? "unknown")")
        return true
    }

    /// Create a new account with email + password.
    /// Throws if the email is already registered.
    func signUp(email: String, password: String) async throws -> Bool {
        let response = try await client.auth.signUp(
            email: email,
            password: password
        )
        
        // Supabase returns a user with empty identities array
        // when the email already exists (anti-enumeration behavior)
        if response.user.identities?.isEmpty == true {
            throw NSError(
                domain: "SupabaseManager",
                code: 409,
                userInfo: [NSLocalizedDescriptionKey: "An account with this email already exists. Try signing in instead."]
            )
        }
        
        print("✅ Signed up: \(response.user.email ?? "unknown")")
        return true
    }

    /// Send a password reset email. User resets via the Supabase-hosted page.
    func sendPasswordReset(email: String) async throws {
        try await client.auth.resetPasswordForEmail(email)
        print("📧 Password reset email sent to: \(email)")
    }

    /// Sign out the currently logged-in user.
    func signOut() async throws {
        try await client.auth.signOut()
        print("👋 Signed out")
    }

    /// Returns the current user, if signed in.
    var currentUser: User? {
        return client.auth.currentUser
    }

    /// Returns true if a user is currently signed in.
    var isSignedIn: Bool {
        return client.auth.currentUser != nil
    }
}
