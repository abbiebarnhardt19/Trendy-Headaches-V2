//
//  Onboarding Functions.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI
import Foundation
import Supabase

struct OnboardingFunctions {
    
    enum Result {
        case success
        case failure(String)
    }
    
    // Check if user has completed onboarding (has a theme set)
    @MainActor
    static func checkOnboardingStatus() async -> Bool {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                return false
            }
            
            let response: [UserRecord] = try await SupabaseManager.shared.client
                .from("Users")
                .select("theme")
                .eq("user_id", value: userId)
                .execute()
                .value
            
            if let theme = response.first?.theme, !theme.isEmpty {

                return true
            }
            return false
        } catch {
            print("❌ Failed to check onboarding: \(error)")
            return false
        }
    }
    
    // Save theme to Users table (insert or update)
    @MainActor
    static func saveTheme(_ theme: AppTheme) async -> Result {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                return .failure("Not logged in")
            }
            
            try await SupabaseManager.shared.client
                .from("Users")
                .upsert([
                    "user_id": userId.uuidString,
                    "theme": theme.rawValue
                ])
                .execute()
            

            return .success
        } catch {
            print("❌ Failed to save theme: \(error)")
            return .failure(error.localizedDescription)
        }
    }
    
    // Save symptoms to Symptoms table
    @MainActor
    static func saveSymptoms(_ symptoms: [String]) async -> Result {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                return .failure("Not logged in")
            }
            
            guard !symptoms.isEmpty else {

                return .success
            }
            
            // Format today as YYYY-MM-DD for the date column
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let today = formatter.string(from: Date())
            
            let records: [[String: String]] = symptoms.map { symptomName in
                [
                    "user_id": userId.uuidString,
                    "symptom_name": symptomName,
                    "start_date": today
                ]
            }
            
            try await SupabaseManager.shared.client
                .from("Symptoms")
                .insert(records)
                .execute()
            

            return .success
        } catch {
            print("❌ Failed to save symptoms: \(error)")
            return .failure(error.localizedDescription)
        }
    }
}
