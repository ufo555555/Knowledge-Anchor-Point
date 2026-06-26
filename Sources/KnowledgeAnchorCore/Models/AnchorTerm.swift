import Foundation

public struct AnchorTerm: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let discipline: Discipline
    public let topics: [String]
    public let summary: String
    public let explanation: [String]
    public let example: String
    public let misconception: String
    public let useCases: [String]
    public let relatedIds: [String]
    public let paths: [[String]]

    public init(
        id: String,
        title: String,
        discipline: Discipline,
        topics: [String],
        summary: String,
        explanation: [String],
        example: String,
        misconception: String,
        useCases: [String],
        relatedIds: [String],
        paths: [[String]]
    ) {
        self.id = id
        self.title = title
        self.discipline = discipline
        self.topics = topics
        self.summary = summary
        self.explanation = explanation
        self.example = example
        self.misconception = misconception
        self.useCases = useCases
        self.relatedIds = relatedIds
        self.paths = paths
    }
}
