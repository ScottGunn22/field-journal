import Photos
import UIKit

/// Saves imported photos to the user's Photo Library (optional — user-configurable).
final class PhotoLibraryService {

    static let shared = PhotoLibraryService()
    private init() {}

    var authorizationStatus: PHAuthorizationStatus {
        PHPhotoLibrary.authorizationStatus(for: .addOnly)
    }

    func requestAuthorization() async -> Bool {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        return status == .authorized || status == .limited
    }

    func save(_ photo: ImportedPhoto) async throws {
        guard let data = photo.fullResData else { return }
        try await PHPhotoLibrary.shared().performChanges {
            let req = PHAssetCreationRequest.forAsset()
            req.addResource(with: .photo, data: data, options: nil)
        }
    }

    func saveAll(_ photos: [ImportedPhoto]) async {
        for photo in photos {
            try? await save(photo)
        }
    }
}
