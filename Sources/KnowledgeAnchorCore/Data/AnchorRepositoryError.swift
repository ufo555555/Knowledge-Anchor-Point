import Foundation

public enum AnchorRepositoryError: Error, Equatable, LocalizedError {
    case resourceMissing(String)
    case invalidRelatedId(termId: String, relatedId: String)
    case invalidPathId(termId: String, pathId: String)

    public var errorDescription: String? {
        switch self {
        case .resourceMissing(let resourceName):
            return "Missing bundled resource: \(resourceName)"
        case .invalidRelatedId(let termId, let relatedId):
            return "Term \(termId) references missing related id \(relatedId)"
        case .invalidPathId(let termId, let pathId):
            return "Term \(termId) references missing path id \(pathId)"
        }
    }
}
