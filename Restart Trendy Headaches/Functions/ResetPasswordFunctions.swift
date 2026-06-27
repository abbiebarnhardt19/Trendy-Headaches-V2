//
//  ResetPasswordFunctions.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

struct ResetPasswordFunctions {

    enum UpdateResult {
        case success
        case failure(String)
    }

    @MainActor
    static func updatePassword(newPassword: String, confirmPassword: String) async -> UpdateResult {
        // Validation
        guard newPassword.count >= 6 else {
            return .failure("Password must be at least 6 characters.")
        }

        guard newPassword == confirmPassword else {
            return .failure("Passwords do not match.")
        }

        do {
            try await SupabaseManager.shared.updatePassword(newPassword: newPassword)
            return .success
        } catch {
            return .failure("Could not update password: \(error.localizedDescription)")
        }
    }
}
