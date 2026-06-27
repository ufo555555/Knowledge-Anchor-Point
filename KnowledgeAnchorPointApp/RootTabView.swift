import SwiftUI
import KnowledgeAnchorCore

struct RootTabView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        TabView {
            NavigationStack {
                ExploreView(repository: repository, libraryStore: libraryStore)
            }
            .tabItem {
                Label("探索", systemImage: "sparkle.magnifyingglass")
            }

            NavigationStack {
                DisciplinesView(repository: repository, libraryStore: libraryStore)
            }
            .tabItem {
                Label("学科", systemImage: "rectangle.grid.2x2")
            }

            NavigationStack {
                LibraryView(repository: repository, libraryStore: libraryStore)
            }
            .tabItem {
                Label("收藏", systemImage: "bookmark")
            }
        }
    }
}
