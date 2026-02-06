import Foundation
import PDFKit
import Quartz

nonisolated struct PDFDecryptor {
    func decrypt(fileURL: URL, passwords: [String]) -> DecryptionResult {
        guard let document = PDFDocument(url: fileURL) else {
            return .error("Could not open PDF")
        }

        guard document.isLocked else {
            return .notEncrypted
        }

        // Try empty password first
        if document.unlock(withPassword: "") {
            return writeDecrypted(document: document, to: fileURL)
        }

        // Try each stored password
        for password in passwords {
            if document.unlock(withPassword: password) {
                return writeDecrypted(document: document, to: fileURL)
            }
        }

        return .noPasswordMatch
    }

    private func writeDecrypted(document: PDFDocument, to url: URL) -> DecryptionResult {
        // First try the simple write approach
        if document.write(to: url) {
            // Verify the written file is actually unlocked
            if let verify = PDFDocument(url: url), !verify.isLocked {
                return .decrypted
            }
        }

        // Fallback: render pages into a fresh PDF using CGContext
        return renderDecrypted(document: document, to: url)
    }

    private func renderDecrypted(document: PDFDocument, to url: URL) -> DecryptionResult {
        let pageCount = document.pageCount
        guard pageCount > 0 else { return .error("PDF has no pages") }

        guard document.page(at: 0) != nil else {
            return .error("Could not read first page")
        }

        guard let context = CGContext(url as CFURL, mediaBox: nil, nil) else {
            return .error("Could not create PDF context")
        }

        for i in 0..<pageCount {
            guard let page = document.page(at: i) else { continue }
            let pageBounds = page.bounds(for: .mediaBox)
            var box = pageBounds
            context.beginPage(mediaBox: &box)
            context.saveGState()

            // PDFPage draws with origin at bottom-left, matching CGContext
            page.draw(with: .mediaBox, to: context)

            context.restoreGState()
            context.endPage()
        }

        context.closePDF()

        // Verify
        if let verify = PDFDocument(url: url), !verify.isLocked {
            return .decrypted
        }

        return .error("Failed to write decrypted PDF")
    }
}
