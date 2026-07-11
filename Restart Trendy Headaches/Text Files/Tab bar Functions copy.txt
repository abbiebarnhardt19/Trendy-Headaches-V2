//
//  TabBarAppearance.swift
//  Restart Trendy Headaches
//
//  Handles UIKit tab bar styling based on the current app theme.
//

import SwiftUI
import UIKit

enum TabBarAppearance {
    
    // MARK: - Public API
    
    /// Applies the given theme to all tab bars — both future instances and live ones.
    static func apply(theme: AppTheme) {
        let appearance = buildAppearance(for: theme)
        
        // Set defaults for future tab bars
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        
        // Force-refresh any live tab bars already on screen
        DispatchQueue.main.async {
            refreshLiveTabBars(appearance: appearance)
        }
        
        print("🎨 Tab bar → bg: \(theme.rawValue), active: waveDark, inactive: waveLight")
    }
    
    // MARK: - Appearance Builder
    
    private static func buildAppearance(for theme: AppTheme) -> UITabBarAppearance {
        let bgColor       = UIColor(theme.background)
        let selectedColor = UIColor(theme.waveDark)   // Active indicator
        let normalColor   = UIColor(theme.waveLight)  // Inactive icons/text
        
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = bgColor
        appearance.backgroundEffect = nil       // Kill translucent blur
        appearance.shadowColor = .clear         // Remove top hairline
        appearance.shadowImage = UIImage()      // Extra safety
        
        // Configure all three layout modes
        configureItem(appearance.stackedLayoutAppearance,       selected: selectedColor, normal: normalColor)
        configureItem(appearance.inlineLayoutAppearance,        selected: selectedColor, normal: normalColor)
        configureItem(appearance.compactInlineLayoutAppearance, selected: selectedColor, normal: normalColor)
        
        return appearance
    }
    
    private static func configureItem(_ itemAppearance: UITabBarItemAppearance,
                                      selected: UIColor,
                                      normal: UIColor) {
        // Selected state
        itemAppearance.selected.iconColor = selected
        itemAppearance.selected.titleTextAttributes = [
            .foregroundColor: selected,
            .font: UIFont.systemFont(ofSize: 11, weight: .semibold)
        ]
        
        // Unselected state
        itemAppearance.normal.iconColor = normal
        itemAppearance.normal.titleTextAttributes = [
            .foregroundColor: normal,
            .font: UIFont.systemFont(ofSize: 11, weight: .medium)
        ]
    }
    
    // MARK: - Live Refresh
    
    private static func refreshLiveTabBars(appearance: UITabBarAppearance) {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .forEach { window in
                walkAndUpdate(window.rootViewController, appearance: appearance)
            }
    }
    
    private static func walkAndUpdate(_ vc: UIViewController?, appearance: UITabBarAppearance) {
        guard let vc = vc else { return }
        
        if let tabBarVC = vc as? UITabBarController {
            tabBarVC.tabBar.standardAppearance = appearance
            tabBarVC.tabBar.scrollEdgeAppearance = appearance
            tabBarVC.tabBar.setNeedsLayout()
            tabBarVC.tabBar.layoutIfNeeded()
        }
        
        vc.children.forEach { walkAndUpdate($0, appearance: appearance) }
        
        if let presented = vc.presentedViewController {
            walkAndUpdate(presented, appearance: appearance)
        }
    }
}
