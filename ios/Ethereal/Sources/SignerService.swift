import Foundation
import SwiftUI
import UniformTypeIdentifiers
#if canImport(UIKit)
import UIKit
#endif

struct SignResult {
    var signedIPA: URL?
    var mobileconfig: URL?
}

@MainActor
final class SignerService: ObservableObject {
    @Published var isReady = true
    @Published var statusText = "Ready · certificate pool check deferred"
    @Published var selectedFileName: String?
    @Published var selectedFileURL: URL?
    @Published var preferLongest = true
    @Published var includeMobileconfig = true
    @Published var optimizeForDevice = true
    @Published var isSigning = false
    @Published var logs: [String] = []
    @Published var lastResult: SignResult?

    var canSign: Bool {
        selectedFileURL != nil && !isSigning
    }

    func log(_ message: String) {
        let stamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        logs.append("\(stamp) \(message)")
    }

    func pickIPA() {
        log("Document picker requested — wire UIDocumentPicker in production build")
        statusText = "Waiting for IPA selection…"
    }

    func setSelectedIPA(url: URL) {
        selectedFileURL = url
        selectedFileName = url.lastPathComponent
        log("Selected \(url.lastPathComponent)")
        statusText = "IPA loaded"
    }

    func sign() async {
        guard let input = selectedFileURL else { return }
        isSigning = true
        lastResult = nil
        defer { isSigning = false }

        log("Starting sign job")
        statusText = "Selecting certificate…"
        try? await Task.sleep(nanoseconds: 600_000_000)

        log(preferLongest ? "Ranking certificates by remaining lifetime" : "Using default certificate")
        statusText = "Preparing signer…"
        try? await Task.sleep(nanoseconds: 500_000_000)

        log("Signer backend not connected in this scaffold")
        statusText = "Sign requires backend or privileged environment"

        if includeMobileconfig {
            log("Mobileconfig generation queued")
        }

        lastResult = SignResult(signedIPA: nil, mobileconfig: nil)
        statusText = "Scaffold only — connect signing worker to finish"
        log("Job finished (scaffold)")
    }
}
