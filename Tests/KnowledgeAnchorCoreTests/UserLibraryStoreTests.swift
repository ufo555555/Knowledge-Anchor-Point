import XCTest
@testable import KnowledgeAnchorCore

final class UserLibraryStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "UserLibraryStoreTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testFavoritesCanBeAddedRemovedAndPersisted() {
        let store = UserLibraryStore(userDefaults: defaults)

        store.addFavorite("loss-aversion")
        XCTAssertTrue(store.isFavorite("loss-aversion"))

        let reloaded = UserLibraryStore(userDefaults: defaults)
        XCTAssertTrue(reloaded.isFavorite("loss-aversion"))

        reloaded.removeFavorite("loss-aversion")
        XCTAssertFalse(reloaded.isFavorite("loss-aversion"))
    }

    func testRecentTermsAreUniqueAndMostRecentFirst() {
        let store = UserLibraryStore(userDefaults: defaults, maxRecentCount: 3)

        store.recordRecent("loss-aversion")
        store.recordRecent("prospect-theory")
        store.recordRecent("loss-aversion")
        store.recordRecent("endowment-effect")
        store.recordRecent("sunk-cost-fallacy")

        XCTAssertEqual(store.recentIds, ["sunk-cost-fallacy", "endowment-effect", "loss-aversion"])
    }

    func testNegativeRecentLimitDoesNotRecordRecentTerms() {
        let store = UserLibraryStore(userDefaults: defaults, maxRecentCount: -1)

        store.recordRecent("loss-aversion")

        XCTAssertEqual(store.recentIds, [])
    }
}
