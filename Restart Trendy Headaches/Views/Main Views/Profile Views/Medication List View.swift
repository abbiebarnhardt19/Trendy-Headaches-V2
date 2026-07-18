import SwiftUI

struct MedicationsListSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss
    
    // Preview injection
    var previewMedications: [MedicationRecord]? = nil
    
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
                MedicationListViewBackground()
                
                VStack(spacing: 0) {
                    Spacer().frame(height: 70)
                    
                    if isLoading {
                        
                        Spacer()
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.cream))
                        Spacer()
                        
                    } else {
                        ScrollView {
                            VStack(spacing: 16) {
                                AppTitleText(text: "Medications", bottomPadding:0)

                                AppInfoCard( icon: "pills.fill", title: "Manage Your Meds",  description: "**Tap** any medication to edit it, or use the button below to add a new one. Use the delete button to stop tracking.")
                                
                                // 4. Medication List / Empty State
                                if medications.isEmpty {
                                    EmptyStateView(
                                        icon: "pills",
                                        heading: "No medications added yet",
                                        iconSize: 40
                                    )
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
                                
                                // 5. Use Secondary Action Button inside the list to match Onboarding
                                AppSecondaryActionButton(
                                    icon: "plus.circle.fill",
                                    title: "Add Medication",
                                    action: { showingAddSheet = true }
                                )
                                
                                if let errorMessage = errorMessage {
                                    AppErrorText(text: errorMessage)
                                }
                            }
                            .padding(.horizontal, 32) // 6. Match Onboarding Padding
                            .padding(.bottom, 40)
                        }
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 17, weight: .semibold))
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
        
        if let previewMeds = previewMedications {
            medications = previewMeds
            isLoading = false
            return
        }
        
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

// MARK: - Previews
#Preview("With Medications") {
    MedicationsListSheet(previewMedications: [ MedicationRecord(medication_id: 1, user_id: nil, medication_name: "Ibuprofen", dosage_number: 400,  dosage_unit: "mg",  medication_type: "emergency",  max_frequency: 3, max_frequency_unit: "day", start_date: "2026-01-01", end_date: nil, symptom_id: nil ) ])
    .environmentObject(ThemeManager())
}

#Preview("Empty State") {
    MedicationsListSheet(previewMedications: [])
        .environmentObject(ThemeManager())
}
