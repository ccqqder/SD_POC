import Foundation

@Observable
final class GenerationSettings {
    var steps: Int = 2
    var guidanceScale: Float = 0.0
    var useRandomSeed: Bool = true
    var manualSeed: UInt64 = 0

    var seed: UInt64 {
        useRandomSeed ? UInt64.random(in: 0 ..< UInt64.max) : manualSeed
    }

    static let stepsRange = 1 ... 4
    static let guidanceRange: ClosedRange<Float> = 0.0 ... 2.0
}
