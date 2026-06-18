import SwiftUI

struct PhotoThumbnailView: View {
    let photo: ImportedPhoto
    @State private var showDetail = false

    var body: some View {
        Button { showDetail = true } label: {
            thumbnailContent
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showDetail) {
            PhotoDetailView(photo: photo)
        }
    }

    private var thumbnailContent: some View {
        ZStack(alignment: .bottom) {
            photoImage
                .frame(width: 160, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            // Overlay: filename + source badge
            HStack {
                Text(photo.filename)
                    .font(.caption2)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Spacer()
                Image(systemName: photo.source == .wifi ? "wifi" : "cable.connector")
                    .font(.caption2)
            }
            .foregroundStyle(.white)
            .padding(6)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(4)
        }
        .shadow(radius: 4, y: 2)
    }

    @ViewBuilder
    private var photoImage: some View {
        if let thumb = photo.thumbnail {
            thumb
                .resizable()
                .scaledToFill()
        } else {
            Rectangle()
                .fill(Color.secondary.opacity(0.15))
                .overlay(Image(systemName: "photo").foregroundStyle(.secondary))
        }
    }
}

// MARK: - Detail sheet

private struct PhotoDetailView: View {
    let photo: ImportedPhoto
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    fullImage
                    if let exif = photo.exif { exifPanel(exif) }
                    metaPanel
                }
                .padding()
            }
            .navigationTitle(photo.filename)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .secondaryAction) {
                    saveButton
                }
            }
        }
    }

    @ViewBuilder
    private var fullImage: some View {
        if let thumb = photo.thumbnail {
            thumb
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func exifPanel(_ exif: ImportedPhoto.EXIFData) -> some View {
        GroupBox("Camera Settings") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                if let iso = exif.iso           { ExifCell(label: "ISO",      value: "\(iso)") }
                if let ap  = exif.apertureFStop { ExifCell(label: "Aperture", value: ap) }
                if let ss  = exif.shutterSpeed  { ExifCell(label: "Shutter",  value: ss) }
                if let fl  = exif.focalLength   { ExifCell(label: "Focal",    value: String(format: "%.0fmm", fl)) }
                if let ev  = exif.exposureCompensation { ExifCell(label: "Exp Comp", value: String(format: "%+.1f EV", ev)) }
                if let fs  = exif.filmSimulation { ExifCell(label: "Film Sim", value: fs) }
            }
        }
    }

    private var metaPanel: some View {
        GroupBox("Import Info") {
            VStack(alignment: .leading, spacing: 8) {
                MetaRow(label: "Source",    value: photo.source.rawValue)
                MetaRow(label: "Captured",  value: photo.capturedAt.formatted(date: .abbreviated, time: .shortened))
                MetaRow(label: "Imported",  value: photo.importedAt.formatted(date: .abbreviated, time: .shortened))
                MetaRow(label: "File size", value: ByteCountFormatter.string(fromByteCount: photo.fileSize, countStyle: .file))
            }
        }
    }

    private var saveButton: some View {
        Button {
            Task { try? await PhotoLibraryService.shared.save(photo) }
        } label: {
            Label("Save to Library", systemImage: "square.and.arrow.down")
        }
    }
}

private struct ExifCell: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.headline)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct MetaRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).bold()
        }
        .font(.callout)
    }
}
