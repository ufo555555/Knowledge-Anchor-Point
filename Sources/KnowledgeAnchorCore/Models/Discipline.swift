import Foundation

public enum Discipline: String, Codable, CaseIterable, Identifiable, Sendable {
    case psychology
    case economics
    case management
    case philosophy
    case sociology
    case communication
    case statistics
    case investing

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .psychology:
            return "心理学"
        case .economics:
            return "经济学"
        case .management:
            return "管理学"
        case .philosophy:
            return "哲学"
        case .sociology:
            return "社会学"
        case .communication:
            return "传播学"
        case .statistics:
            return "统计学"
        case .investing:
            return "投资学"
        }
    }
}
