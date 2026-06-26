@testable import KnowledgeAnchorCore

#if canImport(XCTest)
import XCTest

final class AnchorRepositoryTests: XCTestCase {
    func testBundledTermsDecode() throws {
        let terms = try AnchorRepository.loadBundledTerms()

        XCTAssertGreaterThanOrEqual(terms.count, 7)

        let lossAversion = try XCTUnwrap(terms.first { $0.id == "loss-aversion" })
        XCTAssertEqual(lossAversion.title, "损失厌恶")
    }
}
#else
struct AnchorRepositoryTests {
    func testBundledTermsDecode() throws {
        let terms = try AnchorRepository.loadBundledTerms()

        assert(terms.count >= 7)

        guard let lossAversion = terms.first(where: { $0.id == "loss-aversion" }) else {
            throw AnchorRepositoryTestFailure.missingLossAversion
        }

        assert(lossAversion.title == "损失厌恶")
    }
}

private enum AnchorRepositoryTestFailure: Error {
    case missingLossAversion
}
#endif
