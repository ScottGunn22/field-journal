import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    statsGrid
                    if !appState.importedPhotos.isEmpty { recentPhotosSection }
                    quickStartCard
                }
                .padding()
            }
            .navigationTitle("FujiTether")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Subviews

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            StatCard(label: "Total Imported", value: "\(appState.importedPhotos.count)", icon: "photo.stack", color: .blue)
            StatCard(label: "WiFi Sessions",  value: wifiCount,  icon: "wifi",       color: .green)
            StatCard(label: "USB Sessions",   value: usbCount,   icon: "cable.connector", color: .orange)
        }
    }

    private var wifiCount: String {
        "\(appState.importedPhotos.filter { $0.source == .wifi }.count)"
    }
    private var usbCount: String {
        "\(appState.importedPhotos.filter { $0.source == .usb }.count)"
    }

    private var recentPhotosSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Imports")
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(appState.importedPhotos.prefix(10).reversed()) { photo in
                        RecentPhotoCell(photo: photo)
                    }
                }
            }
        }
    }

    private var quickStartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Quick Start", systemImage: "bolt.fill")
                .font(.headline)
                .foregroundStyle(.yellow)

            VStack(alignment: .leading, spacing: 10) {
                BulletRow(icon: "wifi", text: "WiFi: enable \"Wireless Communication\" on the X100VI → connect iPad to FUJIFILM-X-\u{2026} network → tap Connect")
                BulletRow(icon: "cable.connector", text: "USB-C: connect camera to iPad with a USB-C cable → camera will appear automatically")
                BulletRow(icon: "camera.shutter.button", text: "Take a shot — it imports within seconds")
            }
        }
        .padding()
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Supporting cells

private struct StatCard: View {
    let label: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct RecentPhotoCell: View {
    let photo: ImportedPhoto

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let thumb = photo.thumbnail {
                thumb
                    .resizable()
                    .scaledToFill()
                    .frame(width: 120, height: 120)
                    .clipped()
            } else {
                Rectangle()
                    .fill(Color.secondary.opacity(0.2))
                    .frame(width: 120, height: 120)
                    .overlay(Image(systemName: "photo").foregroundStyle(.secondary))
            }
            Label(photo.source.rawValue, systemImage: photo.source == .wifi ? "wifi" : "cable.connector")
                .font(.caption2.bold())
                .foregroundStyle(.white)
                .padding(4)
                .background(.black.opacity(0.5))
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

private struct BulletRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .frame(width: 20)
                .foregroundStyle(.secondary)
            Text(text)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }
}
