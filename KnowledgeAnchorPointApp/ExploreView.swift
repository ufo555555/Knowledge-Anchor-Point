import SwiftUI
import KnowledgeAnchorCore

struct ExploreView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        Text("探索")
            .navigationTitle("知识锚点")
    }
}
