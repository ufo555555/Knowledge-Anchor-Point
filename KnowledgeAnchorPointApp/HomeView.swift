import SwiftUI
import KnowledgeAnchorCore

struct HomeView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore
    @State private var selectedAnchorId = "loss-aversion"

    private let anchors = [
        HomeAnchor(termId: "loss-aversion", imageName: "损失厌恶", fallbackTitle: "损失厌恶"),
        HomeAnchor(termId: "sunk-cost-fallacy", imageName: "沉没成本谬论", fallbackTitle: "沉没成本谬误"),
        HomeAnchor(termId: "psychology-001", imageName: "锚定效应", fallbackTitle: "锚定效应")
    ]

    var body: some View {
        anchorCarousel
            .ignoresSafeArea(edges: .top)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var anchorCarousel: some View {
        GeometryReader { proxy in
            TabView(selection: $selectedAnchorId) {
                ForEach(anchors) { anchor in
                    if let term = repository.term(id: anchor.termId) {
                        NavigationLink {
                            TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                        } label: {
                            HomeAnchorImageCard(anchor: anchor, size: proxy.size)
                        }
                        .buttonStyle(.plain)
                        .tag(anchor.termId)
                    }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .background(KATheme.paper)
        }
    }
}

private struct HomeAnchor: Identifiable {
    let termId: String
    let imageName: String
    let fallbackTitle: String

    var id: String { termId }
}

private struct HomeAnchorImageCard: View {
    let anchor: HomeAnchor
    let size: CGSize

    var body: some View {
        ZStack {
            BundleImage(name: anchor.imageName)
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .blur(radius: 18)
                .saturation(0.86)
                .opacity(0.42)
                .clipped()

            BundleImage(name: anchor.imageName)
                .scaledToFit()
                .frame(width: size.width, height: size.height)
        }
        .background(KATheme.paper)
        .contentShape(Rectangle())
    }
}

private struct BundleImage: View {
    let name: String

    var body: some View {
        if let image = UIImage(named: name) {
            Image(uiImage: image)
                .resizable()
        } else {
            ZStack {
                KATheme.softGradient
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(KATheme.anchorBlue)
            }
        }
    }
}
