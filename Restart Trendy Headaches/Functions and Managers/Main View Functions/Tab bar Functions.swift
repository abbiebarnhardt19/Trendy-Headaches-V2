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
    
    static func apply(theme: AppTheme) {
        let appearance = buildAppearance(for: theme)
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        
        DispatchQueue.main.async {
            refreshLiveTabBars(appearance: appearance)
        }
        
        print("🎨 Tab bar → bg: \(theme.rawValue), icon: cream (constant), bubble: waveDark")
    }
    
    // MARK: - Appearance Builder
    
    // MARK: - Appearance Builder

    private static func buildAppearance(for theme: AppTheme) -> UITabBarAppearance {
        let bgColor     = UIColor(theme.background)
        let iconColor   = UIColor(theme.waveLight)      // 👈 SAME for selected + unselected
        let bubbleColor = UIColor(theme.waveDark)       // 👈 Selection bubble
        
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = bgColor
        appearance.backgroundEffect = nil
        appearance.shadowColor = .clear
        appearance.shadowImage = UIImage()
        
        // 🎯 THE BUBBLE — this is the correct API (on UITabBarAppearance, not UITabBarItemAppearance)
        appearance.selectionIndicatorTintColor = bubbleColor
        appearance.selectionIndicatorImage = makeSelectionBubble()
        
        // Configure icon/text colors (same for both states)
        configureItem(appearance.stackedLayoutAppearance,       iconColor: iconColor)
        configureItem(appearance.inlineLayoutAppearance,        iconColor: iconColor)
        configureItem(appearance.compactInlineLayoutAppearance, iconColor: iconColor)
        
        return appearance
    }

    private static func configureItem(_ itemAppearance: UITabBarItemAppearance,
                                      iconColor: UIColor) {
        // Selected — same cream color
        itemAppearance.selected.iconColor = iconColor
        itemAppearance.selected.titleTextAttributes = [
            .foregroundColor: iconColor,
            .font: UIFont.systemFont(ofSize: 11, weight: .semibold)
        ]
        
        // Unselected — identical cream color (no color change on tap)
        itemAppearance.normal.iconColor = iconColor
        itemAppearance.normal.titleTextAttributes = [
            .foregroundColor: iconColor,
            .font: UIFont.systemFont(ofSize: 11, weight: .medium)
        ]
    }

    // MARK: - Selection Bubble Image

    /// Generates a rounded-rectangle "bubble" template image.
    /// The color is applied by UIKit via `selectionIndicatorTintColor`.
    private static func makeSelectionBubble() -> UIImage {
        let size = CGSize(width: 64, height: 48)
        let cornerRadius: CGFloat = 16
        
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { _ in
            let rect = CGRect(origin: .zero, size: size)
            let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)
            UIColor.white.setFill()   // Color doesn't matter — will be tinted
            path.fill()
        }
        // .alwaysTemplate = UIKit will tint it with selectionIndicatorTintColor
        return image.withRenderingMode(.alwaysTemplate)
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
