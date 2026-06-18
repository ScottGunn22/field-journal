import SwiftUI
import CoreLocation

struct ImportedPhoto: Identifiable, Hashable {
    let id: UUID
    let filename: String
    let capturedAt: Date
    let importedAt: Date
    let source: ImportSource
    let thumbnailData: Data?
    let fullResData: Data?
    let fileSize: Int64
    let exif: EXIFData?
    var localAssetIdentifier: String?

    enum ImportSource: String, Codable {
        case wifi = "WiFi"
        case usb  = "USB-C"
    }

    struct EXIFData: Hashable {
        let iso: Int?
        let aperture: Double?
        let shutterSpeed: String?
        let focalLength: Double?
        let exposureCompensation: Double?
        let whiteBalance: String?
        let filmSimulation: String?
        let gpsCoordinate: CLLocationCoordinate2D?

        var apertureFStop: String? {
            guard let f = aperture else { return nil }
            return String(format: "f/%.1f", f)
        }

        // CLLocationCoordinate2D does not conform to Hashable, so provide manual impl
        static func == (lhs: EXIFData, rhs: EXIFData) -> Bool {
            lhs.iso == rhs.iso && lhs.aperture == rhs.aperture &&
            lhs.shutterSpeed == rhs.shutterSpeed && lhs.focalLength == rhs.focalLength
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(iso)
            hasher.combine(aperture)
            hasher.combine(shutterSpeed)
        }
    }

    var thumbnail: Image? {
        guard let data = thumbnailData, let ui = UIImage(data: data) else { return nil }
        return Image(uiImage: ui)
    }

    static func == (lhs: ImportedPhoto, rhs: ImportedPhoto) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
