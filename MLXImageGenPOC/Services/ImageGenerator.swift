import CoreGraphics
import Foundation
import MLX
import StableDiffusion

struct GenerationResult: Sendable {
    let image: CGImage
    let seed: UInt64
}

struct GenerationProgress: Sendable {
    let step: Int
    let totalSteps: Int
}

actor ImageGenerator {
    private let modelManager: ModelManager

    init(modelManager: ModelManager) {
        self.modelManager = modelManager
    }

    func generate(
        prompt: String,
        negativePrompt: String = "",
        steps: Int,
        guidanceScale: Float,
        seed: UInt64,
        progressHandler: @escaping @Sendable (GenerationProgress) -> Void
    ) async throws -> GenerationResult {
        let container = try await modelManager.loadModel()
        let configuration = modelManager.configuration
        let conserveMemory = modelManager.conserveMemory

        let image: CGImage = try await container.performTwoStage { generator in
            var parameters = configuration.defaultParameters()
            parameters.prompt = prompt
            parameters.negativePrompt = negativePrompt
            parameters.steps = conserveMemory ? min(steps, 1) : steps
            parameters.cfgWeight = guidanceScale
            parameters.seed = seed
            parameters.latentSize = [64, 64] // 512x512 output

            let latents = generator.generateLatents(parameters: parameters)
            let decoder = generator.detachedDecoder()

            return (decoder, latents, parameters.steps)
        } second: { decoder, latents, totalSteps in
            var lastXt: MLXArray?
            for (i, xt) in latents.enumerated() {
                lastXt = nil
                eval(xt)
                lastXt = xt
                progressHandler(GenerationProgress(step: i + 1, totalSteps: totalSteps))
            }

            guard let lastXt else {
                throw GenerationError.noLatentsProduced
            }

            let decoded = decoder(lastXt)
            let raster = (decoded * 255).asType(.uint8).squeezed()
            return Image(raster).asCGImage()
        }

        return GenerationResult(image: image, seed: seed)
    }
}

enum GenerationError: LocalizedError {
    case noLatentsProduced

    var errorDescription: String? {
        switch self {
        case .noLatentsProduced:
            return "No image data was produced during generation."
        }
    }
}
