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
    
    // MARK: - Mode
    enum Mode {
        case add
        case edit(MedicationRecord)
        
        var isEdit: Bool {
            if case .edit = self { return true }
            return false
        }
        
        var title: String {
            switch self {
            case .add:  return "Add Medication"
            case .edit: return "Edit Medication"
            }
        }
    }
    
    let mode: Mode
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
                        fieldSection(title: "Medication Name") {
                            TextField("e.g. Ibuprofen", text: $name)
                                .textFieldStyle(cleanFieldStyle())
                        }
                        
                        // Dosage
                        fieldSection(title: "Dosage") {
                            VStack(alignment: .leading, spacing: 10) {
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
                                    .menuStyle(.button)
                                    .buttonStyle(.plain)
                                }
                                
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
                        fieldSection(title: "Type") {
                            HStack(spacing: 10) {
                                ForEach(MedicationType.allCases, id: \.self) { medType in
                                    Button(action: { type = medType }) {
                                        Text(medType.displayName)
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(type == medType ? AppColors.darkGreenText : AppColors.cream)
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 10)
                                            .frame(maxWidth: .infinity)
                                            .background(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .fill(type == medType ? AppColors.cream : Color.white.opacity(0.1))
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        // Max frequency
                        Toggle(isOn: $hasMaxFrequency) {
                            Text("Set Max Frequency")
                                .foregroundColor(AppColors.cream)
                                .font(.system(size: 14, weight: .medium))
                        }
                        .tint(themeManager.currentTheme.waveLight)
                        
                        if hasMaxFrequency {
                            HStack(spacing: 10) {
                                TextField("3", text: $maxFrequencyText)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(cleanFieldStyle())
                                    .frame(maxWidth: 80)
                                
                                Picker("Per", selection: $maxFrequencyUnit) {
                                    ForEach(FrequencyUnit.allCases, id: \.self) { unit in
                                        Text(unit.displayName).tag(unit)
                                    }
                                }
                                .pickerStyle(.menu)
                                .tint(AppColors.cream)
                            }
                        }
                        
                        // Link to symptom (only visible in add mode; edit keeps whatever was there)
                        if !mode.isEdit && !symptoms.isEmpty {
                            Toggle(isOn: $linkToSymptom) {
                                Text("Link to a Symptom")
                                    .foregroundColor(AppColors.cream)
                                    .font(.system(size: 14, weight: .medium))
                            }
                            .tint(themeManager.currentTheme.waveLight)
                            
                            if linkToSymptom {
                                Menu {
                                    ForEach(symptoms) { symptom in
                                        Button(symptom.symptom_name) {
                                            selectedSymptom = symptom
                                        }
                                    }
                                } label: {
                                    HStack {
                                        Text(selectedSymptom?.symptom_name ?? "Choose symptom…")
                                            .foregroundColor(AppColors.cream)
                                        Spacer()
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 12))
                                            .foregroundColor(AppColors.cream.opacity(0.7))
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.white.opacity(0.1))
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
                        
                        // End date
                        Toggle(isOn: $hasEndDate) {
                            Text("Set End Date")
                                .foregroundColor(AppColors.cream)
                                .font(.system(size: 14, weight: .medium))
                        }
                        .tint(themeManager.currentTheme.waveLight)
                        
                        if hasEndDate {
                            DatePicker("", selection: $endDate, displayedComponents: .date)
                                .labelsHidden()
                                .datePickerStyle(.compact)
                                .colorScheme(.dark)
                                .tint(themeManager.currentTheme.waveLight)
                        }
                        
                        if let errorMessage = errorMessage {
                            Text(errorMessage)
                                .font(.system(size: 13))
                                .foregroundColor(AppColors.errorRed)
                                .multilineTextAlignment(.leading)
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
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppColors.cream)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: attemptSave) {
                        HStack(spacing: 6) {
                            if isSaving {
                                ProgressView().tint(AppColors.cream)
                            }
                            Text(saveButtonText)
                        }
                    }
                    .foregroundColor(canSave ? AppColors.cream : AppColors.cream.opacity(0.4))
                    .disabled(!canSave || isSaving)
                }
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
                    Task { await performDosageChange() }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Your current medication will be ended today, and a new one will start with the updated dosage. Past logs are preserved.")
            }
        }
    }
    
    // MARK: - Setup
    private func onAppearSetup() async {
        // Load symptoms for the link picker (add mode)
        if !mode.isEdit {
            isLoadingSymptoms = true
            symptoms = await OnboardingFunctions.fetchUserSymptoms()
            isLoadingSymptoms = false
        }
        
        // Pre-populate fields for edit mode
        if case .edit(let med) = mode {
            name = med.medication_name
            dosageText = formatDosage(med.dosage_number)
            dosageUnit = med.dosage_unit
            type = MedicationType(rawValue: med.medication_type) ?? .preventative
            hasMaxFrequency = med.max_frequency != nil
            maxFrequencyText = med.max_frequency.map(String.init) ?? ""
            maxFrequencyUnit = FrequencyUnit(rawValue: med.max_frequency_unit ?? "day") ?? .day
            
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            startDate = formatter.date(from: med.start_date) ?? Date()
            hasEndDate = med.end_date != nil
            endDate = med.end_date.flatMap(formatter.date) ?? Date()
            
            // Track originals for dosage-change detection
            originalDosageNumber = med.dosage_number
            originalDosageUnit = med.dosage_unit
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
        guard let dosage = Double(dosageText) else { return }
        isSaving = true
        defer { isSaving = false }
        
        let maxFreq: Int? = hasMaxFrequency ? Int(maxFrequencyText) : nil
        let maxFreqUnit: FrequencyUnit? = hasMaxFrequency ? maxFrequencyUnit : nil
        let symptomId: Int64? = linkToSymptom ? selectedSymptom.map { Int64($0.symptom_id) } : nil
        
        switch mode {
        case .add:
            let result = await MedicationFunctions.addMedication(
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
            handleResult(result)
            
        case .edit(let med):
            guard let medId = med.medication_id else { return }
            let result = await MedicationFunctions.updateMedication(
                id: medId,
                name: name,
                type: type,
                maxFrequency: maxFreq,
                maxFrequencyUnit: maxFreqUnit,
                startDate: startDate,
                endDate: hasEndDate ? endDate : nil,
                symptomId: med.symptom_id
            )
            handleResult(result)
        }
    }
    
    private func performDosageChange() async {
        guard case .edit(let med) = mode,
              let medId = med.medication_id,
              let newDosage = Double(dosageText) else { return }
        isSaving = true
        defer { isSaving = false }
        
        let maxFreq: Int? = hasMaxFrequency ? Int(maxFrequencyText) : nil
        let maxFreqUnit: FrequencyUnit? = hasMaxFrequency ? maxFrequencyUnit : nil
        
        let result = await MedicationFunctions.replaceDosage(
            oldMedicationId: medId,
            newDosageNumber: newDosage,
            newDosageUnit: dosageUnit,
            name: name,
            type: type,
            maxFrequency: maxFreq,
            maxFrequencyUnit: maxFreqUnit,
            symptomId: med.symptom_id
        )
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
    
    // MARK: - Helpers
    @ViewBuilder
    private func fieldSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(AppColors.cream.opacity(0.85))
            content()
        }
    }
    
    private func cleanFieldStyle() -> some TextFieldStyle {
        CleanFieldStyle()
    }
    
    private func formatDosage(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0
            ? String(Int(value))
            : String(value)
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
