import SwiftUI
import KnowledgeAnchorCore

struct DisciplinesView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        Text("学科")
            .navigationTitle("学科")
    }
}
