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
                                .menuStyle(.button)
                                .buttonStyle(.plain)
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
                        

                        Toggle(isOn: $linkToSymptom) {
                            Text("Link to a symptom")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(AppColors.cream)
                        }
                        .tint(themeManager.currentTheme.waveLight)
                        .onChange(of: linkToSymptom) { _, newValue in
                            if !newValue { selectedSymptom = nil }
                        }

                        if linkToSymptom {
                            fieldSection(title: "Symptom") {
                                Menu {
                                    // Changed from availableSymptoms to symptoms
                                    ForEach(symptoms, id: \.id) { symptom in
                                        Button(symptom.symptom_name) {
                                            selectedSymptom = symptom
                                        }
                                        .buttonStyle(.plain)
                                    }
                                } label: {
                                    HStack {
                                        Text(selectedSymptom?.symptom_name ?? "Select a symptom")
                                            .foregroundColor(selectedSymptom == nil
                                                             ? AppColors.cream.opacity(0.5)
                                                             : AppColors.cream)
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
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 10)
                                                    .stroke(AppColors.cream.opacity(0.25), lineWidth: 1)
                                            )
                                    )
                                }
                            }
                            .menuStyle(.button)
                            .buttonStyle(.plain)
                            
                            //  Changed from availableSymptoms to symptoms
                            if symptoms.isEmpty && !isLoadingSymptoms {
                                Text("No symptoms found. Add symptoms first to link them.")
                                    .font(.system(size: 12))
                                        .foregroundColor(AppColors.cream.opacity(0.6))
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
                                .menuStyle(.button)
                                .buttonStyle(.plain)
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
