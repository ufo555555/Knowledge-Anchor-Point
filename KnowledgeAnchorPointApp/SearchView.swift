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
        ZStack {
            ParchmentBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    SearchIntroCard(isBlankQuery: isBlankQuery, resultCount: results.count)

                    if isBlankQuery {
                        EmptySketchCard(
                            systemImage: "magnifyingglass",
                            title: "搜索知识锚点",
                            message: "输入词条、主题或摘要关键词，快速找到一张知识卡片。"
                        )
                    } else if results.isEmpty {
                        EmptySketchCard(
                            systemImage: "questionmark.circle",
                            title: "没有结果",
                            message: "换一个更短的关键词，或试试学科、主题名称。"
                        )
                    } else {
                        ForEach(results) { term in
                            NavigationLink {
                                TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                            } label: {
                                TermRow(term: term)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
        }
        .navigationTitle("搜索")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .toolbarBackground(.hidden, for: .navigationBar)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always))
    }
}

private struct SearchIntroCard: View {
    let isBlankQuery: Bool
    let resultCount: Int

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "magnifyingglass")
                .font(.title.weight(.bold))
                .foregroundStyle(KATheme.anchorBlue)
                .frame(width: 54, height: 54)
                .background(KATheme.washedBlue.opacity(0.45), in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text("查找锚点")
                    .font(.title3.bold())
                    .foregroundStyle(KATheme.ink)
                Text(isBlankQuery ? "从 207 张知识卡里定位关键词" : "找到 \(resultCount) 个相关锚点")
                    .font(.footnote)
                    .foregroundStyle(KATheme.ink.opacity(0.62))
            }

            Spacer()
        }
        .padding(16)
        .parchmentCard(radius: 20, fill: Color.white.opacity(0.68))
    }
}

struct EmptySketchCard: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(KATheme.anchorBlue)
            Text(title)
                .font(.headline)
                .foregroundStyle(KATheme.ink)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(KATheme.ink.opacity(0.62))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .parchmentCard(radius: 20, fill: Color.white.opacity(0.62))
    }
}
