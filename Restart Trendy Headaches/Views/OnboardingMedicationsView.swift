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
            endDate: input.endDate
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

// MARK: - Medication Row
struct MedicationRow: View {
    let medication: MedicationRecord
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(medication.medication_name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.cream)
                    
                    Text("\(formatDosage(medication.dosage_number)) \(medication.dosage_unit)")
                        .font(.system(size: 13))
                        .foregroundColor(AppColors.cream.opacity(0.7))
                }
                
                Spacer()
                
                // Type badge
                Text(medication.typeEnum.displayName)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(medication.typeEnum == .emergency ? .white : AppColors.cream)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(medication.typeEnum == .emergency
                                  ? Color.red.opacity(0.7)
                                  : Color.white.opacity(0.15))
                    )
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundColor(AppColors.cream.opacity(0.6))
                }
                .buttonStyle(.plain)
                .padding(.leading, 4)
            }
            
            if let maxFreq = medication.max_frequency,
               let unit = medication.max_frequency_unit {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.system(size: 11))
                    Text("Max: \(maxFreq) per \(unit)")
                        .font(.system(size: 12))
                }
                .foregroundColor(AppColors.cream.opacity(0.65))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(AppColors.cream.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private func formatDosage(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(Int(value))
        }
        return String(value)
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
}

// MARK: - Add Medication Sheet
struct AddMedicationSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss
    
    let onSave: (NewMedicationDraft) -> Void
    
    @State private var name: String = ""
    @State private var dosageText: String = ""
    @State private var dosageUnit: String = "mg"
    @State private var type: MedicationType = .preventative
    @State private var hasMaxFrequency: Bool = false
    @State private var maxFrequencyText: String = ""
    @State private var maxFrequencyUnit: FrequencyUnit = .day
    @State private var startDate: Date = Date()
    @State private var hasEndDate: Bool = false
    @State private var endDate: Date = Date()
    
    private let commonUnits = ["mg", "ml", "g", "mcg", "IU", "tablet", "capsule", "puff"]
    
    var canSave: Bool {
        !name.isEmpty && Double(dosageText) != nil && !dosageUnit.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                themeManager.currentTheme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Medication name
                        fieldSection(title: "Medication Name") {
                            TextField("e.g. Ibuprofen", text: $name)
                                .textFieldStyle(cleanFieldStyle())
                        }
                        
                        // Dosage
                        fieldSection(title: "Dosage") {
                            HStack(spacing: 10) {
                                TextField("400", text: $dosageText)
                                    .keyboardType(.decimalPad)
                                    .textFieldStyle(cleanFieldStyle())
                                    .frame(maxWidth: 100)
                                
                                Menu {
                                    ForEach(commonUnits, id: \.self) { unit in
                                        Button(unit) { dosageUnit = unit }
                                            .buttonStyle(.plain)
                                    }
                                } label: {
                                    HStack {
                                        Text(dosageUnit)
                                            .foregroundColor(AppColors.cream)
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 12))
                                            .foregroundColor(AppColors.cream.opacity(0.7))
                                    }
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
                        }
                        
                        // Type
                        fieldSection(title: "Type") {
                            HStack(spacing: 10) {
                                ForEach(MedicationType.allCases, id: \.self) { medType in
                                    Button(action: { type = medType }) {
                                        Text(medType.displayName)
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(type == medType ? .white : AppColors.cream.opacity(0.7))
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .fill(type == medType
                                                          ? (medType == .emergency ? Color.red.opacity(0.7) : themeManager.currentTheme.waveLight.opacity(0.6))
                                                          : Color.white.opacity(0.08))
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        // Max frequency (optional)
                        Toggle(isOn: $hasMaxFrequency) {
                            Text("Set a maximum frequency")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(AppColors.cream)
                        }
                        .tint(themeManager.currentTheme.waveLight)
                        
                        if hasMaxFrequency {
                            HStack(spacing: 10) {
                                TextField("2", text: $maxFrequencyText)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(cleanFieldStyle())
                                    .frame(maxWidth: 80)
                                
                                Menu {
                                    ForEach(FrequencyUnit.allCases, id: \.self) { unit in
                                        Button(unit.displayName) { maxFrequencyUnit = unit }
                                            .buttonStyle(.plain)
                                    }
                                } label: {
                                    HStack {
                                        Text(maxFrequencyUnit.displayName)
                                            .foregroundColor(AppColors.cream)
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 12))
                                            .foregroundColor(AppColors.cream.opacity(0.7))
                                    }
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
                        }
                        
                        // Start date
                        fieldSection(title: "Start Date") {
                            DatePicker("", selection: $startDate, displayedComponents: .date)
                                .labelsHidden()
                                .datePickerStyle(.compact)
                                .colorScheme(.dark)
                                .tint(themeManager.currentTheme.waveLight)
                        }
                        
                        // End date (optional)
                        Toggle(isOn: $hasEndDate) {
                            Text("Set an end date")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(AppColors.cream)
                        }
                        .tint(themeManager.currentTheme.waveLight)
                        
                        if hasEndDate {
                            DatePicker("", selection: $endDate, in: startDate..., displayedComponents: .date)
                                .labelsHidden()
                                .datePickerStyle(.compact)
                                .colorScheme(.dark)
                                .tint(themeManager.currentTheme.waveLight)
                        }
                        
                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                }
                .contentShape(Rectangle())
                .onTapGesture { hideKeyboard() }
            }
            .navigationTitle("Add Medication")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("X") { dismiss() }
                        .foregroundColor(AppColors.cream)
                        .buttonStyle(.plain)
                        .padding(10)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveDraft()
                    }
                    .foregroundColor(canSave ? AppColors.cream : AppColors.cream.opacity(0.4))
                    .disabled(!canSave)
                    .buttonStyle(.plain)
                    .padding(10)
                }
            }
        }
    }
    
    private func saveDraft() {
        guard let dosage = Double(dosageText) else { return }
        
        let maxFreq: Int? = hasMaxFrequency ? Int(maxFrequencyText) : nil
        let maxFreqUnit: FrequencyUnit? = hasMaxFrequency ? maxFrequencyUnit : nil
        
        let draft = NewMedicationDraft(
            name: name,
            dosageNumber: dosage,
            dosageUnit: dosageUnit,
            type: type,
            maxFrequency: maxFreq,
            maxFrequencyUnit: maxFreqUnit,
            startDate: startDate,
            endDate: hasEndDate ? endDate : nil
        )
        
        onSave(draft)
        dismiss()
    }
    
    @ViewBuilder
    private func fieldSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppColors.cream.opacity(0.8))
            content()
        }
    }
    
    private func cleanFieldStyle() -> some TextFieldStyle {
        CleanFieldStyle()
    }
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
                end_date: nil
            ),
            MedicationRecord(
                medication_id: 2,
                user_id: nil,
                medication_name: "Propranolol",
                dosage_number: 40,
                dosage_unit: "mg",
                medication_type: "preventative",
                max_frequency: nil,
                max_frequency_unit: nil,
                start_date: "2025-06-15",
                end_date: nil
            ),
            MedicationRecord(
                medication_id: 3,
                user_id: nil,
                medication_name: "Sumatriptan",
                dosage_number: 50,
                dosage_unit: "mg",
                medication_type: "emergency",
                max_frequency: 2,
                max_frequency_unit: "week",
                start_date: "2025-11-01",
                end_date: nil
            )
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
