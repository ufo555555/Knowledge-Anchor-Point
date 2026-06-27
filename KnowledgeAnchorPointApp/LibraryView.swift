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
        ZStack {
            ParchmentBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("我的卡片盒")
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .foregroundStyle(KATheme.anchorBlue)
                        Text("收藏重点，回到最近打开的知识锚点。")
                            .font(.callout)
                            .foregroundStyle(KATheme.ink.opacity(0.66))
                    }

                    LibrarySection(title: "收藏", count: favoriteTerms.count, systemImage: "bookmark.fill") {
                        if favoriteTerms.isEmpty {
                            EmptySketchCard(systemImage: "bookmark", title: "还没有收藏的锚点", message: "打开词条详情后，点右上角书签就能收进这里。")
                        } else {
                            ForEach(favoriteTerms) { term in
                                NavigationLink {
                                    TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                                } label: {
                                    TermRow(term: term)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if unavailableFavoriteCount > 0 {
                            unavailableText("有 \(unavailableFavoriteCount) 个收藏锚点暂时不可用")
                        }
                    }

                    LibrarySection(title: "最近浏览", count: recentTerms.count, systemImage: "clock.arrow.circlepath") {
                        if recentTerms.isEmpty {
                            EmptySketchCard(systemImage: "clock", title: "还没有最近浏览", message: "打开任意词条后，它会自动出现在这里。")
                        } else {
                            ForEach(recentTerms) { term in
                                NavigationLink {
                                    TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                                } label: {
                                    TermRow(term: term)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if unavailableRecentCount > 0 {
                            unavailableText("有 \(unavailableRecentCount) 条最近浏览暂时不可用")
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
        }
        .navigationTitle("收藏")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .toolbarBackground(.hidden, for: .navigationBar)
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
            .foregroundStyle(KATheme.ink.opacity(0.56))
    }
}

private struct LibrarySection<Content: View>: View {
    let title: String
    let count: Int
    let systemImage: String
    let content: Content

    init(title: String, count: Int, systemImage: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.count = count
        self.systemImage = systemImage
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(title, systemImage: systemImage)
                    .font(.title3.bold())
                    .foregroundStyle(KATheme.ink)

                Spacer()

                Text("\(count)")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(KATheme.anchorBlue)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(KATheme.washedBlue.opacity(0.36), in: Capsule())
            }

            content
        }
        .padding(16)
        .parchmentCard(radius: 22, fill: Color.white.opacity(0.56))
    }
}
