//
//  MedicationEditorSheet.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/11/26.
//
//  Unified sheet for both adding and editing medications.
//  Handles the "dosage change = new medication record" pattern automatically.
//


import SwiftUI

struct MedicationsListSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var medications: [MedicationRecord] = []
    @State private var isLoading: Bool = true
    @State private var errorMessage: String? = nil
    
    // Sheet routing
    @State private var showingAddSheet: Bool = false
    @State private var editingMedication: MedicationRecord? = nil
    @State private var medToDelete: MedicationRecord? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                themeManager.currentTheme.background.ignoresSafeArea()
                
                SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                    .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    AppTitleText(text: "Medications")
                        .padding(.top, 20)
                    
                    ScrollView {
                        VStack(spacing: 10) {
                            if medications.isEmpty && !isLoading {
                                VStack(spacing: 8) {
                                    Image(systemName: "pills")
                                        .font(.system(size: 36, weight: .light))
                                        .foregroundColor(AppColors.cream.opacity(0.6))
                                    Text("No medications yet")
                                        .font(.system(size: 15))
                                        .foregroundColor(AppColors.cream.opacity(0.75))
                                }
                                .padding(.top, 40)
                            } else {
                                ForEach(medications) { med in
                                    Button(action: { editingMedication = med }) {
                                        MedicationRow(medication: med) {
                                            medToDelete = med
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.system(size: 13))
                            .foregroundColor(AppColors.errorRed)
                            .padding(.horizontal, 24)
                    }
                    
                    StyledActionButton(title: "Add Medication") {
                        showingAddSheet = true
                    }
                    .padding(.bottom, 20)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(AppColors.cream)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task {
                await loadMedications()
            }
            .sheet(isPresented: $showingAddSheet) {
                MedicationFormSheet(mode: .add) {
                    Task { await loadMedications() }
                }
                .environmentObject(themeManager)
            }
            .sheet(item: $editingMedication) { med in
                MedicationFormSheet(mode: .edit(med)) {
                    Task { await loadMedications() }
                }
                .environmentObject(themeManager)
            }
            .confirmationDialog(
                medToDelete.map { "Stop taking \"\($0.medication_name)\"?" } ?? "",
                isPresented: Binding(
                    get: { medToDelete != nil },
                    set: { if !$0 { medToDelete = nil } }
                ),
                titleVisibility: .visible,
                presenting: medToDelete
            ) { med in
                Button("Stop Taking", role: .destructive) {
                    Task { await endMedication(med) }
                }
                Button("Cancel", role: .cancel) {
                    medToDelete = nil
                }
            } message: { _ in
                Text("Your past logs for this medication will be preserved, but it won't appear in new entries.")
            }
        }
    }
    
    // MARK: - Data
    private func loadMedications() async {
        isLoading = true
        medications = await MedicationFunctions.fetchMedications()
        isLoading = false
    }
    
    private func endMedication(_ med: MedicationRecord) async {
        guard let id = med.medication_id else { return }
        let result = await MedicationFunctions.endMedication(id: id)
        switch result {
        case .success:
            medToDelete = nil
            await loadMedications()
        case .failure(let msg):
            errorMessage = "Couldn't stop tracking: \(msg)"
            medToDelete = nil
        }
    }
}


