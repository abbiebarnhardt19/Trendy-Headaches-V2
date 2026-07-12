//
//  MedicationFunctions.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/5/26.
//

import Foundation
import Supabase

// MARK: - Medication Type
enum MedicationType: String, CaseIterable, Codable {
    case preventative
    case emergency
    
    var displayName: String {
        switch self {
        case .preventative: return "Preventative"
        case .emergency: return "Emergency"
        }
    }
}

// MARK: - Frequency Unit
enum FrequencyUnit: String, CaseIterable, Codable {
    case day, week, month
    
    var displayName: String {
        switch self {
        case .day: return "per day"
        case .week: return "per week"
        case .month: return "per month"
        }
    }
}

// MARK: - Medication Record
struct MedicationRecord: Identifiable, Codable {
    let medication_id: Int64?
    let user_id: String?
    let medication_name: String
    let dosage_number: Double
    let dosage_unit: String
    let medication_type: String
    let max_frequency: Int?
    let max_frequency_unit: String?
    let start_date: String
    let end_date: String?
    let symptom_id: Int64?
    
    var id: Int64 { medication_id ?? Int64.random(in: 1...Int64.max) }
    
    var typeEnum: MedicationType {
        MedicationType(rawValue: medication_type) ?? .preventative
    }
}

// MARK: - Medication Input (for creating new)
struct NewMedicationInput: Encodable {
    let user_id: String
    let medication_name: String
    let dosage_number: Double
    let dosage_unit: String
    let medication_type: String
    let max_frequency: Int?
    let max_frequency_unit: String?
    let start_date: String
    let end_date: String?
    let symptom_id: Int64?
}

// MARK: - Medication Functions
struct MedicationFunctions {
    
    enum Result {
        case success
        case failure(String)
    }
    
    @MainActor
    static func fetchMedications() async -> [MedicationRecord] {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                return []
            }
            
            let response: [MedicationRecord] = try await SupabaseManager.shared.client
                .from("Medications")
                .select()
                .eq("user_id", value: userId)
                .is("end_date", value: nil)   // 👈 Only active meds
                .order("created_at", ascending: false)
                .execute()
                .value
            
            return response
        } catch {
            print("❌ Failed to fetch medications: \(error)")
            return []
        }
    }
    
    @MainActor
    static func addMedication(
        name: String,
        dosageNumber: Double,
        dosageUnit: String,
        type: MedicationType,
        maxFrequency: Int?,
        maxFrequencyUnit: FrequencyUnit?,
        startDate: Date,
        endDate: Date?,
        symptomId: Int64? = nil          // 👈 NEW
    ) async -> Result {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                return .failure("Not logged in")
            }
            
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            
            let input = NewMedicationInput(
                user_id: userId.uuidString,
                medication_name: name,
                dosage_number: dosageNumber,
                dosage_unit: dosageUnit,
                medication_type: type.rawValue,
                max_frequency: maxFrequency,
                max_frequency_unit: maxFrequencyUnit?.rawValue,
                start_date: formatter.string(from: startDate),
                end_date: endDate.map { formatter.string(from: $0) },
                symptom_id: symptomId          // 👈 NEW
            )
            
            try await SupabaseManager.shared.client
                .from("Medications")
                .insert(input)
                .execute()
            
            print("✅ Added medication: \(name)")
            return .success
        } catch {
            print("❌ Failed to add medication: \(error)")
            return .failure(error.localizedDescription)
        }
    }
    
