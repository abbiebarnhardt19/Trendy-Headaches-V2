//
//  Onboarding Functions.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI
import Foundation
import Supabase

// MARK: - Fetch User's Symptoms with IDs
struct SymptomRecord: Decodable, Identifiable {
    let symptom_id: Int
    let symptom_name: String
    var id: Int { symptom_id }
}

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
    // Add these to your existing OnboardingFunctions struct



        

    @MainActor
    static func fetchUserSymptoms() async -> [SymptomRecord] {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                print("❌ fetchUserSymptoms: No authenticated user")
                return []
            }
            
            print("🔍 fetchUserSymptoms: Looking up active symptoms for user \(userId.uuidString)")
            
            let symptoms: [SymptomRecord] = try await SupabaseManager.shared.client
                .from("Symptoms")
                .select("symptom_id, symptom_name")
                .eq("user_id", value: userId)
                .is("end_date", value: nil)   // 👈 Only symptoms without an end_date
                .execute()
                .value
            
            print("✅ fetchUserSymptoms: Found \(symptoms.count) active symptom(s)")
            for s in symptoms {
                print("   - \(s.symptom_name) [\(s.symptom_id)]")
            }
            
            return symptoms
        } catch {
            print("❌ fetchUserSymptoms failed: \(error)")
            print("   Full error: \(String(describing: error))")
            return []
        }
    }
        
        // Fetch existing logs for a symptom (used for deduplication)
        @MainActor
        static func fetchExistingLogs(symptomId: Int) async -> Set<String> {
            struct LogRow: Decodable {
                let date: String
                let severity: Int
            }
            
            do {
                let logs: [LogRow] = try await SupabaseManager.shared.client
                    .from("Logs")
                    .select("date, severity")
                    .eq("symptom_id", value: symptomId)
                    .execute()
                    .value
                
                // Return a set of "date|severity" strings for quick dedupe lookup
                return Set(logs.map { "\($0.date)|\($0.severity)" })
            } catch {
                print("❌ Failed to fetch existing logs: \(error)")
                return []
            }
        }
        
        // Save logs, skipping duplicates
    @MainActor
    static func saveLogs(
        symptomId: Int,                     // Int not String
        logs: [ParsedLog]
    ) async -> (inserted: Int, skipped: Int, error: String?) {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                return (0, 0, "Not logged in")
            }
            
            let existing = await fetchExistingLogs(symptomId: symptomId)
            
            // Note: mixing types requires [String: AnyJSON] instead of [String: String]
            // Simpler approach: build individual insert dictionaries
            var toInsert: [[String: String]] = []
            var skipped = 0
            
            for log in logs {
                let dateStr = LogFileParser.isoDateString(from: log.date)
                let key = "\(dateStr)|\(log.severity)"
                
                if existing.contains(key) {
                    skipped += 1
                    continue
                }
                
                toInsert.append([
                    "user_id": userId.uuidString,
                    "symptom_id": String(symptomId),     // Convert Int to String for JSON
                    "date": dateStr,
                    "severity": String(log.severity)
                ])
            }
            
            guard !toInsert.isEmpty else {
                return (0, skipped, nil)
            }
            
            try await SupabaseManager.shared.client
                .from("Logs")
                .insert(toInsert)
                .execute()
            
            return (toInsert.count, skipped, nil)
        } catch {
            return (0, 0, error.localizedDescription)
        }
    }
    
    @MainActor
    static func loadUserTheme() async -> AppTheme? {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                return nil
            }
            
            struct ThemeRow: Decodable {
                let theme: String?
            }
            
            let rows: [ThemeRow] = try await SupabaseManager.shared.client
                .from("Users")
                .select("theme")
                .eq("id", value: userId.uuidString)
                .execute()
                .value
            
            guard let themeString = rows.first?.theme,
                  let theme = AppTheme(rawValue: themeString) else {
                return nil
            }
            
            print("✅ Loaded user theme: \(themeString)")
            return theme
        } catch {
            print("❌ Failed to load user theme: \(error)")
            return nil
        }
    }
    
    // MARK: - Soft-Delete Symptom (sets end_date instead of removing)
    @MainActor
    static func endSymptom(symptomId: Int) async -> Result {
        do {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            let today = formatter.string(from: Date())
            
            try await SupabaseManager.shared.client
                .from("Symptoms")
                .update(["end_date": today])
                .eq("symptom_id", value: String(symptomId))   // 👈 Int → String for PostgrestFilterValue
                .execute()
            
            print("✅ Ended symptom \(symptomId) on \(today)")
            return .success
        } catch {
            print("❌ Failed to end symptom: \(error)")
            return .failure(error.localizedDescription)
        }
    }
}
