//
//  Symptom Editor View.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/11/26.
//

import SwiftUI

struct SymptomsEditorSheet: View {
@EnvironmentObject var themeManager: ThemeManager
@Environment(\.dismiss) private var dismiss

@State private var symptoms: [SymptomRecord] = []
@State private var newSymptom: String = ""
@State private var errorMessage: String? = nil
@State private var isLoading: Bool = true

// 👇 New: track which symptom the user is about to delete
@State private var symptomToDelete: SymptomRecord? = nil

var body: some View {
    NavigationStack {
        ZStack {
            themeManager.currentTheme.background.ignoresSafeArea()
            
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                AppTitleText(text: "Symptoms")
                    .padding(.top, 20)
                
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
                .padding(.horizontal, 24)
                
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(symptoms) { symptom in
                            HStack {
                                Text(symptom.symptom_name)
                                    .font(.system(size: 15))
                                    .foregroundColor(AppColors.cream)
                                Spacer()
                                Button(action: {
                                    symptomToDelete = symptom   // 👈 Triggers confirmation
                                }) {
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
                    .padding(.horizontal, 24)
                }
                
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 13))
                        .foregroundColor(AppColors.errorRed)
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
        // 👇 Confirmation dialog for delete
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
    symptoms = await OnboardingFunctions.fetchUserSymptoms()
    isLoading = false
    print("📋 Sheet loaded \(symptoms.count) symptoms")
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

// 👇 New: soft-delete via end_date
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
