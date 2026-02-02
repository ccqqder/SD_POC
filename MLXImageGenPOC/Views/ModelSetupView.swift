import SwiftUI

struct ModelSetupView: View {
    let modelManager: ModelManager
    @Environment(AppState.self) private var appState
    @State private var logoScale: CGFloat = 0.5
    @State private var logoOpacity: CGFloat = 0
    @State private var titleOffset: CGFloat = 20
    @State private var titleOpacity: CGFloat = 0
    @State private var contentOpacity: CGFloat = 0
    @State private var pulsePhase: CGFloat = 0

    var body: some View {
        ZStack {
            AnimatedBackground()

            VStack(spacing: 0) {
                Spacer()

                // Logo mark
                ZStack {
                    // Outer glow ring
                    Circle()
                        .stroke(Theme.accent.opacity(0.15), lineWidth: 1)
                        .frame(width: 110, height: 110)
                        .scaleEffect(1.0 + pulsePhase * 0.08)

                    Circle()
                        .fill(Theme.glassFill)
                        .frame(width: 90, height: 90)
                        .overlay(
                            Circle()
                                .stroke(Theme.glassBorder, lineWidth: 1)
                        )

                    Image(systemName: "sparkles")
                        .font(.system(size: 36, weight: .light))
                        .foregroundStyle(Theme.accent)
                        .shadow(color: Theme.accentGlow.opacity(0.4), radius: 8)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                Spacer().frame(height: 28)

                // Title
                VStack(spacing: 8) {
                    Text("MLX IMAGE GEN")
                        .font(.system(size: 28, weight: .bold, design: .default))
                        .tracking(3)
                        .foregroundStyle(Theme.textPrimary)

                    Text("SDXL TURBO \u{00B7} ON-DEVICE")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .tracking(2)
                        .foregroundStyle(Theme.textTertiary)
                }
                .offset(y: titleOffset)
                .opacity(titleOpacity)

                Spacer().frame(height: 56)

                // Status content
                statusContent
                    .opacity(contentOpacity)

                Spacer()

                // Action area
                actionButton
                    .opacity(contentOpacity)
                    .padding(.bottom, 40)
            }
            .padding(.horizontal, 32)
        }
        .preferredColorScheme(.dark)
        .task {
            await animateEntrance()
            await setupModel()
        }
    }

    private func animateEntrance() async {
        withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }

        try? await Task.sleep(for: .milliseconds(200))

        withAnimation(.easeOut(duration: 0.6)) {
            titleOffset = 0
            titleOpacity = 1.0
        }

        try? await Task.sleep(for: .milliseconds(300))

        withAnimation(.easeOut(duration: 0.5)) {
            contentOpacity = 1.0
        }

        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
            pulsePhase = 1.0
        }
    }

    @ViewBuilder
    private var statusContent: some View {
        switch appState.modelStatus {
        case .notDownloaded:
            VStack(spacing: 12) {
                ProgressView()
                    .tint(Theme.textTertiary)
                Text("PREPARING")
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(Theme.textTertiary)
            }

        case .downloading(let progress):
            VStack(spacing: 20) {
                RingProgress(progress: progress, lineWidth: 5, size: 100)
                    .overlay(
                        VStack(spacing: 2) {
                            Text("\(Int(progress * 100))")
                                .font(.system(size: 28, weight: .light, design: .monospaced))
                                .foregroundStyle(Theme.textPrimary)
                            Text("%")
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundStyle(Theme.textTertiary)
                        }
                    )

                VStack(spacing: 6) {
                    Text("DOWNLOADING MODEL")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(Theme.textSecondary)

                    Text("One-time download \u{00B7} ~6 GB")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }

        case .downloaded:
            statusBadge(
                icon: "checkmark",
                text: "DOWNLOAD COMPLETE",
                color: Theme.success
            )

        case .loading:
            VStack(spacing: 20) {
                // Spinning loader
                ZStack {
                    Circle()
                        .stroke(Theme.glassBorder, lineWidth: 4)
                        .frame(width: 60, height: 60)

                    Circle()
                        .trim(from: 0, to: 0.3)
                        .stroke(Theme.accent, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(pulsePhase * 360))
                }

                VStack(spacing: 6) {
                    Text("LOADING INTO MEMORY")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(Theme.textSecondary)

                    Text("Preparing neural networks...")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            .onAppear {
                withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                    pulsePhase = 1.0
                }
            }

        case .ready:
            statusBadge(
                icon: "checkmark",
                text: "MODEL READY",
                color: Theme.success
            )

        case .error(let message):
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Theme.error.opacity(0.15))
                        .frame(width: 56, height: 56)
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(Theme.error)
                }

                VStack(spacing: 6) {
                    Text("SOMETHING WENT WRONG")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(Theme.error)

                    Text(message)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textTertiary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                }
            }
        }
    }

    private func statusBadge(icon: String, text: String, color: Color) -> some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 56, height: 56)
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(color)
            }

            Text(text)
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .tracking(1.5)
                .foregroundStyle(color)
        }
    }

    @ViewBuilder
    private var actionButton: some View {
        if case .error = appState.modelStatus {
            Button {
                Task { await setupModel() }
            } label: {
                Text("RETRY")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(Theme.bgDeep)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.radiusSm)
                            .fill(Theme.accent)
                    )
                    .shadow(color: Theme.accentGlow.opacity(0.3), radius: 12, y: 4)
            }
        }
    }

    private func setupModel() async {
        do {
            appState.modelStatus = .downloading(progress: 0)

            try await modelManager.downloadModel { progress in
                Task { @MainActor in
                    appState.modelStatus = .downloading(progress: progress)
                }
            }

            appState.modelStatus = .loading

            _ = try await modelManager.loadModel()

            appState.modelStatus = .ready
        } catch {
            appState.modelStatus = .error(error.localizedDescription)
        }
    }
}
