import SwiftUI
import KnowledgeAnchorCore

struct ExploreView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    private var dailyTerm: AnchorTerm? {
        repository.terms.first
    }

    var body: some View {
        List {
            if let dailyTerm {
                Section("今日锚点") {
                    NavigationLink {
                        TermDetailView(term: dailyTerm, repository: repository, libraryStore: libraryStore)
                    } label: {
                        TermRow(term: dailyTerm)
                    }
                }
            }

            Section("推荐探索") {
                ForEach(repository.terms.prefix(6)) { term in
                    NavigationLink {
                        TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                    } label: {
                        TermRow(term: term)
                    }
                }
            }
        }
        .navigationTitle("知识锚点")
        .toolbar {
            NavigationLink {
                SearchView(repository: repository, libraryStore: libraryStore)
            } label: {
                Image(systemName: "magnifyingglass")
            }
        }
    }
}

struct TermRow: View {
    let term: AnchorTerm

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(term.title)
                    .font(.headline)
                Spacer()
                Text(term.discipline.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(term.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
    }
}
