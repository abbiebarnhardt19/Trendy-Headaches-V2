//
//  Halo Button View.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 7/11/26.
//

import SwiftUI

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
                        tint: Color.red.opacity(0.85), angle: 180) {collapseThen(onLogOut)}
                    
                    haloButton(icon: "trash.fill", label: "Delete", tint: Color.red.opacity(0.95),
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
                            .foregroundColor(AppColors.darkGreenText)
                            .rotationEffect(.degrees(isExpanded ? 90 : 0))
                    }
                }
                .buttonStyle(.plain)
                .position(x: geo.size.width - 44, y: geo.size.height - 44)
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
        let radius: CGFloat = 95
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
