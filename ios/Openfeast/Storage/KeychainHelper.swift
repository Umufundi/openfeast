import Foundation
import Security

/// Stores the user's display name in Keychain rather than UserDefaults. The
/// web client keeps the equivalent value (`openfeast_name`) in localStorage
/// for the bill-split flow (split.html: `myName = localStorage.getItem(...)`)
/// and the feed caption flow; Keychain survives a reinstall the way
/// localStorage survives a cache clear, and a person's name doesn't belong in
/// a plist-readable UserDefaults store on a shared or jailbroken device.
final class KeychainHelper {
    static let shared = KeychainHelper()

    private let service = "com.openfeast.ios.identity"
    private let account = "displayName"

    private func baseQuery() -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    @discardableResult
    func saveDisplayName(_ value: String) -> Bool {
        let data = Data(value.utf8)
        SecItemDelete(baseQuery() as CFDictionary)
        var attributes = baseQuery()
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
        return SecItemAdd(attributes as CFDictionary, nil) == errSecSuccess
    }

    func readDisplayName() -> String? {
        var query = baseQuery()
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess, let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    @discardableResult
    func deleteDisplayName() -> Bool {
        SecItemDelete(baseQuery() as CFDictionary) == errSecSuccess
    }
}
