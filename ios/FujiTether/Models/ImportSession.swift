import Foundation

@MainActor
final class ImportSession: ObservableObject, Identifiable {
    let id: UUID = UUID()
    let startedAt: Date = Date()
    let source: ImportedPhoto.ImportSource

    @Published var state: State = .connecting
    @Published var photos: [ImportedPhoto] = []
    @Published var pendingCount: Int = 0
    @Published var errorMessage: String?

    enum State: Equatable {
        case connecting
        case connected
        case importing
        case paused
        case completed
        case failed(String)

        var label: String {
            switch self {
            case .connecting:       return "Connecting…"
            case .connected:        return "Connected – waiting for shots"
            case .importing:        return "Importing…"
            case .paused:           return "Paused"
            case .completed:        return "Done"
            case .failed(let msg):  return "Error: \(msg)"
            }
        }

        var isActive: Bool {
            switch self { case .connecting, .connected, .importing: return true; default: return false }
        }
    }

    init(source: ImportedPhoto.ImportSource) {
        self.source = source
    }

    var duration: TimeInterval { Date().timeIntervalSince(startedAt) }
    var totalImported: Int { photos.count }
}
