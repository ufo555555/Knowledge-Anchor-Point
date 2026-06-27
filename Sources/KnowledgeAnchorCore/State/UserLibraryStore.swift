import Foundation

public final class UserLibraryStore {
    private enum Keys {
        static let favoriteIds = "knowledgeAnchor.favoriteIds"
        static let recentIds = "knowledgeAnchor.recentIds"
    }

    private let userDefaults: UserDefaults
    private let maxRecentCount: Int

    public init(userDefaults: UserDefaults = .standard, maxRecentCount: Int = 20) {
        self.userDefaults = userDefaults
        self.maxRecentCount = max(0, maxRecentCount)
    }

    public var favoriteIds: [String] {
        userDefaults.stringArray(forKey: Keys.favoriteIds) ?? []
    }

    public var recentIds: [String] {
        userDefaults.stringArray(forKey: Keys.recentIds) ?? []
    }

    public func isFavorite(_ id: String) -> Bool {
        favoriteIds.contains(id)
    }

    public func addFavorite(_ id: String) {
        var ids = favoriteIds
        guard ids.contains(id) == false else {
            return
        }
        ids.append(id)
        userDefaults.set(ids, forKey: Keys.favoriteIds)
    }

    public func removeFavorite(_ id: String) {
        let ids = favoriteIds.filter { $0 != id }
        userDefaults.set(ids, forKey: Keys.favoriteIds)
    }

    public func toggleFavorite(_ id: String) {
        if isFavorite(id) {
            removeFavorite(id)
        } else {
            addFavorite(id)
        }
    }

    public func recordRecent(_ id: String) {
        var ids = recentIds.filter { $0 != id }
        ids.insert(id, at: 0)
        ids = Array(ids.prefix(maxRecentCount))
        userDefaults.set(ids, forKey: Keys.recentIds)
    }
}
