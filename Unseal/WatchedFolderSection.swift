import SwiftUI

struct WatchedFolderSection: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Label {
                    Text("Watched Folder")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                } icon: {
                    Image(systemName: "folder.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button(appState.watchedFolderURL == nil ? "Select" : "Change") {
                    appState.selectFolder()
                }
                .controlSize(.small)
            }

            if let url = appState.watchedFolderURL {
                HStack(spacing: 6) {
                    Circle()
                        .fill(appState.isWatching ? Color.green : Color.orange)
                        .frame(width: 6, height: 6)
                    Text(url.lastPathComponent)
                        .font(.system(size: 12))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Text(appState.isWatching ? "Watching" : "Paused")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                .padding(.leading, 2)
            } else {
                Text("Select a folder to watch for encrypted PDFs")
                    .font(.system(size: 11))
                    .foregroundStyle(.tertiary)
                    .padding(.leading, 2)
            }
        }
    }
}
