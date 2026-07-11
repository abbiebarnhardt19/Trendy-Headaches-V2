//
//  Theme Editor.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/11/26.
//
import SwiftUI

// MARK: - Theme Editor Sheet
struct ThemeEditorSheet: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss
    @State private var isSaving: Bool = false
    @State private var errorMessage: String? = nil
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                themeManager.currentTheme.background.ignoresSafeArea()
                
                SmoothWave(amplitude: 0.035, baseline: 0.13, phase: 0.4, isTop: true)
                    .fill(themeManager.currentTheme.waveDark.opacity(0.75))
                    .ignoresSafeArea()
                SmoothWave(amplitude: 0.04, baseline: 0.08, phase: 0.9, isTop: true)
                    .fill(themeManager.currentTheme.waveLight.opacity(0.85))
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    AppTitleText(text: "Choose Theme")
                        .padding(.top, 20)
                    
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(AppTheme.allCases, id: \.self) { theme in
                            ThemeSwatchButton(
                                theme: theme,
                                isSelected: themeManager.currentTheme == theme
                            ) {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    themeManager.setTheme(theme)
                                }
                                Task { await saveTheme(theme) }
                            }
                        }
                    }
                    .padding(.horizontal, 40)
                    
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.system(size: 13))
                            .foregroundColor(AppColors.errorRed)
                    }
                    
                    Spacer()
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
        }
    }
    
    private func saveTheme(_ theme: AppTheme) async {
        isSaving = true
        defer { isSaving = false }
        let result = await OnboardingFunctions.saveTheme(theme)
        if case .failure(let msg) = result {
            errorMessage = msg
        }
    }
}
