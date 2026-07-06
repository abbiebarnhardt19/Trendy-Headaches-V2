//
//  Theme Swatch Button View.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/6/26.
//

import SwiftUI

// MARK: - Theme Swatch Button
struct ThemeSwatchButton: View {
    let theme: AppTheme
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // The main color circle (using the theme's background color)
                Circle()
                    .fill(theme.background)
                    .frame(width: 80, height: 80)
                    // The constant cream border
                    .overlay(
                        Circle()
                            .stroke(AppColors.cream.opacity(0.8), lineWidth: 2)
                    )
                
                // Selection indicator
                if isSelected {
                    
                    // Checkmark
                    Image(systemName: "checkmark")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(AppColors.cream)
                }
            }
        }
        .buttonStyle(.plain)
    }
}
