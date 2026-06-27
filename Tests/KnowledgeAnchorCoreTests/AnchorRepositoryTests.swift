import XCTest
@testable import KnowledgeAnchorCore

final class AnchorRepositoryTests: XCTestCase {
    func testBundledTermsDecode() throws {
        let terms = try AnchorRepository.loadBundledTerms()

        XCTAssertGreaterThanOrEqual(terms.count, 207)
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

    func testTermsCanBeFilteredByDiscipline() throws {
        let repository = try AnchorRepository.bundled()

        let economicsTerms = repository.terms(in: .economics)
        let psychologyTerms = repository.terms(in: .psychology)

        XCTAssertTrue(economicsTerms.contains { $0.id == "loss-aversion" })
        XCTAssertTrue(psychologyTerms.contains { $0.id == "cognitive-dissonance" })
        XCTAssertFalse(psychologyTerms.contains { $0.id == "loss-aversion" })
    }

    func testTermsCanBeFilteredByTopic() throws {
        let repository = try AnchorRepository.bundled()

        let behavioralTerms = repository.terms(matchingTopic: "行为经济学")

        XCTAssertTrue(behavioralTerms.contains { $0.id == "loss-aversion" })
        XCTAssertTrue(behavioralTerms.contains { $0.id == "prospect-theory" })
    }

    func testSearchMatchesTitleTopicsAndSummary() throws {
        let repository = try AnchorRepository.bundled()

        XCTAssertEqual(repository.search("损失").first?.id, "loss-aversion")
        XCTAssertTrue(repository.search("行为经济学").contains { $0.id == "prospect-theory" })
        XCTAssertTrue(repository.search("支持自己原有观点").contains { $0.id == "confirmation-bias" })
        XCTAssertTrue(repository.search("not-present").isEmpty)
    }

    func testRelatedTermsResolveInOriginalOrder() throws {
        let repository = try AnchorRepository.bundled()

        let related = repository.relatedTerms(for: "loss-aversion")

        XCTAssertEqual(related.map(\.id), ["prospect-theory", "endowment-effect", "sunk-cost-fallacy"])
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
