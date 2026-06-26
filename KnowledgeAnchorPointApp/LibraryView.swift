import SwiftUI
import KnowledgeAnchorCore

struct LibraryView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        Text("收藏")
            .navigationTitle("收藏")
    }
}
