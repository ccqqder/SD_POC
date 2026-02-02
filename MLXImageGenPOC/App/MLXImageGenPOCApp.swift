import SwiftUI

@main
struct MLXImageGenPOCApp: App {
    @State private var appState = AppState()
    @State private var settings = GenerationSettings()
    @State private var generationViewModel: GenerationViewModel

    private let modelManager: ModelManager

    init() {
        let manager = ModelManager()
        self.modelManager = manager
        let generator = ImageGenerator(modelManager: manager)
        self._generationViewModel = State(initialValue: GenerationViewModel(imageGenerator: generator))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.isModelReady {
                    CanvasView(viewModel: generationViewModel)
                } else {
                    ModelSetupView(modelManager: modelManager)
                }
            }
            .environment(appState)
            .environment(settings)
            .preferredColorScheme(.dark)
        }
    }
}
