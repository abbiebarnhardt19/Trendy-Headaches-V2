//
//  ThemeManager.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI
import Combine
import Supabase


extension Color {
    /// Initialize a Color from a hex string like "#1A2B3C" or "1A2B3C"
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        
        let r, g, b, a: UInt64
        switch hex.count {
        case 3: // RGB (12-bit) e.g. "F0A"
            (r, g, b, a) = ((int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17, 255)
        case 6: // RGB (24-bit) e.g. "FF00AA"
            (r, g, b, a) = (int >> 16, int >> 8 & 0xFF, int & 0xFF, 255)
        case 8: // ARGB (32-bit) e.g. "FFFF00AA" with alpha
            (r, g, b, a) = (int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF, int >> 24)
        default:
            (r, g, b, a) = (0, 0, 0, 255) // Fallback: black
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Available Themes
enum AppTheme: String, CaseIterable, Identifiable {
    case red, green, blue, purple, pink, black
    
    var id: String { rawValue }
    
    var displayName: String {
        rawValue.capitalized
    }

    
    // Background color (dark base)
    var background: Color {
        switch self {
        case .red:    return Color(hex: "#370107")
        case .green:  return Color(hex: "#0D2110")
        case .blue:   return Color(hex: "#0D1A2E")
        case .purple: return Color(hex: "#1F0F2E")
        case .pink:   return Color(hex: "#2E0F1A")
        case .black:  return Color(hex: "#0D0D0D")
        }
    }
    
    // Wave dark color
    var waveDark: Color {
        switch self {
        case .red:    return Color(hex: "8e0103")
        case .green:  return Color(hex: "#40613D")
        case .blue:   return Color(hex: "#334D80")
        case .purple: return Color(hex: "#593880")
        case .pink:   return Color(hex: "#803852")
        case .black:  return Color(hex: "#333333")
        }
    }
    
    // Wave light color
    var waveLight: Color {
        switch self {
        case .red:    return Color(hex: "#8b2828")
        case .green:  return Color(hex: "#618557")
        case .blue:   return Color(hex: "#5980B8")
        case .purple: return Color(hex: "#8C61B8")
        case .pink:   return Color(hex: "#B8668C")
        case .black:  return Color(hex: "#666666")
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

