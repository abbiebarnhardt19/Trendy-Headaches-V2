//
//  Reusable Components.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

// MARK: - App Color Palette
// Centralized colors so you can tweak the theme in one place
struct AppColors {
    static let background = Color(red: 0.05, green: 0.13, blue: 0.06)
    static let cream = Color(red: 0.88, green: 0.86, blue: 0.80)
    static let darkGreenText = Color(red: 0.10, green: 0.20, blue: 0.11)
    static let waveDark = Color(red: 0.25, green: 0.38, blue: 0.24)
    static let waveLight = Color(red: 0.38, green: 0.52, blue: 0.34)
    static let errorRed = Color(red: 0.95, green: 0.70, blue: 0.65)
}

// MARK: - Styled Navigation Button
// A reusable cream-colored pill button that navigates to any destination view
struct StyledNavigationButton<Destination: View>: View {
    let title: String
    let destination: Destination

    var body: some View {
        NavigationLink(destination: destination) {
            Text(title)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(AppColors.darkGreenText)
                .frame(width: 200, height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(AppColors.cream)
                )
        }
        .buttonStyle(.plain) 
    }
}

// MARK: - Styled Action Button
// Same styling as the navigation button but for actions (not navigation)
struct StyledActionButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(AppColors.darkGreenText)
                .frame(width: 200, height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(AppColors.cream)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - App Title Text
// The signature serif headline style used on title screens
struct AppTitleText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 42, weight: .light, design: .serif))
            .foregroundColor(AppColors.cream)
            .multilineTextAlignment(.center)
            .lineSpacing(6)
            .padding(.bottom, 32)
    }
}

// MARK: - Body Text
// Standard body text style for paragraphs and labels
struct AppBodyText: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 16, weight: .regular))
            .foregroundColor(AppColors.cream)
            .multilineTextAlignment(.center)
    }
}


// MARK: - Styled Input Field
struct StyledField: View {
    let label: String
    @Binding var text: String
    let prompt: String
    let isSecure: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(AppColors.cream.opacity(0.85))
                .padding(.horizontal, 36)

            Group {
                if isSecure {
                    SecureField(prompt, text: $text)
                        .textContentType(.oneTimeCode)
                } else {
                    TextField(prompt, text: $text)
                }
            }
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
            .padding(.horizontal, 36)
        }
    }
}

// MARK: - Styled Loading Button
struct StyledLoadingButton: View {
    let title: String
    let isLoading: Bool
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: AppColors.darkGreenText))
                } else {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.darkGreenText)
                }
            }
            .frame(width: 240, height: 50)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(AppColors.cream)
                    .opacity(isDisabled ? 0.6 : 1.0)
            )
        }
        .disabled(isLoading || isDisabled)
        .buttonStyle(.plain) 
    }
}

struct AppErrorText: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundColor(AppColors.errorRed)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 36)
    }
}

// MARK: - Destructive Confirmation Dialog

struct DestructiveConfirmationModifier: ViewModifier {
    @Binding var isPresented: Bool
    let title: String
    let message: String?
    let confirmLabel: String
    let onConfirm: () -> Void
    
    func body(content: Content) -> some View {
        content.confirmationDialog(
            title,
            isPresented: $isPresented,
            titleVisibility: .visible
        ) {
            Button(confirmLabel, role: .destructive) {
                onConfirm()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            if let message = message {
                Text(message)
            }
        }
    }
}

extension View {
    func destructiveConfirmation(
        isPresented: Binding<Bool>,
        title: String,
        message: String? = nil,
        confirmLabel: String,
        onConfirm: @escaping () -> Void
    ) -> some View {
        modifier(DestructiveConfirmationModifier(
            isPresented: isPresented,
            title: title,
            message: message,
            confirmLabel: confirmLabel,
            onConfirm: onConfirm
        ))
    }
}

struct InstructionalSubtitle: View {
    let text: String
    var fontSize: CGFloat = 13
    var horizontalPadding: CGFloat = 30
    
    init(_ text: String, fontSize: CGFloat = 13, horizontalPadding: CGFloat = 30) {
        self.text = text
        self.fontSize = fontSize
        self.horizontalPadding = horizontalPadding
    }
    
    var body: some View {
        Text(text)
            .font(.system(size: fontSize))
            .foregroundColor(AppColors.cream)
            .opacity(0.8)
            .padding(.horizontal, horizontalPadding)
            .multilineTextAlignment(.center)
    }
}

struct EmptyStateView: View {
    var icon: String? = nil
    let heading: String
    var subtitle: String? = nil
    var iconSize: CGFloat = 44
    
    var body: some View {
        VStack(spacing: 12) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: iconSize, weight: .light))
                    .foregroundColor(AppColors.cream.opacity(0.6))
            }
            
            Text(heading)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(AppColors.cream)
                .multilineTextAlignment(.center)
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(AppColors.cream.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
        }
    }
}

