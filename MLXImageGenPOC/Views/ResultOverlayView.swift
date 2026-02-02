import SwiftUI

struct ResultOverlayView: View {
    let image: CGImage
    let prompt: String
    let seed: UInt64
    let onSave: () -> Void
    let onCopyPrompt: () -> Void
    let savedToPhotos: Bool

    @Environment(\.dismiss) private var dismiss
    @State private var currentZoom: CGFloat = 1.0
    @State private var totalZoom: CGFloat = 1.0
    @State private var imageOpacity: CGFloat = 0
    @State private var controlsOpacity: CGFloat = 0
    @State private var copiedPrompt = false

    var body: some View {
        ZStack {
            // Background
            Color.black.ignoresSafeArea()

            // Subtle ambient glow from the image
            SwiftUI.Image(image, scale: 1.0, label: Text(""))
                .resizable()
                .aspectRatio(contentMode: .fill)
                .blur(radius: 80)
                .opacity(0.15)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 36, height: 36)
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }

                    Spacer()

                    ShareLink(
                        item: SwiftUI.Image(image, scale: 1.0, label: Text("Generated image")),
                        preview: SharePreview(
                            "Generated Image",
                            image: SwiftUI.Image(image, scale: 1.0, label: Text("Generated image"))
                        )
                    ) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.1))
                                .frame(width: 36, height: 36)
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .opacity(controlsOpacity)

                Spacer()

                // Zoomable image
                SwiftUI.Image(image, scale: 1.0, label: Text("Generated image"))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .scaleEffect(currentZoom * totalZoom)
                    .gesture(
                        MagnifyGesture()
                            .onChanged { value in
                                currentZoom = value.magnification
                            }
                            .onEnded { value in
                                totalZoom *= value.magnification
                                totalZoom = max(1.0, min(totalZoom, 5.0))
                                currentZoom = 1.0
                            }
                    )
                    .onTapGesture(count: 2) {
                        withAnimation(.spring(response: 0.3)) {
                            totalZoom = 1.0
                        }
                    }
                    .padding(.horizontal, 16)
                    .opacity(imageOpacity)

                Spacer()

                // Bottom info panel
                VStack(spacing: 16) {
                    // Prompt
                    VStack(spacing: 6) {
                        Text(prompt)
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.65))
                            .lineLimit(2)
                            .multilineTextAlignment(.center)

                        Text("SEED \(seed)")
                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                            .tracking(1)
                            .foregroundStyle(.white.opacity(0.3))
                    }

                    // Action buttons
                    HStack(spacing: 16) {
                        actionButton(
                            icon: savedToPhotos ? "checkmark" : "arrow.down.to.line",
                            label: savedToPhotos ? "SAVED" : "SAVE",
                            isActive: savedToPhotos,
                            action: onSave
                        )
                        .disabled(savedToPhotos)

                        actionButton(
                            icon: copiedPrompt ? "checkmark" : "doc.on.doc",
                            label: copiedPrompt ? "COPIED" : "PROMPT",
                            isActive: copiedPrompt,
                            action: {
                                onCopyPrompt()
                                withAnimation {
                                    copiedPrompt = true
                                }
                                Task {
                                    try? await Task.sleep(for: .seconds(2))
                                    withAnimation {
                                        copiedPrompt = false
                                    }
                                }
                            }
                        )
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
                .opacity(controlsOpacity)
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .onAppear {
            withAnimation(.easeOut(duration: 0.4)) {
                imageOpacity = 1.0
            }
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
                controlsOpacity = 1.0
            }
        }
    }

    private func actionButton(
        icon: String,
        label: String,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                Text(label)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .tracking(1)
            }
            .foregroundStyle(isActive ? Theme.success : .white.opacity(0.75))
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(isActive ? Theme.success.opacity(0.15) : Color.white.opacity(0.08))
                    .overlay(
                        Capsule()
                            .stroke(
                                isActive ? Theme.success.opacity(0.3) : Color.white.opacity(0.1),
                                lineWidth: 1
                            )
                    )
            )
        }
    }
}
