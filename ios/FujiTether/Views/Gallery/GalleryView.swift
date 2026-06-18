import SwiftUI

struct GalleryView: View {
    @EnvironmentObject private var appState: AppState

    @State private var searchText  = ""
    @State private var filterSource: FilterSource = .all
    @State private var sortOrder: SortOrder = .newestFirst

    private let columns = [GridItem(.adaptive(minimum: 150, maximum: 200), spacing: 8)]

    enum FilterSource: String, CaseIterable {
        case all = "All", wifi = "WiFi", usb = "USB-C"
    }
    enum SortOrder: String, CaseIterable {
        case newestFirst = "Newest", oldestFirst = "Oldest"
    }

    var filtered: [ImportedPhoto] {
        var list = appState.importedPhotos

        if filterSource != .all {
            list = list.filter { $0.source.rawValue == filterSource.rawValue }
        }
        if !searchText.isEmpty {
            list = list.filter { $0.filename.localizedCaseInsensitiveContains(searchText) }
        }
        switch sortOrder {
        case .newestFirst: list.sort { $0.importedAt > $1.importedAt }
        case .oldestFirst: list.sort { $0.importedAt < $1.importedAt }
        }
        return list
    }

    var body: some View {
        NavigationStack {
            Group {
                if appState.importedPhotos.isEmpty {
                    emptyState
                } else {
                    photoGrid
                }
            }
            .navigationTitle("Gallery")
            .searchable(text: $searchText, prompt: "Search by filename")
            .toolbar { toolbarContent }
        }
    }

    // MARK: - Subviews

    private var photoGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(filtered) { photo in
                    PhotoThumbnailView(photo: photo)
                        .frame(height: 160)
                }
            }
            .padding()
            .animation(.default, value: filtered.map(\.id))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 60))
                .foregroundStyle(.quaternary)
            Text("No photos yet")
                .font(.title3)
                .foregroundStyle(.secondary)
            Text("Connect your X100VI via WiFi or USB-C to start importing.")
                .font(.callout)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Menu {
                Picker("Source", selection: $filterSource) {
                    ForEach(FilterSource.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                Divider()
                Picker("Sort", selection: $sortOrder) {
                    ForEach(SortOrder.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
            } label: {
                Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
            }
        }

        if !appState.importedPhotos.isEmpty {
            ToolbarItem(placement: .secondaryAction) {
                Button(role: .destructive) {
                    appState.importedPhotos.removeAll()
                } label: {
                    Label("Clear All", systemImage: "trash")
                }
            }
        }
    }
}
