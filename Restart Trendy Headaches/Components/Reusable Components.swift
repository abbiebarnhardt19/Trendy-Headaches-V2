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
                        .fill(AppColors.cream.opacity(0.8))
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
    var bottomPadding: CGFloat = 22

    var body: some View {
        Text(text)
            .font(.system(size: 42, weight: .light, design: .serif))
            .foregroundColor(AppColors.cream)
            .multilineTextAlignment(.center)
            .lineSpacing(6)
            .padding(.bottom, bottomPadding)
    }
}

// MARK: - Body Text
// Standard body text style for paragraphs and labels
struct AppBodyText: View {
    let text: String
    var size: CGFloat = 16
    var weight: Font.Weight = .regular
    var opacity: Double = 1.0
    var alignment: TextAlignment = .center
    var horizontalPadding: CGFloat = 36
    
    var body: some View {
        Text(text)
            .font(.system(size: size, weight: weight))
            .foregroundColor(AppColors.cream.opacity(opacity))
            .multilineTextAlignment(alignment)
            .padding(.horizontal, horizontalPadding)
    }
}


// MARK: - Styled Input Field
struct StyledField: View {
    let label: String?
    @Binding var text: String
    let prompt: String
    let isSecure: Bool
    var horizontalPadding: CGFloat = 16
    var verticalPadding: CGFloat = 14
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let label = label {
                Text(label)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(AppColors.cream.opacity(0.85))
                    .padding(.horizontal, horizontalPadding)
            }
            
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
            .padding(.vertical, verticalPadding)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(AppColors.cream.opacity(0.25), lineWidth: 1)
                    )
            )
            .padding(.horizontal, horizontalPadding)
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
        .padding(.top, 10)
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
        .padding(.vertical, 30)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(AppColors.cream.opacity(0.15), lineWidth: 1)
                )
            )
    }
}

struct AppLinkText: View {
    let text: String
    var size: CGFloat = 13
    var weight: Font.Weight = .medium
    var opacity: Double = 0.80
    
    var body: some View {
        Text(text)
            .font(.system(size: size, weight: weight))
            .foregroundColor(AppColors.cream.opacity(opacity))
            .underline()
    }
}

struct AppNavigationLink<Destination: View>: View {
    let text: String
    let destination: Destination
    var size: CGFloat = 13
    var weight: Font.Weight = .medium
    var opacity: Double = 0.80
    
    init(
        text: String,
        size: CGFloat = 13,
        weight: Font.Weight = .medium,
        opacity: Double = 0.80,
        @ViewBuilder destination: () -> Destination
    ) {
        self.text = text
        self.size = size
        self.weight = weight
        self.opacity = opacity
        self.destination = destination()
    }
    
    var body: some View {
        NavigationLink(destination: destination) {
            AppLinkText(text: text, size: size, weight: weight, opacity: opacity)
        }
        .buttonStyle(.plain)
        .padding(.top, 10)
    }
}

struct AppInfoCard: View {
    let icon: String
    let title: String
    let description: String
    var iconSize: CGFloat = 18
    var titleSize: CGFloat = 14
    var descriptionSize: CGFloat = 13
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: iconSize))
                    .foregroundColor(AppColors.cream)
                
                Text(title)
                    .font(.system(size: titleSize, weight: .bold))
                    .foregroundColor(AppColors.cream)
            }
            
            Text(.init(description))
                .font(.system(size: descriptionSize))
                .foregroundColor(AppColors.cream.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(AppColors.cream.opacity(0.15), lineWidth: 1)
                )
        )
    }
}

struct AppSecondaryActionButton: View {
    let icon: String
    let title: String
    let action: () -> Void
    var iconSize: CGFloat = 16
    var titleSize: CGFloat = 15
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: iconSize))
                Text(title)
                    .font(.system(size: titleSize, weight: .semibold))
            }
            .foregroundColor(AppColors.cream)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(AppColors.cream.opacity(0.15), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}



