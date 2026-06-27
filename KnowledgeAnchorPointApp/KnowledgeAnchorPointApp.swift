import SwiftUI
import KnowledgeAnchorCore

@main
struct KnowledgeAnchorPointApp: App {
    private let launchState: AppLaunchState
    private let libraryStore = UserLibraryStore()

    init() {
        do {
            let repository = try AnchorRepository.bundled()
            try repository.validateRelationships()
            launchState = .ready(repository)
        } catch {
            launchState = .failed(String(describing: error))
        }
    }

    var body: some Scene {
        WindowGroup {
            switch launchState {
            case let .ready(repository):
                RootTabView(repository: repository, libraryStore: libraryStore)
            case let .failed(message):
                RepositoryLoadFailureView(message: message)
            }
        }
    }
}

private enum AppLaunchState {
    case ready(AnchorRepository)
    case failed(String)
}

private struct RepositoryLoadFailureView: View {
    let message: String

    var body: some View {
        ContentUnavailableView(
            "无法载入知识库",
            systemImage: "exclamationmark.triangle",
            description: Text("请重新安装应用或联系开发者。\n\(message)")
        )
    }
}
