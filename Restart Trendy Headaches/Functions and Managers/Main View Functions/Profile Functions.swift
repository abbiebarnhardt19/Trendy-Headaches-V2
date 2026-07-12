//
//  Profile Functions.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/12/26.
//

import SwiftUI
import Supabase

struct ProfileFunctions {
    
    // MARK: - Result Types
    enum ActionResult {
        case success
        case failure(String)
    }
    
    struct ProfileData {
        let symptoms: [SymptomRecord]
        let medications: [MedicationRecord]
    }
    
    // MARK: - Load Profile Data
    /// Fetches the current user's symptoms and medications in parallel.
    @MainActor
    static func loadProfileData() async -> ProfileData {
        async let fetchedSymptoms = OnboardingFunctions.fetchUserSymptoms()
        async let fetchedMedications = MedicationFunctions.fetchMedications()
        
        let symptoms = await fetchedSymptoms
        let medications = await fetchedMedications
        
        print("📊 Profile loaded: \(symptoms.count) symptoms, \(medications.count) medications")
        return ProfileData(symptoms: symptoms, medications: medications)
    }
    
    // MARK: - Log Out
    /// Signs the current user out of Supabase.
    @MainActor
    static func performLogout() async -> ActionResult {
        do {
            try await SupabaseManager.shared.signOut()
            print("✅ Signed out")
            return .success
        } catch {
            print("❌ Sign out failed: \(error)")
            return .failure("Sign out failed: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Delete Account
    /// Deletes all user data (symptoms, medications, user record) and signs out.
    /// Note: Full auth user deletion requires a Supabase Edge Function with service role key.
    @MainActor
    static func performDeleteAccount() async -> ActionResult {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                return .failure("Not logged in.")
            }
            
            // Delete symptoms
            try await SupabaseManager.shared.client
                .from("Symptoms")
                .delete()
                .eq("user_id", value: userId.uuidString)
                .execute()
            
            // Delete medications
            try await SupabaseManager.shared.client
                .from("Medications")
                .delete()
                .eq("user_id", value: userId.uuidString)
                .execute()
            
            // Delete user record
            try await SupabaseManager.shared.client
                .from("Users")
                .delete()
                .eq("user_id", value: userId.uuidString)
                .execute()
            
            // Sign out (auth user itself needs an Edge Function to fully delete)
            try await SupabaseManager.shared.signOut()
            
            print("✅ Account data deleted and signed out")
            return .success
        } catch {
            print("❌ Delete failed: \(error)")
            return .failure("Delete failed: \(error.localizedDescription)")
        }
    }
}
