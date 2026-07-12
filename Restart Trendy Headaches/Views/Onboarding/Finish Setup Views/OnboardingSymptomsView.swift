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
            OnboardingSymptomsBackground()
            
            VStack(spacing: 20) {
                
                Spacer().frame(height: 60)
                
                ScrollView{
                    AppTitleText(text: "Symptoms")
                    
                    AppBodyText(text: "Add symptoms you regularly experience. You can always add more later.", size: 14, opacity: 0.7)

                    // Symptom input row
                    AddSymptomRow(text: $newSymptom, onSubmit: addSymptom)

                    //Symptom list view
                    SymptomViewList(items: symptoms, onRemove: removeSymptom)
                    
                    if let errorMessage = errorMessage { AppErrorText(text: errorMessage) }
                    
                    StyledLoadingButton( title: symptoms.isEmpty ? "Skip" : "Next", isLoading: isLoading, isDisabled: false)
                        {Task { await finishOnboarding() }}
                    
                    Spacer()
                }
                
                // Hidden navigation to main app
                // Replace navigation destination in OnboardingSymptomsView
                NavigationLink(
                    destination: OnboardingMedicationsView(),
                    isActive: $navigateToMedications,
                    label: { EmptyView() })
                .hidden()
            }
            .contentShape(Rectangle())
            .onTapGesture {  dismissKeyboard() }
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
