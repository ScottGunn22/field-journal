import SwiftUI

struct WiFiSetupView: View {
    @Environment(\.dismiss) private var dismiss
    let onConfirm: (String, Int) -> Void

    @AppStorage("fuji.wifi.host") private var host: String = "192.168.0.1"
    @AppStorage("fuji.wifi.port") private var portStr: String = "8080"
    @State private var showSteps = true

    private var port: Int { Int(portStr) ?? 8080 }

    var body: some View {
        NavigationStack {
            Form {
                if showSteps {
                    setupSection
                }
                networkSection
                actionSection
            }
            .navigationTitle("WiFi Setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var setupSection: some View {
        Section {
            DisclosureGroup("Setup steps", isExpanded: $showSteps) {
                stepRow(number: "1", text: "On the X100VI: MENU → Connection Setting → Wireless Communication → ON")
                stepRow(number: "2", text: "On iPad: Settings → Wi-Fi → connect to \"FUJIFILM-X-\u{2026}\" network")
                stepRow(number: "3", text: "Return here and tap Connect")
            }
        }
    }

    private var networkSection: some View {
        Section("Camera Network") {
            LabeledContent("Host / IP") {
                TextField("192.168.0.1", text: $host)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            LabeledContent("Port") {
                TextField("8080", text: $portStr)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
            }
        } footer: {
            Text("Default values work for the X100VI. Only change these if your camera uses a different address.")
                .font(.caption)
        }
    }

    private var actionSection: some View {
        Section {
            Button {
                dismiss()
                onConfirm(host, port)
            } label: {
                Label("Connect", systemImage: "wifi")
                    .frame(maxWidth: .infinity)
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
            .listRowBackground(Color.clear)
        }
    }

    private func stepRow(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.headline)
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(Color.accentColor, in: Circle())
            Text(text)
                .font(.callout)
        }
        .padding(.vertical, 4)
    }
}
