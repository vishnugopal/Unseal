import Foundation

final class FolderWatcher: @unchecked Sendable {
    private var source: DispatchSourceFileSystemObject?
    private var fileDescriptor: Int32 = -1
    private var knownFiles: Set<String> = []
    private var onNewPDF: ((URL) -> Void)?
    private var watchedURL: URL?
    private let queue = DispatchQueue(label: "com.vishnugopal.Unseal.folderwatcher")

    func start(url: URL, onNewPDF: @escaping (URL) -> Void) {
        stop()

        self.watchedURL = url
        self.onNewPDF = onNewPDF

        // Snapshot existing PDFs
        knownFiles = currentPDFFilenames(in: url)

        fileDescriptor = open(url.path, O_EVTONLY)
        guard fileDescriptor >= 0 else { return }

        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fileDescriptor,
            eventMask: .write,
            queue: queue
        )

        source.setEventHandler { [weak self] in
            self?.handleFolderChange()
        }

        source.setCancelHandler { [weak self] in
            guard let self else { return }
            if self.fileDescriptor >= 0 {
                close(self.fileDescriptor)
                self.fileDescriptor = -1
            }
        }

        self.source = source
        source.resume()
    }

    func stop() {
        source?.cancel()
        source = nil
    }

    private func handleFolderChange() {
        guard let url = watchedURL else { return }

        let current = currentPDFFilenames(in: url)
        let newFiles = current.subtracting(knownFiles)
        knownFiles = current

        for filename in newFiles {
            let fileURL = url.appendingPathComponent(filename)
            // Debounce: wait 2 seconds for file to finish writing
            queue.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.processWithRetry(url: fileURL, attempt: 1)
            }
        }
    }

    private func processWithRetry(url: URL, attempt: Int) {
        // Check if file is readable
        guard FileManager.default.isReadableFile(atPath: url.path) else {
            if attempt < 3 {
                let delay = pow(2.0, Double(attempt))
                queue.asyncAfter(deadline: .now() + delay) { [weak self] in
                    self?.processWithRetry(url: url, attempt: attempt + 1)
                }
            }
            return
        }

        onNewPDF?(url)
    }

    private func currentPDFFilenames(in url: URL) -> Set<String> {
        let contents = (try? FileManager.default.contentsOfDirectory(atPath: url.path)) ?? []
        return Set(contents.filter { $0.lowercased().hasSuffix(".pdf") })
    }

    deinit {
        stop()
    }
}
