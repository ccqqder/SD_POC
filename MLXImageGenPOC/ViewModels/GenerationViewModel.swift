import CoreGraphics
import SwiftUI

enum GenerationState: Equatable {
    case idle
    case generating(step: Int, totalSteps: Int)
    case completed(seed: UInt64)
    case error(String)

    var isGenerating: Bool {
        if case .generating = self { return true }
        return false
    }
}

@Observable @MainActor
final class GenerationViewModel {
    var prompt: String = ""
    var generationState: GenerationState = .idle
    var generatedImage: CGImage?
    var lastUsedPrompt: String = ""
    var lastUsedSeed: UInt64 = 0
    var showAdvancedControls: Bool = false
    var showResultOverlay: Bool = false
    var savedToPhotos: Bool = false

    private let imageGenerator: ImageGenerator

    init(imageGenerator: ImageGenerator) {
        self.imageGenerator = imageGenerator
    }

    func generate(settings: GenerationSettings) {
        guard !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard !generationState.isGenerating else { return }

        let currentPrompt = prompt
        let seed = settings.seed
        let steps = settings.steps
        let guidance = settings.guidanceScale

        generationState = .generating(step: 0, totalSteps: steps)
        generatedImage = nil
        savedToPhotos = false

        Task {
            do {
                let result = try await imageGenerator.generate(
                    prompt: currentPrompt,
                    steps: steps,
                    guidanceScale: guidance,
                    seed: seed
                ) { [weak self] progress in
                    Task { @MainActor in
                        self?.generationState = .generating(
                            step: progress.step,
                            totalSteps: progress.totalSteps
                        )
                    }
                }

                generatedImage = result.image
                lastUsedPrompt = currentPrompt
                lastUsedSeed = result.seed
                generationState = .completed(seed: result.seed)
            } catch {
                generationState = .error(error.localizedDescription)
            }
        }
    }

    func saveToPhotos() {
        guard let image = generatedImage else { return }
        Task {
            do {
                try await PhotoLibraryService.save(image)
                savedToPhotos = true
            } catch {
                generationState = .error(error.localizedDescription)
            }
        }
    }

    func copyPromptToClipboard() {
        UIPasteboard.general.string = lastUsedPrompt
    }
}
