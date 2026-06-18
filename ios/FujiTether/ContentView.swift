import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @State private var selectedTab: Tab = .dashboard

    enum Tab: String, CaseIterable {
        case dashboard = "Dashboard"
        case connect   = "Connect"
        case gallery   = "Gallery"
        case settings  = "Settings"

        var icon: String {
            switch self {
            case .dashboard: return "square.grid.2x2"
            case .connect:   return "camera.on.rectangle"
            case .gallery:   return "photo.on.rectangle.angled"
            case .settings:  return "gearshape"
            }
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem { Label(Tab.dashboard.rawValue, systemImage: Tab.dashboard.icon) }
                .tag(Tab.dashboard)

            ConnectionView()
                .tabItem { Label(Tab.connect.rawValue, systemImage: Tab.connect.icon) }
                .tag(Tab.connect)

            GalleryView()
                .tabItem { Label(Tab.gallery.rawValue, systemImage: Tab.gallery.icon) }
                .tag(Tab.gallery)

            SettingsView()
                .tabItem { Label(Tab.settings.rawValue, systemImage: Tab.settings.icon) }
                .tag(Tab.settings)
        }
        // Jump to connect tab when a session starts from another surface
        .onChange(of: appState.activeSession) { session in
            if session != nil { selectedTab = .connect }
        }
    }
}
