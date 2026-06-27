//
//  Login Functions.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

struct LoginFunctions {
    
    enum LoginResult {
        case success
        case failure(String)
    }

    @MainActor
    static func handleLogin(email: String, password: String) async -> LoginResult {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Basic validation
        if cleanEmail.isEmpty || password.isEmpty {
            return .failure("Please enter both email and password.")
        }

        do {
            let success = try await SupabaseManager.shared.login(
                email: cleanEmail,
                password: password
            )
            if success {
                
                return .success
            } else {
                return .failure("Login failed. Please try again.")
            }
        } catch {
            return .failure(parseError(error))
        }
    }

    private static func parseError(_ error: Error) -> String {
        let msg = error.localizedDescription.lowercased()
        if msg.contains("invalid") || msg.contains("credentials") {
            return "Invalid email or password."
        } else if msg.contains("confirm") || msg.contains("not confirmed") {
            return "Please check your email and confirm your account first."
        } else if msg.contains("network") || msg.contains("connection") {
            return "Network error. Check your connection and try again."
        } else {
            return "Login failed: \(error.localizedDescription)"
        }
    }
}
