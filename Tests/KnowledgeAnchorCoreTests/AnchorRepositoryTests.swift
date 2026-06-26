import XCTest
@testable import KnowledgeAnchorCore

final class AnchorRepositoryTests: XCTestCase {
    func testBundledTermsDecode() throws {
        let terms = try AnchorRepository.loadBundledTerms()

        XCTAssertGreaterThanOrEqual(terms.count, 7)
        XCTAssertTrue(terms.contains { $0.id == "loss-aversion" })
        XCTAssertEqual(terms.first { $0.id == "loss-aversion" }?.title, "损失厌恶")
    }
}
