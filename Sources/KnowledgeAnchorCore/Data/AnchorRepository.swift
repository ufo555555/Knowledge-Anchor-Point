import Foundation

public final class AnchorRepository: Sendable {
    public let terms: [AnchorTerm]
    private let termsById: [String: AnchorTerm]

    public init(terms: [AnchorTerm]) {
        self.terms = terms
        self.termsById = Dictionary(terms.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    public static func bundled() throws -> AnchorRepository {
        try AnchorRepository(terms: loadBundledTerms())
    }

    public static func loadBundledTerms() throws -> [AnchorTerm] {
        guard let url = Bundle.module.url(forResource: "anchor_terms", withExtension: "json") else {
            throw AnchorRepositoryError.resourceMissing("anchor_terms.json")
        }

        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([AnchorTerm].self, from: data)
    }

    public func term(id: String) -> AnchorTerm? {
        termsById[id]
    }

    public func terms(in discipline: Discipline) -> [AnchorTerm] {
        terms.filter { $0.discipline == discipline }
    }

    public func terms(matchingTopic topic: String) -> [AnchorTerm] {
        let normalizedTopic = normalize(topic)

        guard !normalizedTopic.isEmpty else {
            return []
        }

        return terms.filter { term in
            term.topics.contains { normalize($0) == normalizedTopic }
        }
    }

    public func search(_ query: String) -> [AnchorTerm] {
        let normalizedQuery = normalize(query)

        guard !normalizedQuery.isEmpty else {
            return []
        }

        return terms.filter { term in
            normalize(term.title).contains(normalizedQuery)
                || normalize(term.summary).contains(normalizedQuery)
                || term.topics.contains { normalize($0).contains(normalizedQuery) }
        }
    }

    public func relatedTerms(for termId: String) -> [AnchorTerm] {
        guard let term = termsById[termId] else {
            return []
        }

        return term.relatedIds.compactMap { termsById[$0] }
    }

    public func validateRelationships() throws {
        var seenIds = Set<String>()

        for term in terms {
            guard seenIds.insert(term.id).inserted else {
                throw AnchorRepositoryError.duplicateTermId(term.id)
            }
        }

        for term in terms {
            for relatedId in term.relatedIds where termsById[relatedId] == nil {
                throw AnchorRepositoryError.invalidRelatedId(termId: term.id, relatedId: relatedId)
            }

            for path in term.paths {
                for pathId in path where termsById[pathId] == nil {
                    throw AnchorRepositoryError.invalidPathId(termId: term.id, pathId: pathId)
                }
            }
        }
    }

    private func normalize(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
