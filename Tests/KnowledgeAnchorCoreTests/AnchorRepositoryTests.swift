import XCTest
@testable import KnowledgeAnchorCore

final class AnchorRepositoryTests: XCTestCase {
    func testBundledTermsDecode() throws {
        let terms = try AnchorRepository.loadBundledTerms()

        XCTAssertGreaterThanOrEqual(terms.count, 7)
        XCTAssertTrue(terms.contains { $0.id == "loss-aversion" })
        XCTAssertEqual(terms.first { $0.id == "loss-aversion" }?.title, "损失厌恶")
    }

    func testBundledTermsValidateRelationships() throws {
        let repository = try AnchorRepository.bundled()

        XCTAssertNoThrow(try repository.validateRelationships())
    }

    func testLookupByIdReturnsExpectedTerm() throws {
        let repository = try AnchorRepository.bundled()

        XCTAssertEqual(repository.term(id: "loss-aversion")?.title, "损失厌恶")
        XCTAssertNil(repository.term(id: "missing-id"))
    }
}
