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

    func testValidateRelationshipsThrowsForDuplicateTermIds() throws {
        let repository = AnchorRepository(terms: [
            makeTerm(id: "duplicate"),
            makeTerm(id: "duplicate")
        ])

        XCTAssertThrowsError(try repository.validateRelationships()) { error in
            XCTAssertEqual(error as? AnchorRepositoryError, .duplicateTermId("duplicate"))
        }
    }

    func testValidateRelationshipsChecksDuplicateIdsBeforeRelationships() throws {
        let repository = AnchorRepository(terms: [
            makeTerm(id: "first", relatedIds: ["missing"]),
            makeTerm(id: "duplicate"),
            makeTerm(id: "duplicate")
        ])

        XCTAssertThrowsError(try repository.validateRelationships()) { error in
            XCTAssertEqual(error as? AnchorRepositoryError, .duplicateTermId("duplicate"))
        }
    }

    private func makeTerm(id: String, relatedIds: [String] = []) -> AnchorTerm {
        AnchorTerm(
            id: id,
            title: "Test Term",
            discipline: .psychology,
            topics: [],
            summary: "Summary",
            explanation: [],
            example: "Example",
            misconception: "Misconception",
            useCases: [],
            relatedIds: relatedIds,
            paths: []
        )
    }
}
