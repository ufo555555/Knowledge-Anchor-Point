import SwiftUI
import KnowledgeAnchorCore

struct LibraryView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore
    @State private var refreshToken = UUID()

    private var favoriteTerms: [AnchorTerm] {
        libraryStore.favoriteIds.compactMap { repository.term(id: $0) }
    }

    private var recentTerms: [AnchorTerm] {
        libraryStore.recentIds.compactMap { repository.term(id: $0) }
    }

    var body: some View {
        List {
            Section("收藏") {
                if favoriteTerms.isEmpty {
                    Text("还没有收藏的锚点")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(favoriteTerms) { term in
                        NavigationLink {
                            TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                        } label: {
                            TermRow(term: term)
                        }
                    }
                }
            }

            Section("最近浏览") {
                if recentTerms.isEmpty {
                    Text("打开一个词条后会显示在这里")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(recentTerms) { term in
                        NavigationLink {
                            TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                        } label: {
                            TermRow(term: term)
                        }
                    }
                }
            }
        }
        .id(refreshToken)
        .navigationTitle("收藏")
        .onAppear {
            refreshToken = UUID()
        }
    }
}
