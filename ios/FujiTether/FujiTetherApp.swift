import SwiftUI

@main
struct FujiTetherApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
    }
}

@MainActor
final class AppState: ObservableObject {
    @Published var connectionMode: ConnectionMode = .none
    @Published var activeSession: ImportSession?
    @Published var importedPhotos: [ImportedPhoto] = []
    @Published var totalImported: Int = 0

    enum ConnectionMode {
        case none, wifi, usb
    }
}
