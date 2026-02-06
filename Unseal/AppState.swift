import SwiftUI

@Observable
final class AppState {
    var watchedFolderURL: URL?
    var passwords: [String] = []
    var recentActivity: [ActivityEntry] = []
    var isWatching = false
    var menuBarIcon = "lock.shield"

    private let folderWatcher = FolderWatcher()
    private let decryptor = PDFDecryptor()
    private let passwordStore = PasswordStore()
    private let bookmarkManager = BookmarkManager()

    private var securityScopedURL: URL?
    private var iconResetTask: Task<Void, Never>?

    init() {
        passwords = passwordStore.loadPasswords()
        restoreWatchedFolder()
    }

    func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.message = "Select a folder to watch for encrypted PDFs"

        guard panel.runModal() == .OK, let url = panel.url else { return }

        bookmarkManager.saveBookmark(for: url)
        startWatching(url: url)
    }

    func addPassword(_ password: String) {
        guard !password.isEmpty, !passwords.contains(password) else { return }
        passwords.append(password)
        passwordStore.savePasswords(passwords)
    }

    func removePassword(at offsets: IndexSet) {
        passwords.remove(atOffsets: offsets)
        passwordStore.savePasswords(passwords)
    }

    func retryEntry(_ entry: ActivityEntry) {
        guard case .noPasswordMatch = entry.result else { return }

        // Remove the old entry
        recentActivity.removeAll { $0.id == entry.id }

        let url = entry.fileURL
        let filename = entry.filename
        let passwords = self.passwords

        Task.detached { [weak self] in
            guard let self else { return }
            let result = self.decryptor.decrypt(fileURL: url, passwords: passwords)

            await MainActor.run {
                let newEntry = ActivityEntry(timestamp: Date(), filename: filename, fileURL: url, result: result)
                self.recentActivity.insert(newEntry, at: 0)
                if self.recentActivity.count > 50 {
                    self.recentActivity = Array(self.recentActivity.prefix(50))
                }
                if case .decrypted = result {
                    self.flashIcon()
                }
            }
        }
    }

    // MARK: - Private

    private func restoreWatchedFolder() {
        guard let url = bookmarkManager.loadBookmarkedURL() else { return }
        startWatching(url: url)
    }

    private func startWatching(url: URL) {
        // Stop accessing previous URL
        securityScopedURL?.stopAccessingSecurityScopedResource()

        guard url.startAccessingSecurityScopedResource() else { return }
        securityScopedURL = url
        watchedFolderURL = url
        isWatching = true

        folderWatcher.start(url: url) { [weak self] pdfURL in
            self?.handleNewPDF(at: pdfURL)
        }
    }

    private func handleNewPDF(at url: URL) {
        let filename = url.lastPathComponent
        let passwords = self.passwords

        Task.detached { [weak self] in
            guard let self else { return }
            let result = self.decryptor.decrypt(fileURL: url, passwords: passwords)

            await MainActor.run {
                let entry = ActivityEntry(timestamp: Date(), filename: filename, fileURL: url, result: result)
                self.recentActivity.insert(entry, at: 0)
                if self.recentActivity.count > 50 {
                    self.recentActivity = Array(self.recentActivity.prefix(50))
                }

                if case .decrypted = result {
                    self.flashIcon()
                }
            }
        }
    }

    private func flashIcon() {
        menuBarIcon = "lock.open"
        iconResetTask?.cancel()
        iconResetTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            if !Task.isCancelled {
                self.menuBarIcon = "lock.shield"
            }
        }
    }
}
