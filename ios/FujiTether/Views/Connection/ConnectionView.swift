import SwiftUI

struct ConnectionView: View {
    @EnvironmentObject private var appState: AppState

    @StateObject private var wifiService = FujiWiFiService()
    @StateObject private var usbService  = USBImportService()

    @State private var session: ImportSession?
    @State private var showWiFiSetup = false

    var body: some View {
        NavigationStack {
            if let session {
                ImportSessionView(session: session,
                                  wifiService: wifiService,
                                  usbService: usbService,
                                  onEnd: endSession)
                    .navigationTitle("Import Session")
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                modeSelectionView
                    .navigationTitle("Connect Camera")
            }
        }
        .sheet(isPresented: $showWiFiSetup) {
            WiFiSetupView(onConfirm: startWiFiSession)
        }
        .onAppear {
            wifiService.onPhotoReceived = { [weak appState] photo in
                appState?.importedPhotos.append(photo)
            }
            usbService.onPhotoReceived = { [weak appState] photo in
                appState?.importedPhotos.append(photo)
            }
        }
    }

    // MARK: - Mode selection

    private var modeSelectionView: some View {
        VStack(spacing: 40) {
            Spacer()

            cameraIcon

            Text("Choose connection method")
                .font(.title2.weight(.medium))

            HStack(spacing: 24) {
                ModeCard(
                    title: "WiFi",
                    subtitle: "Wireless import over the camera's hotspot",
                    icon: "wifi",
                    color: .blue,
                    action: { showWiFiSetup = true }
                )
                ModeCard(
                    title: "USB-C",
                    subtitle: "Fastest — plug the camera directly into iPad",
                    icon: "cable.connector",
                    color: .orange,
                    action: startUSBSession
                )
            }
            .padding(.horizontal)

            Spacer()
        }
    }

    private var cameraIcon: some View {
        ZStack {
            Circle()
                .fill(Color.accentColor.opacity(0.1))
                .frame(width: 120, height: 120)
            Image(systemName: "camera.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.accentColor)
        }
    }

    // MARK: - Session management

    private func startWiFiSession(host: String, port: Int) {
        let newSession = ImportSession(source: .wifi)
        session = newSession
        appState.activeSession = newSession

        Task {
            let conn = CameraConnection(mode: .wifi, host: host, port: port, pollInterval: 2.0)
            let svc  = FujiWiFiService(connection: conn)
            await svc.start(importSession: newSession)
        }
    }

    private func startUSBSession() {
        let newSession = ImportSession(source: .usb)
        session = newSession
        appState.activeSession = newSession
        usbService.start(importSession: newSession)
    }

    private func endSession() {
        wifiService.stop()
        usbService.stop()
        session = nil
        appState.activeSession = nil
    }
}

// MARK: - Mode selection card

private struct ModeCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundStyle(color)
                    .frame(height: 50)

                VStack(spacing: 6) {
                    Text(title)
                        .font(.title3.bold())
                    Text(subtitle)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(28)
            .frame(maxWidth: .infinity)
            .background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(color.opacity(0.3), lineWidth: 1.5))
        }
        .buttonStyle(.plain)
    }
}
