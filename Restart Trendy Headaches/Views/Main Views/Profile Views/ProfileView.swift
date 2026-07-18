//
//  ProfileView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/10/26.
//

import SwiftUI
internal import Auth
import Supabase

struct ProfileView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
    // Halo menu state
    @State private var isHaloExpanded: Bool = false
    
    // Action states
    @State private var showLogoutConfirmation: Bool = false
    @State private var showDeleteConfirmation: Bool = false
    @State private var showDataPolicy: Bool = false
    @State private var isLoggingOut: Bool = false
    @State private var isDeleting: Bool = false
    
    // Section navigation
    @State private var showThemeEditor: Bool = false
    @State private var showSymptomsEditor: Bool = false
    @State private var showMedicationsEditor: Bool = false
    @State private var showImportLogs: Bool = false
    
    // Data
    @State private var symptoms: [SymptomRecord] = []
    @State private var medications: [MedicationRecord] = []
    @State private var isLoadingData: Bool = true
    @State private var errorMessage: String? = nil
    
    var previewSymptoms: [SymptomRecord]? = nil
    var previewMedications: [MedicationRecord]? = nil
    
    var body: some View {
        ZStack {
            ProfileBackground()

            VStack{
                Spacer().frame(height: 100)
                // --- MAIN CONTENT ---
                ScrollView {
                    VStack(spacing:15){
                        // Header
                        AppTitleText(text: "Profile", bottomPadding:0)
                        
                        // Theme Section
                        ProfileSectionCard(title: "Color Theme", icon: "paintpalette.fill",
                                           action: { showThemeEditor = true })
                        { CurrentThemePreview()}
                        
                        // Symptoms Section
                        ProfileSectionCard(title: "Symptoms", icon: "waveform.path.ecg",
                                           count: symptoms.count, action: { showSymptomsEditor = true } )
                        {ProfileSummaryText(symptoms.isEmpty ? "No symptoms tracked"
                                            : symptoms.prefix(3).map { $0.symptom_name }.joined(separator: ", ")
                                            + (symptoms.count > 3 ? "…" : "")) }
                        
                        //meds section
                        ProfileSectionCard(title: "Medications", icon: "pills.fill",
                                           count: medications.count, action: { showMedicationsEditor = true } )
                        {ProfileSummaryText(medications.isEmpty ? "No medications tracked"
                                            : medications.prefix(3).map { $0.medication_name }.joined(separator: ", ")
                                            + (medications.count > 3 ? "…" : ""))}
                        
                        // Import Logs Section
                        ProfileSectionCard(title: "Import Logs", icon: "square.and.arrow.down.fill",
                                           count: nil, action: { showImportLogs = true })
                        {ProfileSummaryText("Upload historical symptom data from a file")}
                        
                        
                        if let errorMessage = errorMessage {
                            AppErrorText(text:errorMessage)
                        }
                        
                        Spacer(minLength: 120) // Space for floating button
                    }
                    .padding(.horizontal, 20)
                }
            }
            
            // --- FLOATING HALO BUTTON ---
            ProfileHaloMenu(
                isDisabled: isLoggingOut || isDeleting,
                onLogOut: { showLogoutConfirmation = true },
                onDeleteAccount: { showDeleteConfirmation = true },
                onViewPolicy: { showDataPolicy = true }
            )
        }
            
        .task {
            await loadProfileData()
        }
        .sheet(isPresented: $showDataPolicy) {
            DataPolicyView()
        }
        .sheet(isPresented: $showImportLogs) {
            LogImportSheet()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showThemeEditor) {
            ThemeEditorSheet()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showSymptomsEditor, onDismiss: {
            Task { await loadProfileData() }
        }) {
            SymptomsEditorSheet()
                .environmentObject(themeManager)
        }
        .sheet(isPresented: $showMedicationsEditor, onDismiss: {
            Task { await loadProfileData() }
        }) {
            MedicationsListSheet()
                .environmentObject(themeManager)
        }
        .destructiveConfirmation(isPresented: $showLogoutConfirmation,
                 title: "Are you sure you want to log out?", confirmLabel: "Log Out",
                 onConfirm: { Task { await performLogout() } })
        .destructiveConfirmation(isPresented: $showDeleteConfirmation, title: "Delete your account?",
                 message: "This permanently removes all your data and cannot be undone.",
                 confirmLabel: "Delete Account", onConfirm: { Task { await performDeleteAccount() } })
    }
    
    private func loadProfileData() async {
        isLoadingData = true
        defer { isLoadingData = false }
        
        if let previewSymptoms = previewSymptoms, let previewMedications = previewMedications {
            self.symptoms = previewSymptoms
            self.medications = previewMedications
            return
        }
        
        let data = await ProfileFunctions.loadProfileData()
        symptoms = data.symptoms
        medications = data.medications
    }

    // MARK: - Actions
    private func performLogout() async {
        isLoggingOut = true
        defer { isLoggingOut = false }
        
        let result = await ProfileFunctions.performLogout()
        switch result {
        case .success:
            appState.isLoggedIn = false
        case .failure(let message):
            errorMessage = message
        }
    }

    private func performDeleteAccount() async {
        isDeleting = true
        defer { isDeleting = false }
        
        let result = await ProfileFunctions.performDeleteAccount()
        switch result {
        case .success:
            appState.isLoggedIn = false
        case .failure(let message):
            errorMessage = message
        }
    }
}

#Preview {
    let themeManager = ThemeManager()
    themeManager.setTheme(.pink)
    
    return ProfileView()
        .environmentObject(themeManager)
        .environmentObject(AppState())
}

#Preview("Populated Profile") {
    ProfileView(
        previewSymptoms: [
            SymptomRecord(symptom_id: 1, symptom_name: "Migraine"),
            SymptomRecord(symptom_id: 2, symptom_name: "Nausea"),
            SymptomRecord(symptom_id: 3, symptom_name: "Fatigue")
        ],
        previewMedications:[ MedicationRecord(medication_id: 1, user_id: nil, medication_name: "Ibuprofen", dosage_number: 400,  dosage_unit: "mg",  medication_type: "emergency",  max_frequency: 3, max_frequency_unit: "day", start_date: "2026-01-01", end_date: nil, symptom_id: nil ) ]
    )
    .environmentObject({
        let manager = ThemeManager()
        manager.setTheme(.pink)
        return manager
    }())
    .environmentObject(AppState())
}
