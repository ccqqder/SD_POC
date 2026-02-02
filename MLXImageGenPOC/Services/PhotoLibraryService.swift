import Photos
import UIKit

enum PhotoLibraryService {
    static func save(_ cgImage: CGImage) async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw PhotoSaveError.notAuthorized
        }

        let uiImage = UIImage(cgImage: cgImage)

        try await PHPhotoLibrary.shared().performChanges {
            PHAssetCreationRequest.creationRequestForAsset(from: uiImage)
        }
    }
}

enum PhotoSaveError: LocalizedError {
    case notAuthorized

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Photo library access is required to save images. Please enable it in Settings."
        }
    }
}
