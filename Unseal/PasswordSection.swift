import SwiftUI

struct PasswordSection: View {
    @Environment(AppState.self) private var appState
    @Binding var showPasswordManagement: Bool

    var body: some View {
        HStack(spacing: 6) {
            Label {
                Text("Passwords")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            } icon: {
                Image(systemName: "key.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            Text("\(appState.passwords.count) stored")
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)

            Spacer()

            Button("Manage") {
                showPasswordManagement = true
            }
            .controlSize(.small)
        }
    }
}
