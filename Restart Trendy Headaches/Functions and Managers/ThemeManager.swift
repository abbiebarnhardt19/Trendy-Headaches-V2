//
//  ThemeManager.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI
import Combine
import Supabase

// MARK: - Available Themes
enum AppTheme: String, CaseIterable, Identifiable {
    case green, pink, blue, red, purple, orange, yellow, black
    
    var id: String { rawValue }
    
    var displayName: String {
        rawValue.capitalized
    }
    
    // Background color (dark base)
    var background: Color {
        switch self {
        case .green:  return Color(red: 0.05, green: 0.13, blue: 0.06)
        case .pink:   return Color(red: 0.18, green: 0.06, blue: 0.10)
        case .blue:   return Color(red: 0.05, green: 0.10, blue: 0.18)
        case .red:    return Color(red: 0.18, green: 0.05, blue: 0.05)
        case .purple: return Color(red: 0.12, green: 0.06, blue: 0.18)
        case .orange: return Color(red: 0.18, green: 0.10, blue: 0.04)
        case .yellow: return Color(red: 0.16, green: 0.13, blue: 0.04)
        case .black:  return Color(red: 0.05, green: 0.05, blue: 0.05)
        }
    }
    
    // Wave dark color
    var waveDark: Color {
        switch self {
        case .green:  return Color(red: 0.25, green: 0.38, blue: 0.24)
        case .pink:   return Color(red: 0.50, green: 0.22, blue: 0.32)
        case .blue:   return Color(red: 0.20, green: 0.30, blue: 0.50)
        case .red:    return Color(red: 0.55, green: 0.22, blue: 0.22)
        case .purple: return Color(red: 0.35, green: 0.22, blue: 0.50)
        case .orange: return Color(red: 0.55, green: 0.30, blue: 0.15)
        case .yellow: return Color(red: 0.50, green: 0.42, blue: 0.18)
        case .black:  return Color(red: 0.20, green: 0.20, blue: 0.20)
        }
    }
    
    // Wave light color
    var waveLight: Color {
        switch self {
        case .green:  return Color(red: 0.38, green: 0.52, blue: 0.34)
        case .pink:   return Color(red: 0.72, green: 0.40, blue: 0.55)
        case .blue:   return Color(red: 0.35, green: 0.50, blue: 0.72)
        case .red:    return Color(red: 0.75, green: 0.38, blue: 0.38)
        case .purple: return Color(red: 0.55, green: 0.38, blue: 0.72)
        case .orange: return Color(red: 0.78, green: 0.48, blue: 0.25)
        case .yellow: return Color(red: 0.72, green: 0.62, blue: 0.30)
        case .black:  return Color(red: 0.40, green: 0.40, blue: 0.40)
        }
    }
    
    // Swatch color for theme picker (vivid representative color)
    var swatch: Color {
        switch self {
        case .green:  return Color(red: 0.30, green: 0.60, blue: 0.30)
        case .pink:   return Color(red: 0.95, green: 0.55, blue: 0.70)
        case .blue:   return Color(red: 0.40, green: 0.60, blue: 0.95)
        case .red:    return Color(red: 0.85, green: 0.30, blue: 0.30)
        case .purple: return Color(red: 0.65, green: 0.40, blue: 0.85)
        case .orange: return Color(red: 0.95, green: 0.55, blue: 0.25)
        case .yellow: return Color(red: 0.95, green: 0.82, blue: 0.30)
        case .black:  return Color(red: 0.15, green: 0.15, blue: 0.15)
        }
    }
}

// MARK: - Theme Manager
@MainActor
class ThemeManager: ObservableObject {
    @Published var currentTheme: AppTheme = .green
    
    func setTheme(_ theme: AppTheme) {
        currentTheme = theme
    }
    
    // Load saved theme from Supabase
    func loadFromSupabase() async {
        do {
            guard let userId = SupabaseManager.shared.client.auth.currentUser?.id else { return }
            
            let response: [UserRecord] = try await SupabaseManager.shared.client
                .from("Users")
                .select("theme")
                .eq("user_id", value: userId)
                .execute()
                .value
            
            if let themeString = response.first?.theme,
               let theme = AppTheme(rawValue: themeString) {
                currentTheme = theme

            }
        } catch {
            print("❌ Failed to load theme: \(error)")
        }
    }
}

// Helper struct for decoding the user record
struct UserRecord: Decodable {
    let theme: String?
}

