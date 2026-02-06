import SwiftUI

struct ActivitySection: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label {
                Text("Recent Activity")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            } icon: {
                Image(systemName: "clock.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            if appState.recentActivity.isEmpty {
                Text("New PDFs in the watched folder will appear here")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 16)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(appState.recentActivity) { entry in
                            HStack(spacing: 8) {
                                Image(systemName: entry.iconName)
                                    .font(.system(size: 11))
                                    .foregroundStyle(iconColor(for: entry.result))
                                    .frame(width: 16, alignment: .center)
                                Text(entry.filename)
                                    .font(.system(size: 12))
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                Spacer()
                                Text(entry.summary)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                if case .noPasswordMatch = entry.result {
                                    Button {
                                        appState.retryEntry(entry)
                                    } label: {
                                        Image(systemName: "arrow.clockwise")
                                            .font(.system(size: 11))
                                            .foregroundStyle(.secondary)
                                            .frame(width: 20, height: 20)
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .help("Retry decryption")
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                .frame(maxHeight: 140)
            }
        }
    }

    private func iconColor(for result: DecryptionResult) -> Color {
        switch result {
        case .decrypted: .green
        case .noPasswordMatch: .orange
        case .notEncrypted: .secondary
        case .error: .red
        }
    }
}
