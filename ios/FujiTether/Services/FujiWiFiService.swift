import Foundation
import UIKit

/// Polls the Fuji X100VI HTTP API over WiFi and downloads new images automatically.
///
/// The X100VI (and X-series generally) exposes an HTTP server at 192.168.0.1:8080
/// when "Wireless Communication" is enabled on the camera. The API is XML-based.
///
/// Documented endpoint summary used here:
///   GET /cgi-bin/inquiry.cgi?mode=getfilenum          -> total file count
///   GET /cgi-bin/inquiry.cgi?mode=getinfo&type=now   -> camera status XML
///   GET /cgi-bin/inquiry.cgi?mode=ls&path=<dir>      -> directory listing XML
///   GET /cgi-bin/inquiry.cgi?mode=getimage&dir=<>&file=<> -> raw image bytes
///   GET /cgi-bin/inquiry.cgi?mode=getthumb&dir=<>&file=<> -> JPEG thumbnail
@MainActor
final class FujiWiFiService: NSObject, ObservableObject {

    private let connection: CameraConnection
    private let session: URLSession
    private var pollTask: Task<Void, Never>?
    private var knownFilenames: Set<String> = []

    weak var importSession: ImportSession?
    var onPhotoReceived: ((ImportedPhoto) -> Void)?

    init(connection: CameraConnection = .defaultWiFi) {
        self.connection = connection
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)
    }

    // MARK: - Lifecycle

    func start(importSession: ImportSession) async {
        self.importSession = importSession
        importSession.state = .connecting

        guard await reachCamera() else {
            importSession.state = .failed("Camera not reachable at \(connection.host):\(connection.port). Enable Wi-Fi on the X100VI and connect iPad to the camera's network.")
            return
        }

        // Snapshot what's already on the card — we only want NEW shots
        knownFilenames = await fetchCurrentFilenames()
        importSession.state = .connected

        startPolling()
    }

    func stop() {
        pollTask?.cancel()
        pollTask = nil
        importSession?.state = .completed
    }

    func pause() {
        pollTask?.cancel()
        pollTask = nil
        importSession?.state = .paused
    }

    func resume() {
        guard importSession?.state == .paused else { return }
        startPolling()
    }

    // MARK: - Polling

    private func startPolling() {
        pollTask?.cancel()
        pollTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.checkForNewPhotos()
                try? await Task.sleep(nanoseconds: UInt64((self?.connection.pollInterval ?? 2.0) * 1_000_000_000))
            }
        }
    }

    private func checkForNewPhotos() async {
        guard let importSession else { return }

        do {
            let filenames = try await fetchFilenamesFromCamera()
            let newFilenames = filenames.subtracting(knownFilenames)

            if newFilenames.isEmpty { return }

            importSession.state = .importing
            importSession.pendingCount += newFilenames.count

            for entry in newFilenames {
                guard !Task.isCancelled else { break }
                if let photo = await downloadPhoto(filename: entry) {
                    knownFilenames.insert(entry)
                    importSession.photos.append(photo)
                    importSession.pendingCount = max(0, importSession.pendingCount - 1)
                    onPhotoReceived?(photo)
                }
            }

            importSession.state = .connected
        } catch {
            // Transient network errors are expected; log but don't fail the session
            print("[FujiWiFi] Poll error: \(error.localizedDescription)")
        }
    }

    // MARK: - Camera API

    private func reachCamera() async -> Bool {
        guard let url = connection.baseURL?.appendingPathComponent("cgi-bin/inquiry.cgi") else { return false }
        var req = URLRequest(url: url)
        req.timeoutInterval = 5
        do {
            let (_, resp) = try await session.data(for: req)
            return (resp as? HTTPURLResponse)?.statusCode != nil
        } catch {
            return false
        }
    }

    private func fetchCurrentFilenames() async -> Set<String> {
        (try? await fetchFilenamesFromCamera()) ?? []
    }

    private func fetchFilenamesFromCamera() async throws -> Set<String> {
        // 1. Get the image directory listing
        guard let base = connection.baseURL else { return [] }
        let listURL = base
            .appendingPathComponent("cgi-bin/inquiry.cgi")
            .appending(queryItems: [
                URLQueryItem(name: "mode", value: "ls"),
                URLQueryItem(name: "path", value: "/DCIM")
            ])

        let (data, _) = try await session.data(from: listURL)
        return parseFilenamesXML(data)
    }

    // Fuji returns simple XML: <LIST><FILE>DSCF0001.RAF</FILE>...</LIST>
    private func parseFilenamesXML(_ data: Data) -> Set<String> {
        let parser = FujiXMLFileListParser(data: data)
        return parser.parse()
    }

    private func downloadPhoto(filename: String) async -> ImportedPhoto? {
        guard let base = connection.baseURL else { return nil }

        // Determine subfolder (Fuji puts files in /DCIM/100_FUJI/ etc.)
        let dir = "/DCIM/100_FUJI"

        // Download thumbnail first for fast preview
        let thumbURL = base
            .appendingPathComponent("cgi-bin/inquiry.cgi")
            .appending(queryItems: [
                URLQueryItem(name: "mode",  value: "getthumb"),
                URLQueryItem(name: "dir",   value: dir),
                URLQueryItem(name: "file",  value: filename)
            ])

        async let thumbFetch = try? session.data(from: thumbURL)

        // Download full-res image
        let imageURL = base
            .appendingPathComponent("cgi-bin/inquiry.cgi")
            .appending(queryItems: [
                URLQueryItem(name: "mode",  value: "getimage"),
                URLQueryItem(name: "dir",   value: dir),
                URLQueryItem(name: "file",  value: filename)
            ])

        guard let (imageData, _) = try? await session.data(from: imageURL) else { return nil }
        let thumbData = await thumbFetch?.0

        let exif = EXIFExtractor.extract(from: imageData)

        return ImportedPhoto(
            id: UUID(),
            filename: filename,
            capturedAt: exif?.captureDate ?? Date(),
            importedAt: Date(),
            source: .wifi,
            thumbnailData: thumbData ?? makeThumbnail(from: imageData),
            fullResData: imageData,
            fileSize: Int64(imageData.count),
            exif: exif?.photoExif
        )
    }

    private func makeThumbnail(from data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let size = CGSize(width: 300, height: 300)
        return UIGraphicsImageRenderer(size: size).jpegData(withCompressionQuality: 0.7) { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

// MARK: - Simple SAX-style XML parser for Fuji file listings

private final class FujiXMLFileListParser: NSObject, XMLParserDelegate {
    private let data: Data
    private var filenames: Set<String> = []
    private var currentElement = ""
    private var currentText = ""

    init(data: Data) { self.data = data }

    func parse() -> Set<String> {
        let parser = XMLParser(data: data)
        parser.delegate = self
        parser.parse()
        return filenames
    }

    func parser(_ parser: XMLParser, didStartElement el: String, namespaceURI: String?,
                qualifiedName: String?, attributes: [String: String] = [:]) {
        currentElement = el; currentText = ""
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        currentText += string
    }

    func parser(_ parser: XMLParser, didEndElement el: String, namespaceURI: String?,
                qualifiedName: String?) {
        if currentElement == "FILE" { filenames.insert(currentText.trimmingCharacters(in: .whitespacesAndNewlines)) }
    }
}
