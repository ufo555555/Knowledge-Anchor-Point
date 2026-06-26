import SwiftUI
import KnowledgeAnchorCore

@main
struct KnowledgeAnchorPointApp: App {
    private let repository: AnchorRepository
    private let libraryStore = UserLibraryStore()

    init() {
        do {
            let repository = try AnchorRepository.bundled()
            try repository.validateRelationships()
            self.repository = repository
        } catch {
            self.repository = AnchorRepository(terms: [])
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(repository: repository, libraryStore: libraryStore)
        }
    }
}
