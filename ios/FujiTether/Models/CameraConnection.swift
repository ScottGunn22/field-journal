import Foundation

struct CameraConnection {
    let mode: Mode
    var host: String          // WiFi only
    var port: Int             // WiFi only
    var pollInterval: Double  // seconds

    enum Mode {
        case wifi, usb
    }

    static let defaultWiFi = CameraConnection(
        mode: .wifi,
        host: "192.168.0.1",
        port: 8080,
        pollInterval: 2.0
    )

    static let defaultUSB = CameraConnection(
        mode: .usb,
        host: "",
        port: 0,
        pollInterval: 1.0
    )

    // Full base URL for the Fuji HTTP API (WiFi mode only)
    var baseURL: URL? {
        guard mode == .wifi else { return nil }
        return URL(string: "http://\(host):\(port)")
    }
}
