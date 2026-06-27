//
//  Create Account Functions.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

// MARK: - Create Account Functions
// Handles all business logic for account creation:
// validation, Supabase calls, and error message formatting.
struct CreateAccountFunctions {

    // MARK: - Result Type
    // Tells the view what happened so it can update UI accordingly
    enum SignUpResult {
        case success
        case failure(String)  // carries the error message
    }

    // MARK: - Validation
    static func validate(email: String, password: String, confirmPassword: String) -> String? {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard cleanEmail.contains("@"), cleanEmail.contains(".") else {
            return "Please enter a valid email address."
        }

        guard password.count >= 6 else {
            return "Password must be at least 6 characters."
        }

        guard password == confirmPassword else {
            return "Passwords do not match."
        }

        return nil  // nil = no error
    }

    // MARK: - Signup Handler
    @MainActor
    static func handleSignUp(email: String, password: String, confirmPassword: String) async -> SignUpResult {
        // Run validation first
        if let validationError = validate(email: email, password: password, confirmPassword: confirmPassword) {
            return .failure(validationError)
        }

        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            let success = try await SupabaseManager.shared.signUp(
                email: cleanEmail,
                password: password
            )
            if success {
                return .success
            } else {
                return .failure("Sign up failed. Please try again.")
            }
        } catch {
            return .failure(parseError(error))
        }
    }

    // MARK: - Error Parsing
    // Translates raw Supabase errors into friendly user-facing messages
    private static func parseError(_ error: Error) -> String {
        let msg = error.localizedDescription.lowercased()

        if msg.contains("already registered") || msg.contains("already exists") || msg.contains("user already") {
            return "An account with this email already exists. Try signing in instead."
        } else if msg.contains("invalid") && msg.contains("email") {
            return "Please enter a valid email address."
        } else if msg.contains("password") {
            return "Password is too weak. Try a longer one."
        } else if msg.contains("network") || msg.contains("connection") {
            return "Network error. Check your connection and try again."
        } else {
            return "Sign up failed: \(error.localizedDescription)"
        }
    }
}
