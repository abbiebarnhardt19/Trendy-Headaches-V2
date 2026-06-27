import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack {
                    // Deep forest green background
                    Color(red: 0.05, green: 0.13, blue: 0.06)
                        .ignoresSafeArea()

                    // --- TOP WAVES (3 layered, gradual) ---

                    // Top wave layer 1 — deepest, darkest, widest reach
                    SmoothWave(
                        amplitude: 0.04,
                        baseline: 0.22,
                        phase: 0.0,
                        isTop: true
                    )
                    .fill(Color(red: 0.20, green: 0.32, blue: 0.20).opacity(0.75))

                    // Top wave layer 2 — medium
                    SmoothWave(
                        amplitude: 0.05,
                        baseline: 0.17,
                        phase: 0.5,
                        isTop: true
                    )
                    .fill(Color(red: 0.30, green: 0.44, blue: 0.28).opacity(0.80))

                    // Top wave layer 3 — lightest, shortest reach
                    SmoothWave(
                        amplitude: 0.035,
                        baseline: 0.11,
                        phase: 1.0,
                        isTop: true
                    )
                    .fill(Color(red: 0.42, green: 0.56, blue: 0.38).opacity(0.85))

                    // --- BOTTOM WAVES (3 layered, gradual) ---

                    // Bottom wave layer 1 — deepest, darkest, widest reach
                    SmoothWave(
                        amplitude: 0.04,
                        baseline: 0.22,
                        phase: 0.5,
                        isTop: false
                    )
                    .fill(Color(red: 0.20, green: 0.32, blue: 0.20).opacity(0.75))

                    // Bottom wave layer 2 — medium
                    SmoothWave(
                        amplitude: 0.05,
                        baseline: 0.17,
                        phase: 0.0,
                        isTop: false
                    )
                    .fill(Color(red: 0.30, green: 0.44, blue: 0.28).opacity(0.80))

                    // Bottom wave layer 3 — lightest, shortest reach
                    SmoothWave(
                        amplitude: 0.035,
                        baseline: 0.11,
                        phase: 0.75,
                        isTop: false
                    )
                    .fill(Color(red: 0.42, green: 0.56, blue: 0.38).opacity(0.85))

                    // --- CENTER CONTENT ---
                    VStack(spacing: 18) {
                        Spacer()

                        Text("Trendy\nHeadaches")
                            .font(.system(size: 42, weight: .light, design: .serif))
                            .foregroundColor(Color(red: 0.88, green: 0.86, blue: 0.80))
                            .multilineTextAlignment(.center)
                            .lineSpacing(6)
                            .padding(.bottom, 32)

                        NavigationLink(destination: LoginView()) {
                            Text("Sign In")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(Color(red: 0.10, green: 0.20, blue: 0.11))
                                .frame(width: 200, height: 48)
                                .background(
                                    RoundedRectangle(cornerRadius: 24)
                                        .fill(Color(red: 0.88, green: 0.86, blue: 0.80))
                                )
                        }

                        NavigationLink(destination: CreateAccountView()) {
                            Text("Sign Up")
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(Color(red: 0.10, green: 0.20, blue: 0.11))
                                .frame(width: 200, height: 48)
                                .background(
                                    RoundedRectangle(cornerRadius: 24)
                                        .fill(Color(red: 0.88, green: 0.86, blue: 0.80))
                                )
                        }

                        Spacer()
                    }
                }
            }
            .ignoresSafeArea()
            .navigationBarHidden(true)
        }
    }
}

// MARK: - Smooth Sine Wave Shape
// Generates a true sine wave with adjustable amplitude, baseline, and phase
// `isTop = true` fills upward to top of screen, `false` fills downward to bottom
struct SmoothWave: Shape {
    var amplitude: CGFloat   // wave height as fraction of total height (e.g. 0.05)
    var baseline: CGFloat    // distance from top/bottom edge as fraction of height
    var phase: CGFloat       // horizontal shift (0.0 to 1.0+) for layering variety
    var isTop: Bool          // true = fills toward top, false = fills toward bottom

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let amp = h * amplitude
        let baseY = isTop ? h * baseline : h * (1 - baseline)
        let steps = 60  // more steps = smoother wave

        // Start at left edge at the wave baseline
        let startY = baseY + amp * sin(2 * .pi * (0 / CGFloat(steps)) + phase * 2 * .pi)
        path.move(to: CGPoint(x: 0, y: startY))

        // Plot sine wave points across width
        for i in 1...steps {
            let x = w * CGFloat(i) / CGFloat(steps)
            // 1.5 full sine cycles across screen for gentle rolling hills feel
            let y = baseY + amp * sin(2 * .pi * 1.5 * CGFloat(i) / CGFloat(steps) + phase * 2 * .pi)
            path.addLine(to: CGPoint(x: x, y: y))
        }

        // Close shape by going to the top or bottom edge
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

#Preview {
    ContentView()
}
