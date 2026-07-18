//
//  Profile Components.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/11/26.
//
//  Reusable components specific to the Profile page and its sheets.
//

import SwiftUI

// MARK: - Profile Section Card
/// A tappable card used on the profile page for sections like
/// Theme, Symptoms, Medications, and Import Logs.
/// Displays an icon, title, optional count badge, chevron, and custom content.
struct ProfileSectionCard<Content: View>: View {
    let title: String
    let icon: String
    var count: Int? = nil
    let action: () -> Void
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.cream)
                    
                    Text(title)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(AppColors.cream)
                    
                    if let count = count {
                        Text("\(count)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(AppColors.darkGreenText)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                Capsule().fill(AppColors.cream.opacity(0.85))
                            )
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppColors.cream.opacity(0.6))
                }
                
                content()
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(AppColors.cream.opacity(0.15), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}


struct ProfileSummaryText: View {
    let text: String
    
    init(_ text: String) {
        self.text = text
    }
    
    var body: some View {
        Text(text)
            .font(.system(size: 14))
            .foregroundColor(AppColors.cream.opacity(0.75))
            .lineLimit(2)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct PillLabel: View {
    let text: String
    var fontSize: CGFloat = 11
    var fontWeight: Font.Weight = .semibold
    var textColor: Color = AppColors.cream
    var background: Color = Color.black.opacity(0.4)
    var horizontalPadding: CGFloat = 6
    var verticalPadding: CGFloat = 2
    
    var body: some View {
        Text(text)
            .font(.system(size: fontSize, weight: fontWeight))
            .foregroundColor(textColor)
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .background(
                Capsule().fill(background)
            )
    }
}


struct ProfileHaloMenu: View {
    @EnvironmentObject var themeManager: ThemeManager
    
    var isDisabled: Bool = false
    let onLogOut: () -> Void
    let onDeleteAccount: () -> Void
    let onViewPolicy: () -> Void
    
    @State private var isExpanded: Bool = false
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Dim background when expanded
                if isExpanded {
                    Color.black.opacity(0.35)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                                isExpanded = false
                            }
                        }
                        .transition(.opacity)
                }
                
                // Halo buttons arranged in an arc around the bottom-right FAB
                ZStack {
                    haloButton(icon: "rectangle.portrait.and.arrow.right", label: "Log Out",
                               tint: themeManager.currentTheme.waveDark, angle: 180) {collapseThen(onLogOut)}
                    
                    haloButton(icon: "trash.fill", label: "Delete", tint: themeManager.currentTheme.waveDark,
                               angle: 225 ) { collapseThen(onDeleteAccount)}
                    
                    haloButton(icon: "doc.text.fill", label: "Policy",
                               tint: themeManager.currentTheme.waveDark, angle: 270 ) {collapseThen(onViewPolicy)}
                }
                .position(x: geo.size.width - 44, y: geo.size.height - 44)
                
                // The main FAB
                Button(action: {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                        isExpanded.toggle()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(AppColors.cream)
                            .frame(width: 60, height: 60)
                            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                        
                        Image(systemName: isExpanded ? "xmark" : "gearshape.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(themeManager.currentTheme.waveDark)
                            .rotationEffect(.degrees(isExpanded ? 90 : 0))
                    }
                }
                .buttonStyle(.plain)
                .position(x: geo.size.width - 44, y: geo.size.height - 54)
                .disabled(isDisabled)
            }
        }
    }
    
    // MARK: - Individual Halo Button
    @ViewBuilder
    private func haloButton(
        icon: String,
        label: String,
        tint: Color,
        angle: Double,
        action: @escaping () -> Void
    ) -> some View {
        let radius: CGFloat = 115
        let radians = angle * .pi / 180
        let offsetX = cos(radians) * radius
        let offsetY = sin(radians) * radius
        
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(tint)
                        .frame(width: 52, height: 52)
                        .shadow(color: .black.opacity(0.25), radius: 6, x: 0, y: 3)
                        .overlay(
                            Circle().stroke(AppColors.cream.opacity(0.4), lineWidth: 1)
                        )
                    
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(AppColors.cream)
                }
                
                PillLabel(text: label)
            }
        }
        .buttonStyle(.plain)
        .offset(x: isExpanded ? offsetX : 0, y: isExpanded ? offsetY : 0)
        .opacity(isExpanded ? 1 : 0)
        .scaleEffect(isExpanded ? 1 : 0.3)
        .animation(.spring(response: 0.45, dampingFraction: 0.7), value: isExpanded)
    }
    
    // MARK: - Helpers
    private func collapseThen(_ action: @escaping () -> Void) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            isExpanded = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            action()
        }
    }
}
