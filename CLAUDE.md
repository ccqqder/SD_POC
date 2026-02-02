# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

MLX Image Gen POC — a native iOS app that runs Stable Diffusion (SDXL Turbo, 4-bit quantized) entirely on-device using Apple's MLX Swift framework. Target devices: iPhone 15 Pro / iPhone 16 (8GB RAM). The goal is to verify that text-to-image generation is feasible on iPhone with near-real-time latency.

## Architecture

```
SwiftUI Views → GenerationViewModel → MLX Context (GPU)
                                        ├── HuggingFace Hub Loader (model download)
                                        ├── CLIP Text Encoder
                                        ├── UNet (4-bit quantized denoising)
                                        └── VAE Decoder → UIImage → Photo Library
```

- **Language:** Swift 5.9+
- **UI:** SwiftUI (iOS target)
- **Inference:** mlx-swift + StableDiffusion pipeline from mlx-swift-examples
- **Model:** `mlx-community/sdxl-turbo-4bit` (~2-3 GB, 1-4 step generation)

## Key Dependencies

- [mlx-swift](https://github.com/ml-explore/mlx-swift) — Apple's MLX framework for Swift
- [mlx-swift-examples](https://github.com/ml-explore/mlx-swift-examples) — Reference StableDiffusion pipeline (`Libraries/StableDiffusion`, `Applications/StableDiffusionApp`)

## Build & Run

```bash
# Open project in Xcode
open SD_POC.xcodeproj
# or if using workspace:
open SD_POC.xcworkspace
```

- Build target: iOS device (iPhone 15 Pro or later recommended)
- Xcode 15+ required for Swift 5.9 and MLX Swift compatibility
- Simulator is NOT suitable for MLX GPU inference — always test on physical device

## App Screens

1. **Model Setup** — First-launch download of SDXL Turbo 4-bit from Hugging Face Hub with progress indicator
2. **Canvas** — Main generation UI: prompt input, generate button, parameter sliders (steps 1-4, guidance 0.0-2.0, seed)
3. **Result Overlay** — Full-resolution image view with share/save/copy-prompt actions

## Development Notes

- **OOM crashes:** Reduce resolution from 1024x1024 to 512x512 if device runs out of memory
- **Thermal throttling:** Device gets hot during generation; consider cooldown between generations
- **Model path:** For POC, model ID is hardcoded to `mlx-community/sdxl-turbo-4bit`
- **Alternative model:** `mlx-community/StableDiffusion-XL-lightning-4bit` if Turbo 4-bit is unavailable
