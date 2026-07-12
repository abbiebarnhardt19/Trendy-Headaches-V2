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
            StyledField(label: "Dosage", text: $dosageText, prompt: "", isSecure: false, horizontalPadding: 0)
                .frame(maxWidth: 100)
                .keyboardType(.decimalPad)
            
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
                .padding(.vertical, 15)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(AppColors.cream.opacity(0.25), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(.plain)
            .padding(.top, 20)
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
            
        StyledField(label: nil, text: $frequencyText, prompt: "", isSecure: false, horizontalPadding: 0)
            .frame(maxWidth: 75)
            .keyboardType(.decimalPad)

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

//struct CleanFieldStyle: TextFieldStyle {
//    func _body(configuration: TextField<Self._Label>) -> some View {
//        configuration
//            .foregroundColor(AppColors.cream)
//            .padding(.horizontal, 14)
//            .padding(.vertical, 12)
//            .background(
//                RoundedRectangle(cornerRadius: 10)
//                    .fill(Color.white.opacity(0.1))
//                    .overlay(
//                        RoundedRectangle(cornerRadius: 10)
//                            .stroke(AppColors.cream.opacity(0.25), lineWidth: 1)
//                    )
//            )
//    }
//}
