//
//  Forgot Password Functions.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

struct ForgotPasswordFunctions {

    enum ResetResult {
        case success
        case failure(String)
    }

    // MARK: - Validation
    static func validate(email: String) -> String? {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanEmail.isEmpty else {
            return "Please enter your email address."
        }

        guard cleanEmail.contains("@"), cleanEmail.contains(".") else {
            return "Please enter a valid email address."
        }

        return nil
    }

    // MARK: - Reset Handler
    @MainActor
    static func handlePasswordReset(email: String) async -> ResetResult {
        if let validationError = validate(email: email) {
            return .failure(validationError)
        }

        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)

        do {
            try await SupabaseManager.shared.resetPassword(email: cleanEmail)
            return .success
        } catch {
            return .failure(parseError(error))
        }
    }

    // MARK: - Error Parsing
    private static func parseError(_ error: Error) -> String {
        let msg = error.localizedDescription.lowercased()

        if msg.contains("not found") || msg.contains("no user") {
            // Security best practice: don't reveal whether email exists
            return "If an account exists with this email, a reset link has been sent."
        } else if msg.contains("rate") || msg.contains("too many") {
            return "Too many requests. Please wait a moment and try again."
        } else if msg.contains("network") || msg.contains("connection") {
            return "Network error. Check your connection and try again."
        } else if msg.contains("invalid") && msg.contains("email") {
            return "Please enter a valid email address."
        } else {
            return "Could not send reset email: \(error.localizedDescription)"
        }
    }
}
