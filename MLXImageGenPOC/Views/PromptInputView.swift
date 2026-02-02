import SwiftUI

struct PromptInputView: View {
    @Binding var text: String
    var isDisabled: Bool = false
    @FocusState private var isFocused: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $text)
                .font(.system(size: 15))
                .foregroundStyle(Theme.textPrimary)
                .scrollContentBackground(.hidden)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .disabled(isDisabled)
                .focused($isFocused)

            if text.isEmpty {
                Text("A cinematic shot of...")
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.textTertiary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 18)
                    .allowsHitTesting(false)
            }
        }
        .frame(minHeight: 64, maxHeight: 110)
        .background(
            RoundedRectangle(cornerRadius: Theme.radiusMd)
                .fill(Theme.bgSurface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.radiusMd)
                .stroke(
                    isFocused ? Theme.accent.opacity(0.4) : Theme.glassBorder,
                    lineWidth: 1
                )
        )
        .shadow(
            color: isFocused ? Theme.accent.opacity(0.08) : .clear,
            radius: 12
        )
        .animation(.easeInOut(duration: 0.2), value: isFocused)
    }
}
