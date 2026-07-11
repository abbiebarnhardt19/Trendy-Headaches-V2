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
            themeManager.currentTheme.background.ignoresSafeArea()
            
            // Waves
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.3, isTop: false)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.6, isTop: false)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            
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
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(spacing: 10) {
                                    Image(systemName: "pills.fill")
                                        .font(.system(size: 18))
                                        .foregroundColor(AppColors.cream)
                                    
                                    Text("Track Your Meds")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(AppColors.cream)
                                }
                                
                                Text("Add medications you take regularly (**preventative**) or as-needed (**emergency**). Setting a max frequency helps us alert you to overuse.")
                                    .font(.system(size: 13))
                                    .foregroundColor(AppColors.cream.opacity(0.85))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.06))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(AppColors.cream.opacity(0.15), lineWidth: 1)
                                    )
                            )
                            
                            // Medication list
                            if medications.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "pills")
                                        .font(.system(size: 40, weight: .thin))
                                        .foregroundColor(AppColors.cream.opacity(0.3))
                                    
                                    Text("No medications added yet")
                                        .font(.system(size: 14))
                                        .foregroundColor(AppColors.cream.opacity(0.6))
                                }

                                .padding(.vertical, 30)
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color.white.opacity(0.06))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(AppColors.cream.opacity(0.15), lineWidth: 1)
                                        )
                                    )
                            } else {
                                ForEach(medications) { med in
                                    MedicationRow(medication: med) {
                                        Task { await deleteMedication(med) }
                                    }
                                }
                            }
                            
                            // Add button
                            Button(action: { showingAddSheet = true }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 16))
                                    Text("Add Medication")
                                        .font(.system(size: 15, weight: .semibold))
                                }
                                .foregroundColor(AppColors.cream)
                                .padding(.vertical, 14)
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(Color.white.opacity(0.06))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14)
                                                .stroke(AppColors.cream.opacity(0.15), lineWidth: 1)

                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 32)
                        .padding(.bottom, 20)
                    }
                }
                
                VStack(spacing: 12) {
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.system(size: 13))
                            .foregroundColor(AppColors.errorRed)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 36)
                    }
                    
                    StyledLoadingButton(
                            title: medications.isEmpty ? "Skip" : "Next",  
                            isLoading: isSaving,
                            isDisabled: false
                        ) {
                            navigateToImport = true                        }
                        
                        // ADD this NavigationLink somewhere inside the ZStack:
                        NavigationLink(
                            destination: OnboardingImportView(),
                            isActive: $navigateToImport,
                            label: { EmptyView() }
                        )
                        .hidden()
                }
                .padding(.bottom, 30)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            hideKeyboard()
        }
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $showingAddSheet) {
            AddMedicationSheet { newMed in
                Task { await addMedication(newMed) }
            }
            .environmentObject(themeManager)
        }
        .task {
            await loadMedications()
        }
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
        let result = await MedicationFunctions.addMedication(
            name: input.name,
            dosageNumber: input.dosageNumber,
            dosageUnit: input.dosageUnit,
            type: input.type,
            maxFrequency: input.maxFrequency,
            maxFrequencyUnit: input.maxFrequencyUnit,
            startDate: input.startDate,
            endDate: input.endDate,
            symptomId: input.symptomId
        )
        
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

struct CleanFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .foregroundColor(AppColors.cream)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(AppColors.cream.opacity(0.25), lineWidth: 1)
                    )
            )
    }
}

// MARK: - Previews
#Preview("With Medications") {
    NavigationStack {
        OnboardingMedicationsView(previewMedications: [
            MedicationRecord(
                medication_id: 1,
                user_id: nil,
                medication_name: "Ibuprofen",
                dosage_number: 400,
                dosage_unit: "mg",
                medication_type: "emergency",
                max_frequency: 3,
                max_frequency_unit: "day",
                start_date: "2026-01-01",
                end_date: nil,
                symptom_id: nil
            ),
        ])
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

#Preview("Add Medication Sheet") {
    AddMedicationSheet { _ in }
        .environmentObject(ThemeManager())
}
