import UIKit
import UniformTypeIdentifiers

/// Receives a shared restaurant/menu URL or plain text (e.g. from Safari's
/// share sheet, or a link pasted in Messages), stores it into the App Group
/// container via AppGroupBridge, and completes. The main app picks it up on
/// foreground (`AppRouter.checkPendingShare`) and offers to run it through
/// `POST /api/parse-menu-url` on the Scan tab, mirroring how scan.html's
/// `?prefill=` query param works for restaurant links surfaced elsewhere on
/// the site (search.html's dish cards link to `/scan.html?prefill=<url>`).
final class ShareViewController: UIViewController {
    private let statusLabel = UILabel()
    private var didHandle = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 1) // OFColor.bg
        statusLabel.text = "Saving to Openfeast..."
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        statusLabel.textColor = UIColor(red: 0.039, green: 0.039, blue: 0.039, alpha: 1) // OFColor.ink
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(statusLabel)
        NSLayoutConstraint.activate([
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            statusLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            statusLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24)
        ])
        handleInput()
    }

    private func handleInput() {
        guard !didHandle else { return }
        didHandle = true
        let items = (extensionContext?.inputItems as? [NSExtensionItem]) ?? []
        let providers = items.flatMap { $0.attachments ?? [] }

        Task {
            for provider in providers {
                if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
                    if await handleURL(provider) { return }
                }
            }
            for provider in providers {
                if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
                    if await handleText(provider) { return }
                }
            }
            finish(message: "Nothing usable was shared.")
        }
    }

    private func handleURL(_ provider: NSItemProvider) async -> Bool {
        guard let item = try? await provider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) else {
            return false
        }
        let urlString: String?
        if let url = item as? URL {
            urlString = url.absoluteString
        } else if let data = item as? Data, let url = URL(dataRepresentation: data, relativeTo: nil) {
            urlString = url.absoluteString
        } else {
            urlString = nil
        }
        guard let urlString else { return false }
        AppGroupBridge.store(SharedMenuPayload(url: urlString, text: nil, receivedAt: Date()))
        finish(message: "Saved. Open Openfeast to scan this menu.")
        return true
    }

    private func handleText(_ provider: NSItemProvider) async -> Bool {
        guard let item = try? await provider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) else {
            return false
        }
        let text: String?
        if let s = item as? String {
            text = s
        } else if let data = item as? Data {
            text = String(data: data, encoding: .utf8)
        } else {
            text = nil
        }
        guard let text, !text.isEmpty else { return false }
        AppGroupBridge.store(SharedMenuPayload(url: nil, text: text, receivedAt: Date()))
        finish(message: "Saved. Open Openfeast to scan this menu.")
        return true
    }

    private func finish(message: String? = nil) {
        if let message {
            DispatchQueue.main.async { [weak self] in self?.statusLabel.text = message }
        }
        let delay: TimeInterval = message != nil ? 0.9 : 0
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.extensionContext?.completeRequest(returningItems: nil)
        }
    }
}
