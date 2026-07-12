//
//  Medication Components.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/11/26.
//

import SwiftUI

struct MedicationFieldSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppColors.cream.opacity(0.8))
            content()
        }
    }
}

struct MedicationTypePicker: View {
    @Binding var selectedType: MedicationType
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        HStack(spacing: 10) {
            ForEach(MedicationType.allCases, id: \.self) { type in
                Button(action: { selectedType = type }) {
                    Text(type.displayName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(selectedType == type ? .white : AppColors.cream.opacity(0.7))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(selectedType == type
                                      ? (type == .emergency ? Color.red.opacity(0.7) : themeManager.currentTheme.waveLight.opacity(0.6))
                                      : Color.white.opacity(0.08))
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct DosageInputRow: View {
    @Binding var dosageText: String
    @Binding var dosageUnit: String
    let units: [String]

    var body: some View {
        HStack(spacing: 10) {
            TextField("400", text: $dosageText)
                .keyboardType(.decimalPad)
                .textFieldStyle(CleanFieldStyle())
                .frame(maxWidth: 100)
            
            Menu {
                ForEach(units, id: \.self) { unit in
                    Button(unit) { dosageUnit = unit }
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
            .buttonStyle(.plain)
        }
    }
}

struct MedicationToggle: View {
    let title: String
    @Binding var isOn: Bool
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        Toggle(isOn: $isOn) {
            Text(title)
                .foregroundColor(AppColors.cream)
                .font(.system(size: 14, weight: .medium))
        }
        .tint(themeManager.currentTheme.waveLight)
    }
}

struct MaxFrequencyRow: View {
    @Binding var frequencyText: String
    @Binding var frequencyUnit: FrequencyUnit

    var body: some View {
        HStack(spacing: 10) {
            TextField("3", text: $frequencyText)
                .keyboardType(.numberPad)
                .textFieldStyle(CleanFieldStyle())
                .frame(maxWidth: 80)

            Picker("Per", selection: $frequencyUnit) {
                ForEach(FrequencyUnit.allCases, id: \.self) { unit in
                    Text(unit.displayName).tag(unit)
                }
            }
            .pickerStyle(.menu)
            .tint(AppColors.cream)
        }
    }
}

struct SymptomPickerMenu: View {
    let symptoms: [SymptomRecord]
    @Binding var selectedSymptom: SymptomRecord?

    var body: some View {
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

struct ThemedDatePicker: View {
    @Binding var date: Date
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        DatePicker("", selection: $date, displayedComponents: .date)
            .labelsHidden()
            .datePickerStyle(.compact)
            .colorScheme(.dark)
            .tint(themeManager.currentTheme.waveLight)
    }
}


enum MedicationFormMode {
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

struct MedicationFormToolbar: ToolbarContent {
    let cancelLabel: String
    let saveLabel: String
    let canSave: Bool
    let isSaving: Bool
    let onCancel: () -> Void
    let onSave: () -> Void
    
    init(
        cancelLabel: String = "Cancel",
        saveLabel: String = "Save",
        canSave: Bool,
        isSaving: Bool = false,
        onCancel: @escaping () -> Void,
        onSave: @escaping () -> Void
    ) {
        self.cancelLabel = cancelLabel
        self.saveLabel = saveLabel
        self.canSave = canSave
        self.isSaving = isSaving
        self.onCancel = onCancel
        self.onSave = onSave
    }
    
    var body: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(cancelLabel, action: onCancel)
                .foregroundColor(AppColors.cream)
                .buttonStyle(.plain)
                .padding(10)
        }
        ToolbarItem(placement: .confirmationAction) {
            Button(action: onSave) {
                HStack(spacing: 6) {
                    if isSaving {
                        ProgressView().tint(AppColors.cream)
                    }
                    Text(saveLabel)
                }
            }
            .foregroundColor(canSave ? AppColors.cream : AppColors.cream.opacity(0.4))
            .disabled(!canSave || isSaving)
            .buttonStyle(.plain)
            .padding(10)
        }
    }
}
