import SwiftUI

struct ContentView: View {
    @Environment(AppState.self) private var appState
    @State private var showPasswordManagement = false

    var body: some View {
        Group {
            if showPasswordManagement {
                PasswordManagementView(isPresented: $showPasswordManagement)
            } else {
                mainView
            }
        }
    }

    private var mainView: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 8) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(.tint)
                Text("Unseal")
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 12)

            Divider()
                .padding(.horizontal, 16)

            WatchedFolderSection()
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

            Divider()
                .padding(.horizontal, 16)

            PasswordSection(showPasswordManagement: $showPasswordManagement)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

            Divider()
                .padding(.horizontal, 16)

            ActivitySection()
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

            Spacer(minLength: 0)

            Divider()
                .padding(.horizontal, 16)

            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Text("Quit Unseal")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 10)
        }
    }
}
