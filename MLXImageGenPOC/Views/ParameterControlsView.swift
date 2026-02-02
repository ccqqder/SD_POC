import SwiftUI

struct ParameterControlsView: View {
    @Environment(GenerationSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings

        VStack(spacing: 20) {
            // Steps
            parameterRow(
                label: "STEPS",
                value: "\(settings.steps)",
                content: {
                    Slider(
                        value: Binding(
                            get: { Double(settings.steps) },
                            set: { settings.steps = Int($0) }
                        ),
                        in: Double(GenerationSettings.stepsRange.lowerBound)
                            ... Double(GenerationSettings.stepsRange.upperBound),
                        step: 1
                    )
                    .tint(Theme.accent)
                }
            )

            Divider()
                .overlay(Theme.glassBorder)

            // Guidance scale
            parameterRow(
                label: "CFG SCALE",
                value: String(format: "%.1f", settings.guidanceScale),
                content: {
                    Slider(
                        value: $settings.guidanceScale,
                        in: GenerationSettings.guidanceRange
                    )
                    .tint(Theme.accent)
                }
            )

            Divider()
                .overlay(Theme.glassBorder)

            // Seed
            VStack(spacing: 10) {
                HStack {
                    Text("SEED")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(1.5)
                        .foregroundStyle(Theme.textTertiary)

                    Spacer()

                    Toggle("", isOn: $settings.useRandomSeed)
                        .labelsHidden()
                        .tint(Theme.accent)

                    Text(settings.useRandomSeed ? "RANDOM" : "FIXED")
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .tracking(1)
                        .foregroundStyle(
                            settings.useRandomSeed ? Theme.textTertiary : Theme.accent
                        )
                }

                if !settings.useRandomSeed {
                    TextField(
                        "0",
                        value: $settings.manualSeed,
                        format: .number
                    )
                    .font(.system(size: 14, design: .monospaced))
                    .foregroundStyle(Theme.textPrimary)
                    .keyboardType(.numberPad)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.radiusSm)
                            .fill(Theme.bgDeep)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.radiusSm)
                            .stroke(Theme.glassBorder, lineWidth: 1)
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.95, anchor: .top)))
                }
            }
        }
        .padding(16)
        .glassPanel()
    }

    private func parameterRow<Content: View>(
        label: String,
        value: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text(label)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(Theme.textTertiary)

                Spacer()

                Text(value)
                    .font(.system(size: 16, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.accent)
            }
            content()
        }
    }
}
