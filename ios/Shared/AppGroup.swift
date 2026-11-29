import CryptoKit
import Foundation
import LikelyHomeCore
import Security

enum SharedStore {
    static let appGroup = "group.com.jackieluo.likelyhome"
    static var keychainGroup: String {
        Bundle.main.object(forInfoDictionaryKey: "KeychainAccessGroup") as? String ?? ""
    }

    static func cache() throws -> ChannelCache {
        guard let root = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroup) else {
            throw SharedStoreError.appGroupUnavailable
        }
        return ChannelCache(fileURL: root.appending(path: "channels-v1.json"))
    }

    static func credential(_ account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "LikelyHome",
            kSecAttrAccount as String: account,
            kSecAttrAccessGroup as String: keychainGroup,
            kSecReturnData as String: true,
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func setCredential(_ value: String, account: String) throws {
        let base: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "LikelyHome",
            kSecAttrAccount as String: account,
            kSecAttrAccessGroup as String: keychainGroup,
        ]
        SecItemDelete(base as CFDictionary)
        var item = base
        item[kSecValueData as String] = Data(value.utf8)
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        guard SecItemAdd(item as CFDictionary, nil) == errSecSuccess else { throw CoreError.invalidResponse }
    }
}

/// Remembers recent Jev answers so sharing the same page again sorts instantly.
enum RankingCache {
    private static let key = "jev-ranking-cache-v1"
    private static let limit = 20

    static func cacheKey(context: PageContext, channels: [Channel]) -> String {
        var input = "\(context.url?.absoluteString ?? "")\n\(context.selectedText)\n\(context.excerpt.prefix(500))"
        for channel in channels { input += "\n\(channel.id.rawValue)|\(channel.title)|\(channel.description)" }
        return SHA256.hash(data: Data(input.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    static func read(_ cacheKey: String) -> Ranking? {
        guard let entries = UserDefaults(suiteName: SharedStore.appGroup)?.array(forKey: key) as? [[String: Any]],
              let entry = entries.first(where: { $0["key"] as? String == cacheKey }),
              let ordered = entry["ordered"] as? [Int], let suggested = entry["suggested"] as? [Int] else { return nil }
        return Ranking(orderedIDs: ordered.map(ChannelID.init), suggestedIDs: Set(suggested.map(ChannelID.init)))
    }

    static func write(_ ranking: Ranking, for cacheKey: String) {
        guard let defaults = UserDefaults(suiteName: SharedStore.appGroup) else { return }
        let entries = (defaults.array(forKey: key) as? [[String: Any]] ?? []).filter { $0["key"] as? String != cacheKey }
        let entry: [String: Any] = ["key": cacheKey, "ordered": ranking.orderedIDs.map(\.rawValue), "suggested": ranking.suggestedIDs.map(\.rawValue)]
        defaults.set(Array(([entry] + entries).prefix(limit)), forKey: key)
    }
}

private enum SharedStoreError: LocalizedError {
    case appGroupUnavailable

    var errorDescription: String? {
        "The shared storage is unavailable. Install a signed build of Likely Home."
    }
}
