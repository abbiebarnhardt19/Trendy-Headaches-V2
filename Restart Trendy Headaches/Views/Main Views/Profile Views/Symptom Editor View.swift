import SwiftUI

struct SymptomsEditorSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var symptoms: [SymptomRecord] = []
    @State private var newSymptom: String = ""
    @State private var errorMessage: String? = nil
    @State private var isLoading: Bool = true
    @State private var symptomToDelete: SymptomRecord? = nil
    
    var previewSymptoms: [SymptomRecord]? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                SymptomListViewBackground()
                
                VStack(spacing: 0) {
                    // 1. Match Onboarding Top Spacing
                    Spacer().frame(height: 90)
                    
                    if isLoading {
                        Spacer()
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: AppColors.cream))
                        Spacer()
                    } else {
                        ScrollView {
                            VStack(spacing: 20) {
                                // 2. Title
                                AppTitleText(text: "Symptoms")
                                
                                // 3. Info Card (matches Onboarding pattern)
                                AppInfoCard(
                                    icon: "waveform.path.ecg",
                                    title: "Manage Your Symptoms",
                                    description: "Add the symptoms you want to monitor. Tap the **X** to stop tracking a symptom — your past data will be preserved."
                                )
                                
                                // 4. Add Symptom Input
                                HStack {
                                    TextField("Add a symptom", text: $newSymptom)
                                        .padding(12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color.white.opacity(0.1))
                                        )
                                        .foregroundColor(AppColors.cream)
                                    
                                    Button(action: addSymptom) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 32))
                                            .foregroundColor(AppColors.cream)
                                    }
                                    .buttonStyle(.plain)
                                    .disabled(newSymptom.trimmingCharacters(in: .whitespaces).isEmpty)
                                }
                                
                                // 5. Symptom List / Empty State
                                if symptoms.isEmpty {
                                    EmptyStateView(
                                        icon: "waveform.path.ecg",
                                        heading: "No symptoms yet",
                                        subtitle: "Add your first symptom above to start tracking.",
                                        iconSize: 38
                                    )
                                    .padding(.top, 20)
                                } else {
                                    VStack(spacing: 10) {
                                        ForEach(symptoms) { symptom in
                                            HStack {
                                                Text(symptom.symptom_name)
                                                    .font(.system(size: 15))
                                                    .foregroundColor(AppColors.cream)
                                                Spacer()
                                                Button(action: { symptomToDelete = symptom }) {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .font(.system(size: 20))
                                                        .foregroundColor(AppColors.cream.opacity(0.6))
                                                }
                                                .buttonStyle(.plain)
                                            }
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 12)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(Color.white.opacity(0.08))
                                            )
                                        }
                                    }
                                }
                                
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
                        .foregroundColor(AppColors.cream)
                        .padding(.horizontal, 10)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .task {
                await loadSymptoms()
            }
            .confirmationDialog(
                symptomToDelete.map { "Stop tracking \"\($0.symptom_name)\"?" } ?? "",
                isPresented: Binding(
                    get: { symptomToDelete != nil },
                    set: { if !$0 { symptomToDelete = nil } }
                ),
                titleVisibility: .visible,
                presenting: symptomToDelete
            ) { symptom in
                Button("Stop Tracking", role: .destructive) {
                    Task { await endSymptom(symptom) }
                }
                Button("Cancel", role: .cancel) {
                    symptomToDelete = nil
                }
            } message: { _ in
                Text("Your past logs for this symptom will be preserved, but it won't appear in new entries.")
            }
        }
    }
    
    // MARK: - Data
    private func loadSymptoms() async {
        isLoading = true
        
        if let preview = previewSymptoms {
            symptoms = preview
            isLoading = false
            return
        }
        
        symptoms = await OnboardingFunctions.fetchUserSymptoms()
        isLoading = false
    }
    
    private func addSymptom() {
        let trimmed = newSymptom.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        newSymptom = ""
        
        Task {
            let result = await OnboardingFunctions.saveSymptoms([trimmed])
            if case .failure(let msg) = result {
                errorMessage = msg
                newSymptom = trimmed
            } else {
                await loadSymptoms()
                errorMessage = nil
            }
        }
    }
    
    private func endSymptom(_ symptom: SymptomRecord) async {
        let result = await OnboardingFunctions.endSymptom(symptomId: symptom.symptom_id)
        switch result {
        case .success:
            symptomToDelete = nil
            await loadSymptoms()
            errorMessage = nil
        case .failure(let msg):
            errorMessage = "Couldn't stop tracking: \(msg)"
            symptomToDelete = nil
        }
    }
}

// MARK: - Previews
#Preview("Populated") {
    SymptomsEditorSheet(previewSymptoms: [
        SymptomRecord(symptom_id: 1, symptom_name: "Migraine"),
        SymptomRecord(symptom_id: 2, symptom_name: "Nausea"),
        SymptomRecord(symptom_id: 3, symptom_name: "Fatigue")
    ])
    .environmentObject(ThemeManager())
}

#Preview("Empty State") {
    SymptomsEditorSheet(previewSymptoms: [])
        .environmentObject(ThemeManager())
}
