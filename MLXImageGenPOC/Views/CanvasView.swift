import SwiftUI

struct CanvasView: View {
    @Bindable var viewModel: GenerationViewModel
    @Environment(GenerationSettings.self) private var settings
    @State private var appeared = false

    var body: some View {
        ZStack {
            AnimatedBackground()

            VStack(spacing: 0) {
                // Top bar
                topBar
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                // Image area
                imageArea
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                Spacer(minLength: 16)

                // Bottom controls
                ScrollView {
                    controlPanel
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                }
                .scrollDismissesKeyboard(.interactively)
                .scrollIndicators(.hidden)
            }
        }
        .preferredColorScheme(.dark)
        .onTapGesture {
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil, from: nil, for: nil
            )
        }
        .fullScreenCover(isPresented: $viewModel.showResultOverlay) {
            if let image = viewModel.generatedImage {
                ResultOverlayView(
                    image: image,
                    prompt: viewModel.lastUsedPrompt,
                    seed: viewModel.lastUsedSeed,
                    onSave: { viewModel.saveToPhotos() },
                    onCopyPrompt: { viewModel.copyPromptToClipboard() },
                    savedToPhotos: viewModel.savedToPhotos
                )
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) {
                appeared = true
            }
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 8) {
            // Status indicator
            HStack(spacing: 6) {
                Circle()
                    .fill(Theme.success)
                    .frame(width: 6, height: 6)
                    .shadow(color: Theme.success.opacity(0.5), radius: 4)

                Text("READY")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(Theme.textTertiary)
            }

            Spacer()

            // Model badge
            Text("SDXL TURBO")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .tracking(1)
                .foregroundStyle(Theme.accent.opacity(0.7))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(Theme.accent.opacity(0.1))
                        .overlay(
                            Capsule().stroke(Theme.accent.opacity(0.15), lineWidth: 1)
                        )
                )
        }
        .padding(.vertical, 8)
    }

    // MARK: - Image Area

    private var imageArea: some View {
        ZStack {
            // Canvas frame
            RoundedRectangle(cornerRadius: Theme.radiusLg)
                .fill(Theme.bgSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: Theme.radiusLg)
                        .stroke(Theme.glassBorder, lineWidth: 1)
                )

            if let image = viewModel.generatedImage {
                SwiftUI.Image(image, scale: 1.0, label: Text("Generated image"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.radiusLg - 4))
                    .padding(4)
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    .onTapGesture {
                        viewModel.showResultOverlay = true
                    }
            } else if case .generating(let step, let totalSteps) = viewModel.generationState {
                generatingOverlay(step: step, totalSteps: totalSteps)
            } else {
                // Empty state
                VStack(spacing: 12) {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 32, weight: .light))
                        .foregroundStyle(Theme.textTertiary)
                    Text("Describe something to create")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .opacity(appeared ? 1 : 0)
    }

    private func generatingOverlay(step: Int, totalSteps: Int) -> some View {
        VStack(spacing: 24) {
            RingProgress(
                progress: totalSteps > 0 ? Double(step) / Double(totalSteps) : 0,
                lineWidth: 4,
                size: 72
            )
            .overlay(
                Text("\(step)/\(totalSteps)")
                    .font(.system(size: 14, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.textSecondary)
            )

            VStack(spacing: 4) {
                Text("GENERATING")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(Theme.accent)

                Text("Denoising latent space...")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
    }

    // MARK: - Control Panel

    private var controlPanel: some View {
        VStack(spacing: 14) {
            // Prompt input
            PromptInputView(
                text: $viewModel.prompt,
                isDisabled: viewModel.generationState.isGenerating
            )

            // Generate button
            Button {
                viewModel.generate(settings: settings)
            } label: {
                HStack(spacing: 10) {
                    if viewModel.generationState.isGenerating {
                        ProgressView()
                            .controlSize(.small)
                            .tint(Theme.bgDeep)
                    } else {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 14))
                    }
                    Text(viewModel.generationState.isGenerating ? "GENERATING" : "GENERATE")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .tracking(1.5)
                }
                .foregroundStyle(Theme.bgDeep)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: Theme.radiusSm)
                        .fill(
                            viewModel.generationState.isGenerating
                                ? Theme.accentMuted
                                : Theme.accent
                        )
                )
                .shadow(
                    color: viewModel.generationState.isGenerating
                        ? Color.clear
                        : Theme.accentGlow.opacity(0.3),
                    radius: 16, y: 4
                )
            }
            .disabled(
                viewModel.generationState.isGenerating
                    || viewModel.prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            )

            // Advanced toggle
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    viewModel.showAdvancedControls.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 12))
                    Text("PARAMETERS")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(1.5)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                        .rotationEffect(.degrees(viewModel.showAdvancedControls ? 180 : 0))
                }
                .foregroundStyle(Theme.textTertiary)
                .padding(.vertical, 8)
            }

            if viewModel.showAdvancedControls {
                ParameterControlsView()
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            // Error message
            if case .error(let message) = viewModel.generationState {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 12))
                    Text(message)
                        .font(.system(size: 12))
                        .lineLimit(2)
                }
                .foregroundStyle(Theme.error)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: Theme.radiusSm)
                        .fill(Theme.error.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: Theme.radiusSm)
                                .stroke(Theme.error.opacity(0.2), lineWidth: 1)
                        )
                )
            }
        }
    }
}
