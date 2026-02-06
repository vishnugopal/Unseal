import Foundation

nonisolated enum DecryptionResult {
    case decrypted
    case noPasswordMatch
    case notEncrypted
    case error(String)
}

nonisolated struct ActivityEntry: Identifiable {
    let id = UUID()
    let timestamp: Date
    let filename: String
    let fileURL: URL
    let result: DecryptionResult

    var iconName: String {
        switch result {
        case .decrypted: "lock.open.fill"
        case .noPasswordMatch: "lock.slash"
        case .notEncrypted: "doc"
        case .error: "exclamationmark.triangle"
        }
    }

    var summary: String {
        switch result {
        case .decrypted: "Decrypted"
        case .noPasswordMatch: "No password matched"
        case .notEncrypted: "Not encrypted"
        case .error(let msg): "Error: \(msg)"
        }
    }
}
