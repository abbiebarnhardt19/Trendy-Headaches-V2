//
//  Shapes.swift
//  Restart Trendy Headaches
//
//  Created by Abigail Barnhardt on 6/27/26.
//

import SwiftUI

// MARK: - Smooth Sine Wave Shape
// Reusable wave shape — calls into WaveFunctions for the math
struct SmoothWave: Shape {
    var amplitude: CGFloat
    var baseline: CGFloat
    var phase: CGFloat
    var isTop: Bool

    func path(in rect: CGRect) -> Path {
        return WaveFunctions.createWavePath(
            in: rect,
            amplitude: amplitude,
            baseline: baseline,
            phase: phase,
            isTop: isTop
        )
    }
}
