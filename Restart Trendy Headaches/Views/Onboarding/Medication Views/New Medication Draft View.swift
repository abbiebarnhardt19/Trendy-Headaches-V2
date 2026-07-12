//
//  New Medication Draft View.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//
import SwiftUI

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
    
    @State private var symptoms: [SymptomRecord] = []
    @State private var isLoadingSymptoms: Bool = false
    @State private var selectedSymptom: SymptomRecord? = nil
    @State private var linkToSymptom: Bool = false
    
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
                        MedicationFieldSection(title: "Medication Name") {
                            TextField("e.g. Ibuprofen", text: $name)
                                .textFieldStyle(CleanFieldStyle())
                        }
                        
                        MedicationFieldSection(title: "Dosage") {
                            DosageInputRow(dosageText: $dosageText, dosageUnit: $dosageUnit,
                                units: commonUnits)
                        }
                        
                        // Type
                        MedicationFieldSection(title: "Type") {
                                MedicationTypePicker(selectedType: $type)
                        }
                        
                        // Max frequency
                        MedicationToggle(title: "Set Max Frequency", isOn: $hasMaxFrequency)

                        if hasMaxFrequency {
                            MaxFrequencyRow(frequencyText: $maxFrequencyText,
                                frequencyUnit: $maxFrequencyUnit)
                        }
                        // Link to symptom (only visible in add mode; edit keeps whatever was there)
                        if  !symptoms.isEmpty {
                            MedicationToggle(title: "Link to a Symptom", isOn: $linkToSymptom)

                            if linkToSymptom {
                                SymptomPickerMenu(symptoms: symptoms, selectedSymptom: $selectedSymptom)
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
                MedicationFormToolbar(
                    cancelLabel: "X",
                    canSave: canSave,
                    onCancel: { dismiss() },
                    onSave: { saveDraft() }
                )
            }
            .task {
                await loadSymptoms()
            }
        }
    }
    
    private func loadSymptoms() async {
        isLoadingSymptoms = true
        symptoms = await OnboardingFunctions.fetchUserSymptoms()
        isLoadingSymptoms = false
    }
    
    private func saveDraft() {
        guard let dosage = Double(dosageText) else { return }
        
        let maxFreq: Int? = hasMaxFrequency ? Int(maxFrequencyText) : nil
        let maxFreqUnit: FrequencyUnit? = hasMaxFrequency ? maxFrequencyUnit : nil
        var symptomId: Int64? = nil
        if linkToSymptom, let symptom = selectedSymptom {
            symptomId = Int64(symptom.id)
        }
        let draft = NewMedicationDraft(
            name: name,
            dosageNumber: dosage,
            dosageUnit: dosageUnit,
            type: type,
            maxFrequency: maxFreq,
            maxFrequencyUnit: maxFreqUnit,
            startDate: startDate,
            endDate: hasEndDate ? endDate : nil,
            symptomId: symptomId
        )
        
        onSave(draft)
        dismiss()
    }
}
