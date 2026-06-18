import SwiftUI

struct ImportSessionView: View {
    @ObservedObject var session: ImportSession
    let wifiService: FujiWiFiService
    let usbService: USBImportService
    let onEnd: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 140, maximum: 180), spacing: 12)]

    var body: some View {
        VStack(spacing: 0) {
            statusBar
            Divider()
            photoGrid
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                pauseResumeButton
                Button("End Session", role: .destructive, action: onEnd)
            }
        }
    }

    // MARK: - Status bar

    private var statusBar: some View {
        HStack(spacing: 20) {
            connectionBadge
            Spacer()
            counterGroup
        }
        .padding()
        .background(.bar)
    }

    private var connectionBadge: some View {
        HStack(spacing: 8) {
            if session.state.isActive {
                PulsingDot(color: .green)
            } else {
                Circle().fill(Color.secondary).frame(width: 10, height: 10)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(session.state.label)
                    .font(.subheadline.weight(.medium))
                Text(session.source.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var counterGroup: some View {
        HStack(spacing: 24) {
            CounterLabel(value: session.totalImported, label: "Imported",  icon: "arrow.down.circle.fill", color: .green)
            if session.pendingCount > 0 {
                CounterLabel(value: session.pendingCount, label: "Pending", icon: "arrow.triangle.2.circlepath", color: .orange)
            }
        }
    }

    private var pauseResumeButton: some View {
        Group {
            if session.state == .paused {
                Button { wifiService.resume() } label: { Label("Resume", systemImage: "play.fill") }
            } else if session.state.isActive {
                Button { wifiService.pause() } label: { Label("Pause", systemImage: "pause.fill") }
            }
        }
    }

    // MARK: - Photo grid

    @ViewBuilder
    private var photoGrid: some View {
        if session.photos.isEmpty {
            waitingPlaceholder
        } else {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(session.photos.reversed()) { photo in
                        PhotoThumbnailView(photo: photo)
                    }
                }
                .padding()
            }
        }
    }

    private var waitingPlaceholder: some View {
        VStack(spacing: 20) {
            Spacer()
            if session.state.isActive {
                ProgressView()
                    .scaleEffect(1.5)
                Text("Waiting for photos…")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                Text("Take a shot on the X100VI and it will appear here automatically.")
                    .font(.callout)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 60)
            } else {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 40))
                    .foregroundStyle(.orange)
                if case .failed(let msg) = session.state {
                    Text(msg).multilineTextAlignment(.center).padding(.horizontal, 40)
                }
                Button("Dismiss", action: onEnd)
                    .buttonStyle(.borderedProminent)
            }
            Spacer()
        }
    }
}

// MARK: - Pulsing live indicator

private struct PulsingDot: View {
    let color: Color
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.3))
                .frame(width: 18, height: 18)
                .scaleEffect(pulse ? 1.6 : 1.0)
                .opacity(pulse ? 0 : 1)
            Circle().fill(color).frame(width: 10, height: 10)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.2).repeatForever(autoreverses: false)) { pulse = true }
        }
    }
}

private struct CounterLabel: View {
    let value: Int
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Label("\(value)", systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
