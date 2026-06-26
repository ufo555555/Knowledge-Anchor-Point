import SwiftUI
import KnowledgeAnchorCore

struct DisciplinesView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        List {
            ForEach(Discipline.allCases) { discipline in
                Section(discipline.displayName) {
                    ForEach(repository.terms(in: discipline)) { term in
                        NavigationLink {
                            TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                        } label: {
                            TermRow(term: term)
                        }
                    }
                }
            }
        }
        .navigationTitle("学科")
    }
}
