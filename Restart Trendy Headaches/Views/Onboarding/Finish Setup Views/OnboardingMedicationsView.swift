//
//  OnboardingMedView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/5/26.
//

import SwiftUI

struct OnboardingMedicationsView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
    @State private var navigateToImport: Bool = false
    
    // Preview injection
    var previewMedications: [MedicationRecord]? = nil
    
    @State private var medications: [MedicationRecord] = []
    @State private var isLoading: Bool = true
    @State private var isSaving: Bool = false
    @State private var errorMessage: String? = nil
    @State private var showingAddSheet: Bool = false
    
    var body: some View {
        ZStack {
            OnboardingMedicationsBackground()
            
            VStack(spacing: 0) {
                
                Spacer().frame(height: 90)
                
                AppTitleText(text: "Medications")

                
                if isLoading {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: AppColors.cream))
                    Spacer()
                    
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            // Info banner
                            AppInfoCard(icon: "pills.fill",  title: "Track Your Meds", description: "Add medications you take regularly (**preventative**) or as-needed (**emergency**). Setting a max frequency helps us alert you to overuse." )
                            
                            // Medication list
                            if medications.isEmpty {
                                    EmptyStateView(icon: "pills", heading: "No medications added yet", iconSize: 40)
                            }
                            
                            //view medications
                            else {
                                ForEach(medications) { med in
                                    MedicationRow(medication: med) {
                                        Task { await deleteMedication(med) }
                                    }
                                }
                            }
                            
                            // Add button
                            AppSecondaryActionButton(icon: "plus.circle.fill", title: "Add Medication", action: { showingAddSheet = true })
                        }
                        .padding(.horizontal, 32)
                        .padding(.bottom, 20)
                    }
                }
                
                VStack(spacing: 12) {
                    if let errorMessage = errorMessage { AppErrorText(text:errorMessage)}
                    
                    StyledLoadingButton( title: medications.isEmpty ? "Skip" : "Next",  isLoading: isSaving, isDisabled: false )
                        {navigateToImport = true }
                        
                        // ADD this NavigationLink somewhere inside the ZStack:
                        NavigationLink(destination: OnboardingImportView(), isActive: $navigateToImport, label: { EmptyView() })
                        .hidden()
                }
                .padding(.bottom, 30)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { dismissKeyboard() }
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showingAddSheet) {
            AddMedicationSheet { newMed in Task { await addMedication(newMed) }}
            .environmentObject(themeManager)
        }
        .task { await loadMedications() }
    }
    
    // MARK: - Data Functions
    private func loadMedications() async {
        isLoading = true
        
        if let previewMeds = previewMedications {
            medications = previewMeds
            isLoading = false
            return
        }
        
        medications = await MedicationFunctions.fetchMedications()
        isLoading = false
    }
    
    private func addMedication(_ input: NewMedicationDraft) async {
        let result = await MedicationFunctions.addMedication(name: input.name, dosageNumber: input.dosageNumber, dosageUnit: input.dosageUnit, type: input.type, maxFrequency: input.maxFrequency, maxFrequencyUnit: input.maxFrequencyUnit, startDate: input.startDate, endDate: input.endDate,  symptomId: input.symptomId)
        
        switch result {
        case .success:
            await loadMedications()
        case .failure(let msg):
            errorMessage = msg
        }
    }
    
    private func deleteMedication(_ med: MedicationRecord) async {
        guard let id = med.medication_id else { return }
        let result = await MedicationFunctions.deleteMedication(id: id)
        if case .success = result {
            await loadMedications()
        }
    }
    
    private func finishOnboarding() {
        appState.showPostConfirmationOnboarding = false
        appState.isLoggedIn = true
    }
}

// MARK: - Draft (used to pass data from Add Sheet back to parent)
struct NewMedicationDraft {
    let name: String
    let dosageNumber: Double
    let dosageUnit: String
    let type: MedicationType
    let maxFrequency: Int?
    let maxFrequencyUnit: FrequencyUnit?
    let startDate: Date
    let endDate: Date?
    let symptomId: Int64?   
}

// MARK: - Previews
#Preview("With Medications") {
    NavigationStack {
        OnboardingMedicationsView(previewMedications: [ MedicationRecord(medication_id: 1, user_id: nil, medication_name: "Ibuprofen", dosage_number: 400,  dosage_unit: "mg",  medication_type: "emergency",  max_frequency: 3, max_frequency_unit: "day", start_date: "2026-01-01", end_date: nil, symptom_id: nil ) ])
        .environmentObject(ThemeManager())
        .environmentObject(AppState())
    }
}

#Preview("Empty State") {
    NavigationStack {
        OnboardingMedicationsView(previewMedications: [])
            .environmentObject(ThemeManager())
            .environmentObject(AppState())
    }
}

