//
//  General Functions.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

struct WaveFunctions {
    /// Generates a sine wave path based on provided parameters
    static func createWavePath(in rect: CGRect, amplitude: CGFloat, baseline: CGFloat, phase: CGFloat, isTop: Bool) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let amp = h * amplitude
        let baseY = isTop ? h * baseline : h * (1 - baseline)
        let steps = 60

        // Start at left edge
        let startY = baseY + amp * sin(2 * .pi * (0 / CGFloat(steps)) + phase * 2 * .pi)
        path.move(to: CGPoint(x: 0, y: startY))

        // Plot sine wave points
        for i in 1...steps {
            let x = w * CGFloat(i) / CGFloat(steps)
            let y = baseY + amp * sin(2 * .pi * 1.5 * CGFloat(i) / CGFloat(steps) + phase * 2 * .pi)
            path.addLine(to: CGPoint(x: x, y: y))
        }

        // Close shape
        if isTop {
            path.addLine(to: CGPoint(x: w, y: 0))
            path.addLine(to: CGPoint(x: 0, y: 0))
        } else {
            path.addLine(to: CGPoint(x: w, y: h))
            path.addLine(to: CGPoint(x: 0, y: h))
        }

        path.closeSubpath()
        return path
    }
}

// In a shared file like ViewExtensions.swift or MedicationComponents.swift
extension View {
    func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
    }
}