//    // Add to MedicationFunctions, or create a SymptomFunctions file
    @MainActor
    static func fetchSymptoms() async -> [SymptomRecord] {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else {
                return []
            }

            
            let response: [SymptomRecord] = try await SupabaseManager.shared.client
                .from("Symptoms")
                .select()
                .eq("user_id", value: userId.uuidString)   // 👈 Explicit .uuidString
                .order("created_at", ascending: false)
                .execute()
                .value

            return response
        } catch {
            print("❌ Failed to fetch symptoms: \(error)")
            print("❌ Detailed error: \(String(describing: error))")
            return []
        }
    }
    
    @MainActor
    static func deleteMedication(id: Int64) async -> Result {
        do {
            try await SupabaseManager.shared.client
                .from("Medications")
                .delete()
                .eq("medication_id", value: String(id))   // 👈 Convert Int64 → String
                .execute()
            
            print("✅ Deleted medication \(id)")
            return .success
        } catch {
            print("❌ Failed to delete medication: \(error)")
            return .failure(error.localizedDescription)
        }
    }
    
    // MARK: - Update Medication (non-dosage fields only)
    @MainActor
    static func updateMedication(
        id: Int64,
        name: String,
        type: MedicationType,
        maxFrequency: Int?,
        maxFrequencyUnit: FrequencyUnit?,
        startDate: Date,
        endDate: Date?,
        symptomId: Int64?
    ) async -> Result {
        do {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            
            struct UpdatePayload: Encodable {
                let medication_name: String
                let medication_type: String
                let max_frequency: Int?
                let max_frequency_unit: String?
                let start_date: String
                let end_date: String?
                let symptom_id: Int64?
            }
            
            let payload = UpdatePayload(
                medication_name: name,
                medication_type: type.rawValue,
                max_frequency: maxFrequency,
                max_frequency_unit: maxFrequencyUnit?.rawValue,
                start_date: formatter.string(from: startDate),
                end_date: endDate.map { formatter.string(from: $0) },
                symptom_id: symptomId
            )
            
            try await SupabaseManager.shared.client
                .from("Medications")
                .update(payload)
                .eq("medication_id", value: String(id))
                .execute()
            
            print("✅ Updated medication \(id)")
            return .success
        } catch {
            print("❌ Failed to update medication: \(error)")
            return .failure(error.localizedDescription)
        }
    }

    // MARK: - End Medication (soft-delete via end_date)
    @MainActor
    static func endMedication(id: Int64, endDate: Date = Date()) async -> Result {
        do {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            
            try await SupabaseManager.shared.client
                .from("Medications")
                .update(["end_date": formatter.string(from: endDate)])
                .eq("medication_id", value: String(id))
                .execute()
            
            print("✅ Ended medication \(id)")
            return .success
        } catch {
            print("❌ Failed to end medication: \(error)")
            return .failure(error.localizedDescription)
        }
    }

    // MARK: - Replace Dosage (ends old med, creates new one)
    @MainActor
    static func replaceDosage(
        oldMedicationId: Int64,
        newDosageNumber: Double,
        newDosageUnit: String,
        // Carry-over fields from the old med
        name: String,
        type: MedicationType,
        maxFrequency: Int?,
        maxFrequencyUnit: FrequencyUnit?,
        symptomId: Int64?
    ) async -> Result {
        // 1. End the old med as of today
        let endResult = await endMedication(id: oldMedicationId, endDate: Date())
        if case .failure(let msg) = endResult {
            return .failure("Couldn't end old medication: \(msg)")
        }
        
        // 2. Create a new med starting today with the new dosage
        let addResult = await addMedication(
            name: name,
            dosageNumber: newDosageNumber,
            dosageUnit: newDosageUnit,
            type: type,
            maxFrequency: maxFrequency,
            maxFrequencyUnit: maxFrequencyUnit,
            startDate: Date(),
            endDate: nil,
            symptomId: symptomId
        )
        
        return addResult
    }
    
    static func save(
            mode: MedicationFormMode,
            name: String,
            dosageText: String,
            dosageUnit: String,
            type: MedicationType,
            hasMaxFrequency: Bool,
            maxFrequencyText: String,
            maxFrequencyUnit: FrequencyUnit,
            startDate: Date,
            hasEndDate: Bool,
            endDate: Date,
            linkToSymptom: Bool,
            selectedSymptom: SymptomRecord?,
            dosageChanged: Bool
        ) async -> Result {
            guard let dosage = Double(dosageText) else {
                return .failure("Invalid dosage")
            }
            
            let maxFreq: Int? = hasMaxFrequency ? Int(maxFrequencyText) : nil
            let maxFreqUnit: FrequencyUnit? = hasMaxFrequency ? maxFrequencyUnit : nil
            
            switch mode {
            case .add:
                let symptomId: Int64? = linkToSymptom ? selectedSymptom.map { Int64($0.symptom_id) } : nil
                return await addMedication(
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
                
            case .edit(let med):
                guard let medId = med.medication_id else {
                    return .failure("Missing medication ID")
                }
                
                if dosageChanged {
                    return await replaceDosage(
                        oldMedicationId: medId,
                        newDosageNumber: dosage,
                        newDosageUnit: dosageUnit,
                        name: name,
                        type: type,
                        maxFrequency: maxFreq,
                        maxFrequencyUnit: maxFreqUnit,
                        symptomId: med.symptom_id
                    )
                } else {
                    return await updateMedication(
                        id: medId,
                        name: name,
                        type: type,
                        maxFrequency: maxFreq,
                        maxFrequencyUnit: maxFreqUnit,
                        startDate: startDate,
                        endDate: hasEndDate ? endDate : nil,
                        symptomId: med.symptom_id
                    )
                }
            }
        }
    
    struct FormFields {
            let name: String
            let dosageText: String
            let dosageUnit: String
            let type: MedicationType
            let hasMaxFrequency: Bool
            let maxFrequencyText: String
            let maxFrequencyUnit: FrequencyUnit
            let startDate: Date
            let hasEndDate: Bool
            let endDate: Date
            let originalDosageNumber: Double
            let originalDosageUnit: String
            
            static func from(_ med: MedicationRecord) -> FormFields {
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd"
                
                return FormFields(
                    name: med.medication_name,
                    dosageText: formatDosage(med.dosage_number),
                    dosageUnit: med.dosage_unit,
                    type: MedicationType(rawValue: med.medication_type) ?? .preventative,
                    hasMaxFrequency: med.max_frequency != nil,
                    maxFrequencyText: med.max_frequency.map(String.init) ?? "",
                    maxFrequencyUnit: FrequencyUnit(rawValue: med.max_frequency_unit ?? "day") ?? .day,
                    startDate: formatter.date(from: med.start_date) ?? Date(),
                    hasEndDate: med.end_date != nil,
                    endDate: med.end_date.flatMap(formatter.date) ?? Date(),
                    originalDosageNumber: med.dosage_number,
                    originalDosageUnit: med.dosage_unit
                )
            }
        }
        
        static func formatDosage(_ value: Double) -> String {
            value.truncatingRemainder(dividingBy: 1) == 0
                ? String(Int(value))
                : String(value)
        }
}
