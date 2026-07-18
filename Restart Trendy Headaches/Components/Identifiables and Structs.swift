//
//  Identifiables.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/12/26.
//
import SwiftUI

// MARK: - Symptom Import Status
struct SymptomImportStatus: Identifiable {
    let symptomId: Int
    let fileURL: URL?
    let fileName: String
    let state: State
    let validLogs: [ParsedLog]
    let rejections: [ParseResult.Rejection]
    let inserted: Int
    let skipped: Int
    
    var id: Int{ symptomId }
    
    enum State {
        case readyToUpload
        case parsing
        case completed
        case error(String)
    }
}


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

// MARK: - Fetch User's Symptoms with IDs
struct SymptomRecord: Decodable, Identifiable {
    let symptom_id: Int
    let symptom_name: String
    var id: Int { symptom_id }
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
    let symptomId: Int64?
}
