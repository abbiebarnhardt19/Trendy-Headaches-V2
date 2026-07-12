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
                themeManager.currentTheme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        
                        // Name
                        MedicationFieldSection(title: "Medication Name") {
                            TextField("e.g. Ibuprofen", text: $name)
                                .textFieldStyle(CleanFieldStyle())
                        }
                        
                        // Dosage
                        MedicationFieldSection(title: "Dosage") {
                            VStack(alignment: .leading, spacing: 10) {
                                DosageInputRow(dosageText: $dosageText, dosageUnit: $dosageUnit, units: commonUnits)
                                
                                // Show info banner only in edit mode when dosage changes
                                if dosageChanged {
                                    HStack(spacing: 6) {
                                        Image(systemName: "info.circle.fill")
                                            .font(.system(size: 12))
                                        Text("Changing dosage will end the current med and start a new one dated today.")
                                            .font(.system(size: 12))
                                    }
                                    .foregroundColor(AppColors.cream.opacity(0.9))
                                    .padding(10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(themeManager.currentTheme.waveDark.opacity(0.5))
                                    )
                                }
                            }
                        }
                        
                        // Type
                        MedicationFieldSection(title: "Type") {
                                MedicationTypePicker(selectedType: $type)
                        }
                        
                        // Max frequency
                        MedicationToggle(title: "Set Max Frequency", isOn: $hasMaxFrequency)

                        if hasMaxFrequency {
                            MaxFrequencyRow(frequencyText: $maxFrequencyText,  frequencyUnit: $maxFrequencyUnit)
                        }

                        // Link to symptom (only visible in add mode; edit keeps whatever was there)
                        if !mode.isEdit && !symptoms.isEmpty {
                            MedicationToggle(title: "Link to a Symptom", isOn: $linkToSymptom)

                            if linkToSymptom {
                                SymptomPickerMenu( symptoms: symptoms, selectedSymptom: $selectedSymptom)
                            }
                        }

                        // Start date
                        MedicationFieldSection(title: "Start Date") {
                            ThemedDatePicker(date: $startDate)
                        }

                        // End date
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
                .onTapGesture { hideKeyboard() }
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                MedicationFormToolbar(cancelLabel: "X", saveLabel: saveButtonText, canSave: canSave,
                    isSaving: isSaving, onCancel: { dismiss() }, onSave: attemptSave)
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
    
    // MARK: - Setup
    private func onAppearSetup() async {
        if !mode.isEdit {
            isLoadingSymptoms = true
            symptoms = await OnboardingFunctions.fetchUserSymptoms()
            isLoadingSymptoms = false
        }
        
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
        }
    }
    
    // MARK: - Save Logic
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
        
        let result = await MedicationFunctions.save(mode: mode, name: name, dosageText: dosageText, dosageUnit: dosageUnit, type: type, hasMaxFrequency: hasMaxFrequency, maxFrequencyText: maxFrequencyText, maxFrequencyUnit: maxFrequencyUnit, startDate: startDate, hasEndDate: hasEndDate, endDate: endDate, linkToSymptom: linkToSymptom, selectedSymptom: selectedSymptom, dosageChanged: dosageChanged)
        handleResult(result)
    }
    
    
    private func handleResult(_ result: MedicationFunctions.Result) {
        switch result {
        case .success:
            onSaved()
            dismiss()
        case .failure(let msg):
            errorMessage = msg
        }
    }
}
