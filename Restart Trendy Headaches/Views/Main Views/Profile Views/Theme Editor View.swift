//
//  Theme Editor View.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/11/26.
//
import SwiftUI

struct CurrentThemePreview: View {
    @EnvironmentObject var themeManager: ThemeManager
    
    var body: some View {
        HStack(spacing: 10) {
            themeCircle(color: themeManager.currentTheme.background)
            themeCircle(color: themeManager.currentTheme.waveDark)
            themeCircle(color: themeManager.currentTheme.waveLight)
            
            Text(themeManager.currentTheme.rawValue.capitalized)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(AppColors.cream.opacity(0.85))
                .padding(.leading, 6)
            
            Spacer()
        }
    }
    
    // MARK: - Helper
    private func themeCircle(color: Color) -> some View {
        Circle()
            .fill(color)
            .frame(width: 28, height: 28)
            .overlay(
                Circle().stroke(AppColors.cream.opacity(0.6), lineWidth: 1)
            )
    }
}
