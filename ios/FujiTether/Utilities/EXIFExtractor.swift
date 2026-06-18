import Foundation
import ImageIO
import CoreLocation

/// Extracts EXIF metadata from raw image data (JPEG or RAF).
enum EXIFExtractor {

    struct Result {
        let captureDate: Date?
        let photoExif: ImportedPhoto.EXIFData
    }

    static func extract(from data: Data) -> Result? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        else { return nil }

        let exif    = props[kCGImagePropertyExifDictionary] as? [CFString: Any]
        let tiff    = props[kCGImagePropertyTIFFDictionary] as? [CFString: Any]
        let gps     = props[kCGImagePropertyGPSDictionary]  as? [CFString: Any]
        let fuji    = props["{MakerNote}" as CFString]       as? [CFString: Any]

        let captureDate = parseDate(exif?[kCGImagePropertyExifDateTimeOriginal] as? String
                                    ?? tiff?[kCGImagePropertyTIFFDateTime] as? String)

        let iso        = (exif?[kCGImagePropertyExifISOSpeedRatings] as? [Int])?.first
        let aperture   = exif?[kCGImagePropertyExifFNumber] as? Double
        let focalLen   = exif?[kCGImagePropertyExifFocalLength] as? Double
        let expBias    = exif?[kCGImagePropertyExifExposureBiasValue] as? Double
        let shutterNum = exif?[kCGImagePropertyExifExposureTime] as? Double
        let shutterStr = shutterNum.map { formatShutter($0) }
        let wb         = parseWhiteBalance(exif?[kCGImagePropertyExifWhiteBalance] as? Int)
        let filmSim    = fuji?["FilmMode" as CFString] as? String

        let coord: CLLocationCoordinate2D? = {
            guard let lat = gps?[kCGImagePropertyGPSLatitude] as? Double,
                  let lon = gps?[kCGImagePropertyGPSLongitude] as? Double else { return nil }
            let latRef = gps?[kCGImagePropertyGPSLatitudeRef] as? String
            let lonRef = gps?[kCGImagePropertyGPSLongitudeRef] as? String
            return CLLocationCoordinate2D(
                latitude:  latRef == "S" ? -lat : lat,
                longitude: lonRef == "W" ? -lon : lon
            )
        }()

        let photoExif = ImportedPhoto.EXIFData(
            iso: iso,
            aperture: aperture,
            shutterSpeed: shutterStr,
            focalLength: focalLen,
            exposureCompensation: expBias,
            whiteBalance: wb,
            filmSimulation: filmSim,
            gpsCoordinate: coord
        )

        return Result(captureDate: captureDate, photoExif: photoExif)
    }

    // MARK: - Helpers

    private static func parseDate(_ string: String?) -> Date? {
        guard let string else { return nil }
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy:MM:dd HH:mm:ss"
        return fmt.date(from: string)
    }

    private static func formatShutter(_ seconds: Double) -> String {
        if seconds >= 1 { return String(format: "%.0fs", seconds) }
        let denom = Int((1.0 / seconds).rounded())
        return "1/\(denom)"
    }

    private static func parseWhiteBalance(_ raw: Int?) -> String? {
        switch raw {
        case 0:  return "Auto"
        case 1:  return "Daylight"
        case 2:  return "Fluorescent"
        case 3:  return "Tungsten"
        case 4:  return "Flash"
        case 9:  return "Fine Weather"
        case 10: return "Cloudy"
        case 11: return "Shade"
        default: return nil
        }
    }
}
