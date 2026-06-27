import SwiftUI
import KnowledgeAnchorCore

struct SearchView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore
    @State private var query = ""

    private var isBlankQuery: Bool {
        query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var results: [AnchorTerm] {
        repository.search(query)
    }

    var body: some View {
        List {
            if isBlankQuery {
                ContentUnavailableView(
                    "搜索知识锚点",
                    systemImage: "magnifyingglass",
                    description: Text("输入词条、主题或摘要关键词。")
                )
            } else if results.isEmpty {
                ContentUnavailableView(
                    "没有结果",
                    systemImage: "questionmark.circle",
                    description: Text("换一个关键词试试。")
                )
            } else {
                ForEach(results) { term in
                    NavigationLink {
                        TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                    } label: {
                        TermRow(term: term)
                    }
                }
            }
        }
        .navigationTitle("搜索")
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always))
    }
}
