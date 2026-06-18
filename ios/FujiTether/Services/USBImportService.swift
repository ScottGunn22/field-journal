import Foundation
import ImageCaptureCore
import UIKit

/// Handles tethered import from the Fuji X100VI via USB-C using Apple's ImageCaptureCore framework.
///
/// When a camera is connected via USB-C, ICDeviceBrowser discovers it automatically.
/// New files are downloaded to the app's sandboxed import directory, then wrapped
/// as ImportedPhoto objects and forwarded to the active ImportSession.
@MainActor
final class USBImportService: NSObject, ObservableObject {

    @Published var discoveredCameras: [ICCameraDevice] = []
    @Published var connectedCamera: ICCameraDevice?

    private let browser = ICDeviceBrowser()
    private var importDirectory: URL

    weak var importSession: ImportSession?
    var onPhotoReceived: ((ImportedPhoto) -> Void)?

    // Tracks files already known at session start to avoid re-importing
    private var knownFileUUIDs: Set<String> = []
    private var pendingDownloads: [String: ICCameraFile] = [:]

    override init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        importDirectory = docs.appendingPathComponent("FujiImports", isDirectory: true)
        try? FileManager.default.createDirectory(at: importDirectory, withIntermediateDirectories: true)
        super.init()
        browser.delegate = self
        browser.browsedDeviceTypeMask = ICDeviceTypeMaskCamera
    }

    // MARK: - Lifecycle

    func start(importSession: ImportSession) {
        self.importSession = importSession
        importSession.state = .connecting
        browser.start()
    }

    func stop() {
        browser.stop()
        connectedCamera?.requestCloseSession()
        connectedCamera = nil
        importSession?.state = .completed
    }

    // MARK: - Internal

    private func openSession(for camera: ICCameraDevice) {
        camera.delegate = self
        camera.requestOpenSession()
    }

    private func snapshotExistingFiles(_ camera: ICCameraDevice) {
        let files = camera.mediaFiles ?? []
        knownFileUUIDs = Set(files.compactMap { $0.uuidString })
    }

    private func downloadFile(_ file: ICCameraFile) {
        importSession?.pendingCount += 1
        pendingDownloads[file.uuidString ?? UUID().uuidString] = file

        let options: [ICDownloadOption: Any] = [
            ICDownloadsDirectoryURL: importDirectory,
            ICDeleteAfterSuccessfulDownload: false,
            ICOverwrite: true
        ]

        connectedCamera?.requestDownloadFile(file, options: options,
                                              downloadDelegate: self,
                                              didDownloadSelector: #selector(didDownload(_:error:options:contextInfo:)),
                                              contextInfo: nil)
    }

    @objc private func didDownload(_ file: ICCameraFile, error: Error?,
                                   options: [AnyHashable: Any]?, contextInfo: UnsafeMutableRawPointer?) {
        importSession?.pendingCount = max(0, (importSession?.pendingCount ?? 1) - 1)

        guard error == nil,
              let url = options?[ICSavedFilename] as? URL ?? options?[ICDownloadsDirectoryURL] as? URL else {
            print("[USB] Download failed: \(error?.localizedDescription ?? "unknown")")
            return
        }

        Task { @MainActor [weak self] in
            guard let self else { return }
            if let photo = await buildPhoto(from: url, file: file) {
                importSession?.photos.append(photo)
                onPhotoReceived?(photo)
            }
        }
    }

    private func buildPhoto(from url: URL, file: ICCameraFile) async -> ImportedPhoto? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let exif = EXIFExtractor.extract(from: data)
        let thumb = makeThumbnail(from: data)

        return ImportedPhoto(
            id: UUID(),
            filename: file.name ?? url.lastPathComponent,
            capturedAt: file.creationDate ?? exif?.captureDate ?? Date(),
            importedAt: Date(),
            source: .usb,
            thumbnailData: thumb,
            fullResData: data,
            fileSize: Int64(data.count),
            exif: exif?.photoExif
        )
    }

    private func makeThumbnail(from data: Data) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let size = CGSize(width: 300, height: 300)
        return UIGraphicsImageRenderer(size: size).jpegData(withCompressionQuality: 0.75) { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }
}

// MARK: - ICDeviceBrowserDelegate

extension USBImportService: ICDeviceBrowserDelegate {
    nonisolated func deviceBrowser(_ browser: ICDeviceBrowser, didAdd device: ICDevice, moreComing: Bool) {
        guard let camera = device as? ICCameraDevice else { return }
        Task { @MainActor [weak self] in
            self?.discoveredCameras.append(camera)
            // Auto-connect to the first Fuji camera found
            if self?.connectedCamera == nil && camera.name?.contains("FUJI") == true {
                self?.openSession(for: camera)
            }
        }
    }

    nonisolated func deviceBrowser(_ browser: ICDeviceBrowser, didRemove device: ICDevice, moreGoing: Bool) {
        guard let camera = device as? ICCameraDevice else { return }
        Task { @MainActor [weak self] in
            self?.discoveredCameras.removeAll { $0 === camera }
            if self?.connectedCamera === camera {
                self?.connectedCamera = nil
                self?.importSession?.state = .failed("Camera disconnected. Reconnect the USB-C cable.")
            }
        }
    }
}

// MARK: - ICCameraDeviceDelegate

extension USBImportService: ICCameraDeviceDelegate {
    nonisolated func cameraDevice(_ camera: ICCameraDevice, didAdd items: [ICCameraItem]) {
        Task { @MainActor [weak self] in
            guard let self, importSession != nil else { return }
            let newFiles = items
                .compactMap { $0 as? ICCameraFile }
                .filter { !self.knownFileUUIDs.contains($0.uuidString ?? "") }
                .filter { $0.name?.uppercased().hasSuffix(".RAF") == true ||
                          $0.name?.uppercased().hasSuffix(".JPG") == true ||
                          $0.name?.uppercased().hasSuffix(".JPEG") == true }
            for file in newFiles { downloadFile(file) }
        }
    }

    nonisolated func didOpenSession(on device: ICDevice, error: Error?) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if let error {
                importSession?.state = .failed(error.localizedDescription)
                return
            }
            let camera = device as! ICCameraDevice
            connectedCamera = camera
            snapshotExistingFiles(camera)
            importSession?.state = .connected
        }
    }

    nonisolated func didCloseSession(on device: ICDevice, error: Error?) {
        Task { @MainActor [weak self] in
            guard let self else { return }
            if connectedCamera === device {
                connectedCamera = nil
            }
        }
    }

    // Required stubs
    nonisolated func cameraDevice(_ camera: ICCameraDevice, didReceiveThumbnail thumbnail: CGImage?,
                                   for item: ICCameraItem, error: Error?) {}
    nonisolated func cameraDevice(_ camera: ICCameraDevice, didReceiveMetadata metadata: [AnyHashable: Any]?,
                                   for item: ICCameraItem, error: Error?) {}
    nonisolated func cameraDevice(_ camera: ICCameraDevice, didRemove items: [ICCameraItem]) {}
    nonisolated func cameraDeviceDidChangeCapability(_ camera: ICCameraDevice) {}
    nonisolated func cameraDevice(_ camera: ICCameraDevice, didReceivePTPEvent eventData: Data) {}
    nonisolated func deviceDidBecomeReady(withCompleteContentCatalog device: ICDevice) {}
}
