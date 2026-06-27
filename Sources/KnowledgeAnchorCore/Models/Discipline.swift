import Foundation

public enum Discipline: String, Codable, CaseIterable, Identifiable, Sendable {
    case psychology
    case economics

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .psychology:
            return "心理学"
        case .economics:
            return "经济学"
        }
    }
}
