import SwiftUI

// MARK: - Dark Forge Design System
// A cinematic, instrument-panel aesthetic for on-device AI generation.

enum Theme {

    // MARK: - Color Palette

    /// Deep background gradient anchors
    static let bgDeep = Color(red: 0.06, green: 0.06, blue: 0.10)
    static let bgMid = Color(red: 0.09, green: 0.09, blue: 0.14)
    static let bgSurface = Color(red: 0.12, green: 0.12, blue: 0.17)

    /// Warm amber accent — the "forge glow"
    static let accent = Color(red: 0.96, green: 0.72, blue: 0.26)
    static let accentMuted = Color(red: 0.96, green: 0.72, blue: 0.26).opacity(0.6)
    static let accentGlow = Color(red: 1.0, green: 0.78, blue: 0.36)

    /// Text hierarchy
    static let textPrimary = Color.white.opacity(0.92)
    static let textSecondary = Color.white.opacity(0.55)
    static let textTertiary = Color.white.opacity(0.30)

    /// Status
    static let success = Color(red: 0.30, green: 0.85, blue: 0.55)
    static let error = Color(red: 0.95, green: 0.35, blue: 0.35)

    /// Glass panel
    static let glassFill = Color.white.opacity(0.05)
    static let glassBorder = Color.white.opacity(0.08)

    // MARK: - Spacing

    static let radiusSm: CGFloat = 10
    static let radiusMd: CGFloat = 16
    static let radiusLg: CGFloat = 24

    // MARK: - Background Gradient

    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [bgDeep, bgMid, bgDeep],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var meshOverlay: some View {
        ZStack {
            // Subtle radial glow in upper area
            RadialGradient(
                colors: [
                    Color(red: 0.15, green: 0.12, blue: 0.25).opacity(0.4),
                    Color.clear,
                ],
                center: .topTrailing,
                startRadius: 50,
                endRadius: 400
            )
            // Warm glow near bottom
            RadialGradient(
                colors: [
                    accent.opacity(0.06),
                    Color.clear,
                ],
                center: .bottomLeading,
                startRadius: 20,
                endRadius: 350
            )
        }
        .ignoresSafeArea()
    }
}

// MARK: - Reusable View Modifiers

struct GlassPanelModifier: ViewModifier {
    var cornerRadius: CGFloat = Theme.radiusMd

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Theme.glassFill)
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(.ultraThinMaterial)
                            .environment(\.colorScheme, .dark)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Theme.glassBorder, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}

extension View {
    func glassPanel(cornerRadius: CGFloat = Theme.radiusMd) -> some View {
        modifier(GlassPanelModifier(cornerRadius: cornerRadius))
    }
}

// MARK: - Animated Gradient Background

struct AnimatedBackground: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            Theme.meshOverlay

            // Slow-moving noise shimmer
            GeometryReader { geo in
                Canvas { context, size in
                    // Subtle grain overlay
                    for _ in 0 ..< 120 {
                        let x = CGFloat.random(in: 0 ..< size.width)
                        let y = CGFloat.random(in: 0 ..< size.height)
                        let opacity = Double.random(in: 0.01 ... 0.04)
                        context.fill(
                            Path(CGRect(x: x, y: y, width: 1.5, height: 1.5)),
                            with: .color(.white.opacity(opacity))
                        )
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Ring Progress

struct RingProgress: View {
    var progress: Double
    var lineWidth: CGFloat = 6
    var size: CGFloat = 120

    @State private var animatedProgress: Double = 0

    var body: some View {
        ZStack {
            // Track
            Circle()
                .stroke(Theme.glassBorder, lineWidth: lineWidth)
                .frame(width: size, height: size)

            // Fill
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AngularGradient(
                        colors: [Theme.accent, Theme.accentGlow, Theme.accent],
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))
                .shadow(color: Theme.accentGlow.opacity(0.5), radius: 8)
        }
        .onChange(of: progress) { _, newValue in
            withAnimation(.easeInOut(duration: 0.3)) {
                animatedProgress = newValue
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.3)) {
                animatedProgress = progress
            }
        }
    }
}

// MARK: - Pulsing Glow

struct PulsingGlow: ViewModifier {
    var color: Color = Theme.accent
    var radius: CGFloat = 12
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .shadow(
                color: color.opacity(isPulsing ? 0.6 : 0.2),
                radius: isPulsing ? radius : radius / 2
            )
            .onAppear {
                withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
    }
}

extension View {
    func pulsingGlow(color: Color = Theme.accent, radius: CGFloat = 12) -> some View {
        modifier(PulsingGlow(color: color, radius: radius))
    }
}
