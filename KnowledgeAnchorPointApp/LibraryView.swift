import SwiftUI
import KnowledgeAnchorCore

struct LibraryView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore
    @State private var favoriteTerms: [AnchorTerm] = []
    @State private var recentTerms: [AnchorTerm] = []
    @State private var unavailableFavoriteCount = 0
    @State private var unavailableRecentCount = 0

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

                if unavailableFavoriteCount > 0 {
                    unavailableText("有 \(unavailableFavoriteCount) 个收藏锚点暂时不可用")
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

                if unavailableRecentCount > 0 {
                    unavailableText("有 \(unavailableRecentCount) 条最近浏览暂时不可用")
                }
            }
        }
        .navigationTitle("收藏")
        .onAppear(perform: refreshLibrary)
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in
            refreshLibrary()
        }
    }

    private func refreshLibrary() {
        let favoriteIds = libraryStore.favoriteIds
        favoriteTerms = favoriteIds.compactMap { repository.term(id: $0) }
        unavailableFavoriteCount = favoriteIds.count - favoriteTerms.count

        let recentIds = libraryStore.recentIds
        recentTerms = recentIds.compactMap { repository.term(id: $0) }
        unavailableRecentCount = recentIds.count - recentTerms.count
    }

    @ViewBuilder
    private func unavailableText(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
    }
}
