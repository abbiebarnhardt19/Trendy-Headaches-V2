//
//  OnboardingSymptomsView.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

struct OnboardingSymptomsView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var appState: AppState
    
    @State private var symptoms: [String] = []
    @State private var newSymptom: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    @State private var navigateToMedications: Bool = false
    
    var body: some View {
        ZStack {
            themeManager.currentTheme.background.ignoresSafeArea()
            
            // --- WAVES ---
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.2, isTop: true)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.7, isTop: true)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.5, isTop: false)
                .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                .ignoresSafeArea()
            
            SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.1, isTop: false)
                .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Spacer().frame(height: 60)
                ScrollView{
                    AppTitleText(text: "Symptoms")
                    
                    AppBodyText(text: "Add symptoms you regularly experience. You can always add more later.")
                        .font(.system(size: 14))
                        .opacity(0.8)
                        .padding(.horizontal, 36)
                    
                    // Symptom input row
                    HStack(spacing: 8) {
                        TextField("", text: $newSymptom, prompt: Text("e.g. Migraine").foregroundColor(AppColors.cream.opacity(0.4)))
                            .foregroundColor(AppColors.cream)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.white.opacity(0.08))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(AppColors.cream.opacity(0.25), lineWidth: 1)
                                    )
                            )
                            .onSubmit { addSymptom() }
                        
                        Button(action: addSymptom) {
                            Image(systemName: "plus")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(AppColors.darkGreenText)
                                .frame(width: 48, height: 48)
                                .background(Circle().fill(AppColors.cream))
                        }
                        .buttonStyle(.plain)
                        .disabled(newSymptom.trimmingCharacters(in: .whitespaces).isEmpty)
                        .opacity(newSymptom.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1.0)
                    }
                    .padding(.horizontal, 36)
                    .padding(.top, 20)
                    
                    // List of added symptoms
                    VStack(spacing: 8) {
                        ForEach(symptoms, id: \.self) { symptom in
                            HStack {
                                Text(symptom)
                                    .font(.system(size: 15))
                                    .foregroundColor(AppColors.cream)
                                
                                Spacer()
                                
                                Button(action: { removeSymptom(symptom) }) {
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
                    .padding(.horizontal, 36)
                    .padding(.top, 20)
                    
                    
                    
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.system(size: 13))
                            .foregroundColor(AppColors.errorRed)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 36)
                    }
                    
                    StyledLoadingButton(
                        title: symptoms.isEmpty ? "Skip" : "Next",
                        isLoading: isLoading,
                        isDisabled: false
                    ) {
                        Task { await finishOnboarding() }
                    }
                    .padding(.top, 30)
                    
                    Spacer()
                }
                
                // Hidden navigation to main app
                // Replace navigation destination in OnboardingSymptomsView
                NavigationLink(
                    destination: OnboardingMedicationsView(),
                    isActive: $navigateToMedications,
                    label: { EmptyView() }
                )
                .hidden()
            }
            .contentShape(Rectangle())      // 👈 ADD THIS
            .onTapGesture {                  // 👈 ADD THIS
                hideKeyboard()
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
    
    private func addSymptom() {
        let trimmed = newSymptom.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !symptoms.contains(trimmed) else { return }
        withAnimation {
            symptoms.append(trimmed)
            newSymptom = ""
        }
    }
    
    private func removeSymptom(_ symptom: String) {
        withAnimation {
            symptoms.removeAll { $0 == symptom }
        }
    }
    
    private func finishOnboarding() async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        
        let result = await OnboardingFunctions.saveSymptoms(symptoms)
        
        switch result {
        case .success:

            navigateToMedications = true
        case .failure(let message):
            errorMessage = "Couldn't save symptoms: \(message)"
        }
    }
}

#Preview {
    OnboardingSymptomsView()
        .environmentObject(AppState())
        .environmentObject(ThemeManager())
}
