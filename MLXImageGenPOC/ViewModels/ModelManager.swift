import Foundation
import MLX
import StableDiffusion

actor ModelManager {
    let configuration = StableDiffusionConfiguration.presetSDXLTurbo
    private var container: ModelContainer<TextToImageGenerator>?
    private var loadConfiguration = LoadConfiguration(float16: true, quantize: false)
    let conserveMemory: Bool

    init() {
        let memoryLimit = Memory.memoryLimit
        self.conserveMemory = memoryLimit < 8 * 1024 * 1024 * 1024

        if conserveMemory {
            loadConfiguration.quantize = true
            Memory.cacheLimit = 1 * 1024 * 1024
            Memory.memoryLimit = 3 * 1024 * 1024 * 1024
        } else {
            Memory.cacheLimit = 256 * 1024 * 1024
        }
    }

    func downloadModel(progressHandler: @escaping @Sendable (Double) -> Void) async throws {
        try await configuration.download { progress in
            progressHandler(progress.fractionCompleted)
        }
    }

    func loadModel() async throws -> ModelContainer<TextToImageGenerator> {
        if let container {
            return container
        }

        let container = try ModelContainer<TextToImageGenerator>.createTextToImageGenerator(
            configuration: configuration,
            loadConfiguration: loadConfiguration
        )

        await container.setConserveMemory(conserveMemory)

        try await container.perform { model in
            if !self.conserveMemory {
                model.ensureLoaded()
            }
        }

        if !conserveMemory {
            self.container = container
        }

        return container
    }
}
