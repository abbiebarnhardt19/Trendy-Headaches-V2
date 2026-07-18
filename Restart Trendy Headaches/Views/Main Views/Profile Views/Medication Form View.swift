//
//  Medication Editor View.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/11/26.
//
import SwiftUI

struct MedicationFormSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss
    
    let mode: MedicationFormMode
    let onSaved: () -> Void
    
    // MARK: - Field State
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
    
    @State private var symptoms: [SymptomRecord] = []
    @State private var isLoadingSymptoms: Bool = false
    @State private var selectedSymptom: SymptomRecord? = nil
    @State private var linkToSymptom: Bool = false
    
    @State private var isSaving: Bool = false
    @State private var errorMessage: String? = nil
    @State private var showDosageChangeConfirm: Bool = false
    
    // Track originals for edit mode (to detect dosage changes)
    @State private var originalDosageNumber: Double = 0
    @State private var originalDosageUnit: String = ""
    
    private let commonUnits = ["mg", "ml", "g", "mcg", "IU", "tablet", "capsule", "puff"]
    
    // MARK: - Computed
    var canSave: Bool {
        !name.isEmpty && Double(dosageText) != nil && !dosageUnit.isEmpty
    }
    
    var dosageChanged: Bool {
        guard case .edit = mode,
              let newDosage = Double(dosageText) else { return false }
        return newDosage != originalDosageNumber || dosageUnit != originalDosageUnit
    }
    
    var saveButtonText: String {
        if dosageChanged { return "Save (Start New Med)" }
        return mode.isEdit ? "Save Changes" : "Save"
    }
    
    // MARK: - Body
    var body: some View {
        NavigationStack {
            ZStack {
                // Mirroring the background from the draft
                themeManager.currentTheme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) { // Match draft spacing
                        
                        // 1. Name - Added horizontalPadding: 0 to mirror draft
                        StyledField(
                            label: "Medication Name",
                            text: $name,
                            prompt: "e.g. Ibuprofen",
                            isSecure: false,
                            horizontalPadding: 0
                        )
                        
                        // 2. Dosage
                        VStack(alignment: .leading, spacing: 10) {
                            DosageInputRow(dosageText: $dosageText, dosageUnit: $dosageUnit, units: commonUnits)
                            
                            // Dosage change info banner (Specific to Editor)
                            if dosageChanged {
                                HStack(spacing: 6) {
                                    Image(systemName: "info.circle.fill")
                                        .font(.system(size: 12))
                                    Text("Changing dosage will end the current med and start a new one dated today.")
                                        .font(.system(size: 12))
                                }
                                .foregroundColor(AppColors.cream.opacity(0.9))
                                .padding(10)
                                .background(RoundedRectangle(cornerRadius: 8).fill(themeManager.currentTheme.waveDark.opacity(0.5)))
                            }
                        }
                        
                        // 3. Type
                        MedicationFieldSection(title: "Type") {
                            MedicationTypePicker(selectedType: $type)
                        }
                        
                        // 4. Max frequency
                        MedicationToggle(title: "Set Max Frequency", isOn: $hasMaxFrequency)
                        if hasMaxFrequency {
                            MaxFrequencyRow(frequencyText: $maxFrequencyText, frequencyUnit: $maxFrequencyUnit)
                        }

                        // 5. Link to symptom (Mirroring draft logic)
                        if !symptoms.isEmpty {
                            MedicationToggle(title: "Link to a Symptom", isOn: $linkToSymptom)
                            if linkToSymptom {
                                SymptomPickerMenu(symptoms: symptoms, selectedSymptom: $selectedSymptom)
                            }
                        }

                        // 6. Start date
                        MedicationFieldSection(title: "Start Date") {
                            ThemedDatePicker(date: $startDate)
                        }

                        // 7. End date
                        MedicationToggle(title: "Set End Date", isOn: $hasEndDate)
                        if hasEndDate {
                            ThemedDatePicker(date: $endDate)
                        }
                        
                        if let errorMessage = errorMessage {
                            AppErrorText(text: errorMessage)
                        }
                        
                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 20)
                }
                .contentShape(Rectangle())
                .onTapGesture { dismissKeyboard() }
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                // Mirroring the "X" cancel label from the draft
                MedicationFormToolbar(
                    cancelLabel: "X",
                    saveLabel: saveButtonText,
                    canSave: canSave,
                    isSaving: isSaving,
                    onCancel: { dismiss() },
                    onSave: attemptSave
                )
            }
            .task {
                await onAppearSetup()
            }
            .confirmationDialog(
                "Save dosage change?",
                isPresented: $showDosageChangeConfirm,
                titleVisibility: .visible
            ) {
                Button("Start New Medication") {
                    Task { await performSave() }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Your current medication will be ended today, and a new one will start with the updated dosage. Past logs are preserved.")
            }
        }
    }
    
    // MARK: - Setup & Save Logic (Preserved from original Editor)
    private func onAppearSetup() async {
        isLoadingSymptoms = true
        symptoms = await OnboardingFunctions.fetchUserSymptoms()
        isLoadingSymptoms = false
        
        if case .edit(let med) = mode {
            let fields = MedicationFunctions.FormFields.from(med)
            name = fields.name
            dosageText = fields.dosageText
            dosageUnit = fields.dosageUnit
            type = fields.type
            hasMaxFrequency = fields.hasMaxFrequency
            maxFrequencyText = fields.maxFrequencyText
            maxFrequencyUnit = fields.maxFrequencyUnit
            startDate = fields.startDate
            hasEndDate = fields.hasEndDate
            endDate = fields.endDate
            originalDosageNumber = fields.originalDosageNumber
            originalDosageUnit = fields.originalDosageUnit
            
            // If it was already linked to a symptom, show the toggle
            if let symptomId = med.symptom_id {
                linkToSymptom = true
                // Find matching symptom after symptoms load
                selectedSymptom = symptoms.first(where: { Int64($0.id) == symptomId })
            }
        }
    }
    
    private func attemptSave() {
        if dosageChanged {
            showDosageChangeConfirm = true
        } else {
            Task { await performSave() }
        }
    }

    private func performSave() async {
        isSaving = true
        defer { isSaving = false }
        
        let result = await MedicationFunctions.save(
            mode: mode,
            name: name,
            dosageText: dosageText,
            dosageUnit: dosageUnit,
            type: type,
            hasMaxFrequency: hasMaxFrequency,
            maxFrequencyText: maxFrequencyText,
            maxFrequencyUnit: maxFrequencyUnit,
            startDate: startDate,
            hasEndDate: hasEndDate,
            endDate: endDate,
            linkToSymptom: linkToSymptom,
            selectedSymptom: selectedSymptom,
            dosageChanged: dosageChanged
        )
        
        switch result {
        case .success:
            onSaved()
            dismiss()
        case .failure(let msg):
            errorMessage = msg
        }
    }
}
