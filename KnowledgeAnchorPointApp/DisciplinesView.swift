import SwiftUI
import KnowledgeAnchorCore

struct DisciplinesView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        List {
            ForEach(Discipline.allCases) { discipline in
                Section(discipline.displayName) {
                    ForEach(topics(in: discipline), id: \.self) { topic in
                        DisclosureGroup(topic) {
                            ForEach(terms(in: discipline, topic: topic)) { term in
                                NavigationLink {
                                    TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                                } label: {
                                    TermRow(term: term)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("学科")
    }

    private func topics(in discipline: Discipline) -> [String] {
        let topics = repository.terms(in: discipline).flatMap(\.topics)
        return Array(Set(topics)).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    private func terms(in discipline: Discipline, topic: String) -> [AnchorTerm] {
        repository.terms(in: discipline).filter { term in
            term.topics.contains(topic)
        }
    }
}
