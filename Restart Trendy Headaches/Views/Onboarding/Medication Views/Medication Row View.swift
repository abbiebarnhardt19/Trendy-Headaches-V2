//
//  Medication Row View.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//

import SwiftUI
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
