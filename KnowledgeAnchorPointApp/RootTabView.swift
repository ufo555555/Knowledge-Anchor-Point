import SwiftUI
import KnowledgeAnchorCore

struct RootTabView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        TabView {
            NavigationStack {
                HomeView(repository: repository, libraryStore: libraryStore)
            }
            .tabItem {
                Label("首页", systemImage: "house")
            }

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
        .tint(KATheme.anchorBlue)
    }
}

enum KATheme {
    static let paper = Color(red: 0.98, green: 0.95, blue: 0.88)
    static let paperDeep = Color(red: 0.94, green: 0.88, blue: 0.76)
    static let ink = Color(red: 0.08, green: 0.21, blue: 0.31)
    static let anchorBlue = Color(red: 0.04, green: 0.29, blue: 0.46)
    static let washedBlue = Color(red: 0.73, green: 0.86, blue: 0.91)
    static let mint = Color(red: 0.55, green: 0.73, blue: 0.65)
    static let sun = Color(red: 0.94, green: 0.62, blue: 0.20)
    static let coral = Color(red: 0.83, green: 0.38, blue: 0.29)

    static var softGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 1.00, green: 0.97, blue: 0.90),
                Color(red: 0.91, green: 0.96, blue: 0.97),
                Color(red: 0.96, green: 0.92, blue: 0.82)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static func color(for discipline: Discipline) -> Color {
        switch discipline {
        case .psychology:
            return Color(red: 0.29, green: 0.51, blue: 0.68)
        case .economics:
            return Color(red: 0.91, green: 0.55, blue: 0.22)
        case .management:
            return Color(red: 0.31, green: 0.58, blue: 0.48)
        case .philosophy:
            return Color(red: 0.46, green: 0.42, blue: 0.68)
        case .sociology:
            return Color(red: 0.70, green: 0.43, blue: 0.36)
        case .communication:
            return Color(red: 0.24, green: 0.58, blue: 0.64)
        case .statistics:
            return Color(red: 0.38, green: 0.48, blue: 0.58)
        case .investing:
            return Color(red: 0.78, green: 0.61, blue: 0.23)
        }
    }
}

struct ParchmentBackground: View {
    var body: some View {
        ZStack {
            KATheme.softGradient
            Circle()
                .fill(KATheme.washedBlue.opacity(0.28))
                .frame(width: 280, height: 280)
                .blur(radius: 22)
                .offset(x: -150, y: -260)
            Circle()
                .fill(KATheme.sun.opacity(0.14))
                .frame(width: 240, height: 240)
                .blur(radius: 26)
                .offset(x: 150, y: 190)
        }
        .ignoresSafeArea()
    }
}

struct ParchmentCardModifier: ViewModifier {
    var radius: CGFloat = 18
    var fill: Color = Color.white.opacity(0.76)

    func body(content: Content) -> some View {
        content
            .background(fill, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(KATheme.ink.opacity(0.09), lineWidth: 1)
            }
            .shadow(color: KATheme.anchorBlue.opacity(0.10), radius: 18, x: 0, y: 10)
    }
}

extension View {
    func parchmentCard(radius: CGFloat = 18, fill: Color = Color.white.opacity(0.76)) -> some View {
        modifier(ParchmentCardModifier(radius: radius, fill: fill))
    }
}
