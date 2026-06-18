import SwiftUI
import Photos

struct SettingsView: View {
    @AppStorage("fuji.wifi.host")          private var wifiHost: String  = "192.168.0.1"
    @AppStorage("fuji.wifi.port")          private var wifiPort: String  = "8080"
    @AppStorage("fuji.wifi.pollInterval")  private var pollInterval: Double = 2.0
    @AppStorage("fuji.import.saveToLib")   private var saveToLibrary: Bool = true
    @AppStorage("fuji.import.fileTypes")   private var importRAF: Bool  = true

    @State private var photoAuthStatus: PHAuthorizationStatus = PHPhotoLibrary.authorizationStatus(for: .addOnly)

    var body: some View {
        NavigationStack {
            Form {
                wifiSection
                importSection
                photoLibrarySection
                aboutSection
            }
            .navigationTitle("Settings")
        }
    }

    // MARK: - Sections

    private var wifiSection: some View {
        Section("WiFi Connection") {
            LabeledContent("Camera IP") {
                TextField("192.168.0.1", text: $wifiHost)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            LabeledContent("Port") {
                TextField("8080", text: $wifiPort)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
            }
            VStack(alignment: .leading) {
                LabeledContent("Poll Interval") {
                    Text(String(format: "%.1fs", pollInterval))
                        .foregroundStyle(.secondary)
                }
                Slider(value: $pollInterval, in: 0.5...10.0, step: 0.5)
            }
        } footer: {
            Text("Poll interval controls how often the app checks for new photos over WiFi. Lower = faster but more battery use.")
        }
    }

    private var importSection: some View {
        Section("Import") {
            Toggle("Import RAW (.RAF) files", isOn: $importRAF)
            Toggle("Also import JPEG companion", isOn: .constant(true))
                .disabled(true)

            Toggle("Auto-save to Photo Library", isOn: $saveToLibrary)
        } footer: {
            Text("JPEG files are always imported. RAW files require significantly more storage.")
        }
    }

    private var photoLibrarySection: some View {
        Section("Photo Library Access") {
            HStack {
                Label("Authorization", systemImage: authIcon)
                Spacer()
                Text(authLabel)
                    .foregroundStyle(authColor)
            }

            if photoAuthStatus != .authorized {
                Button("Request Access") {
                    Task {
                        _ = await PhotoLibraryService.shared.requestAuthorization()
                        photoAuthStatus = PHPhotoLibrary.authorizationStatus(for: .addOnly)
                    }
                }
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            LabeledContent("Camera", value: "Fuji X100VI")
            LabeledContent("Protocols", value: "Fuji HTTP API · ImageCaptureCore")
            LabeledContent("Version", value: "1.0.0")
        }
    }

    // MARK: - Auth helpers

    private var authLabel: String {
        switch photoAuthStatus {
        case .authorized:  return "Granted"
        case .limited:     return "Limited"
        case .denied:      return "Denied"
        case .restricted:  return "Restricted"
        default:           return "Not determined"
        }
    }

    private var authIcon: String {
        switch photoAuthStatus {
        case .authorized, .limited: return "checkmark.circle.fill"
        case .denied, .restricted:  return "xmark.circle.fill"
        default:                    return "questionmark.circle"
        }
    }

    private var authColor: Color {
        switch photoAuthStatus {
        case .authorized:           return .green
        case .limited:              return .yellow
        case .denied, .restricted:  return .red
        default:                    return .secondary
        }
    }
}
