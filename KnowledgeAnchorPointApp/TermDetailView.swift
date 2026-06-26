import SwiftUI
import KnowledgeAnchorCore

struct TermDetailView: View {
    let term: AnchorTerm
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        Text(term.title)
            .navigationTitle(term.title)
    }
}
