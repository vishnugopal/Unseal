import SwiftUI

@main
struct UnsealApp: App {
    @State private var appState = AppState()

    var body: some Scene {
        MenuBarExtra("Unseal", systemImage: appState.menuBarIcon) {
            ContentView()
                .environment(appState)
                .frame(width: 320, height: 420)
        }
        .menuBarExtraStyle(.window)
    }
}
