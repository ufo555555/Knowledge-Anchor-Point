import SwiftUI
import KnowledgeAnchorCore

struct TermDetailView: View {
    let term: AnchorTerm
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore
    let navigationTrail: [String]

    @State private var isFavorite: Bool

    init(term: AnchorTerm, repository: AnchorRepository, libraryStore: UserLibraryStore) {
        self.init(
            term: term,
            repository: repository,
            libraryStore: libraryStore,
            navigationTrail: [term.id]
        )
    }

    init(term: AnchorTerm, repository: AnchorRepository, libraryStore: UserLibraryStore, navigationTrail: [String]) {
        self.term = term
        self.repository = repository
        self.libraryStore = libraryStore
        self.navigationTrail = navigationTrail
        _isFavorite = State(initialValue: libraryStore.isFavorite(term.id))
    }

    var body: some View {
        ZStack {
            ParchmentBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header

                    DetailSection(title: "一句话定义", systemImage: "quote.opening") {
                        Text(term.summary)
                            .font(.body.weight(.medium))
                            .lineSpacing(4)
                    }

                    DetailSection(title: "详细解释", systemImage: "book.pages") {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(Array(term.explanation.enumerated()), id: \.offset) { _, paragraph in
                                Text(paragraph)
                                    .font(.body)
                                    .lineSpacing(4)
                            }
                        }
                    }

                    DetailSection(title: "现实例子", systemImage: "lightbulb") {
                        Text(term.example)
                            .font(.body)
                            .lineSpacing(4)
                    }

                    DetailSection(title: "常见误解", systemImage: "exclamationmark.triangle") {
                        Text(term.misconception)
                            .font(.body)
                            .lineSpacing(4)
                    }

                    DetailSection(title: "适用场景", systemImage: "pin") {
                        FlowLayout(spacing: 8) {
                            ForEach(term.useCases, id: \.self) { useCase in
                                Text(useCase)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(KATheme.ink.opacity(0.76))
                                    .lineLimit(2)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(KATheme.paperDeep.opacity(0.45), in: Capsule())
                            }
                        }
                    }

                    RelatedGraphView(
                        term: term,
                        repository: repository,
                        libraryStore: libraryStore,
                        navigationTrail: navigationTrail
                    )

                    DetailSection(title: "继续探索", systemImage: "arrow.triangle.branch") {
                        if term.paths.isEmpty {
                            EmptySketchCard(
                                systemImage: "point.3.connected.trianglepath.dotted",
                                title: "暂无路径",
                                message: "这个锚点还没有关联学习路径。"
                            )
                        } else {
                            VStack(alignment: .leading, spacing: 12) {
                                ForEach(Array(term.paths.enumerated()), id: \.offset) { index, path in
                                    PathRow(index: index + 1, termIds: path, repository: repository)
                                }
                            }
                        }
                    }
                }
                .padding(20)
                .padding(.bottom, 16)
            }
        }
        .navigationTitle(term.title)
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear {
            libraryStore.recordRecent(term.id)
            isFavorite = libraryStore.isFavorite(term.id)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    libraryStore.toggleFavorite(term.id)
                    isFavorite = libraryStore.isFavorite(term.id)
                } label: {
                    Image(systemName: isFavorite ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(isFavorite ? KATheme.sun : KATheme.anchorBlue)
                }
                .accessibilityLabel(isFavorite ? "取消收藏" : "收藏")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "anchor")
                    .font(.title.bold())
                    .foregroundStyle(KATheme.anchorBlue)
                    .frame(width: 54, height: 54)
                    .background(KATheme.washedBlue.opacity(0.42), in: Circle())

                Spacer()

                if isFavorite {
                    Label("已收藏", systemImage: "bookmark.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(KATheme.sun)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(KATheme.sun.opacity(0.12), in: Capsule())
                }
            }

            Text(term.title)
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(KATheme.anchorBlue)
                .lineLimit(3)
                .minimumScaleFactor(0.76)

            HStack(spacing: 10) {
                Text(term.discipline.displayName)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(KATheme.color(for: term.discipline).opacity(0.14), in: Capsule())
                    .foregroundStyle(KATheme.color(for: term.discipline))
            }

            if term.topics.isEmpty == false {
                FlowLayout(spacing: 8) {
                    ForEach(term.topics, id: \.self) { topic in
                        Text(topic)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(KATheme.ink.opacity(0.68))
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.52), in: Capsule())
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .parchmentCard(radius: 24, fill: Color(red: 1.00, green: 0.97, blue: 0.88).opacity(0.76))
    }
}

private struct DetailSection<Content: View>: View {
    let title: String
    let systemImage: String
    let content: Content

    init(title: String, systemImage: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.systemImage = systemImage
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: systemImage)
                .font(.headline.weight(.bold))
                .foregroundStyle(KATheme.ink)
            content
                .foregroundStyle(KATheme.ink.opacity(0.82))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .parchmentCard(radius: 18, fill: Color.white.opacity(0.64))
    }
}

private struct PathRow: View {
    let index: Int
    let termIds: [String]
    let repository: AnchorRepository

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("路径 \(index)")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(KATheme.ink.opacity(0.58))

            FlowLayout(spacing: 8) {
                ForEach(Array(termIds.enumerated()), id: \.offset) { offset, termId in
                    HStack(spacing: 8) {
                        Text(title(for: termId))
                            .font(.subheadline)
                            .foregroundStyle(KATheme.ink)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)

                        if offset < termIds.count - 1 {
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(KATheme.anchorBlue.opacity(0.56))
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(KATheme.paperDeep.opacity(0.42), in: Capsule())
                }
            }
        }
    }

    private func title(for termId: String) -> String {
        repository.term(id: termId)?.title ?? termId
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let availableWidth = proposal.replacingUnspecifiedDimensions().width
        let rows = rows(in: availableWidth, subviews: subviews)
        let height = rows.reduce(CGFloat.zero) { total, row in
            total + row.height
        } + spacing * CGFloat(max(rows.count - 1, 0))

        return CGSize(width: proposal.replacingUnspecifiedDimensions().width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = rows(in: bounds.width, subviews: subviews)
        var y = bounds.minY

        for row in rows {
            var x = bounds.minX
            for element in row.elements {
                element.subview.place(
                    at: CGPoint(x: x, y: y),
                    proposal: ProposedViewSize(width: element.size.width, height: element.size.height)
                )
                x += element.size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private func rows(in maxWidth: CGFloat, subviews: Subviews) -> [FlowRow] {
        var rows: [FlowRow] = []
        var currentRow = FlowRow()
        let availableWidth = max(maxWidth, 1)

        for subview in subviews {
            var size = measuredSize(for: subview, maxWidth: availableWidth)
            let proposedWidth = currentRow.width == 0 ? size.width : currentRow.width + spacing + size.width

            if proposedWidth > availableWidth, currentRow.elements.isEmpty == false {
                rows.append(currentRow)
                currentRow = FlowRow()
                size = measuredSize(for: subview, maxWidth: availableWidth)
            }

            currentRow.append(subview: subview, size: size, spacing: spacing)
        }

        if currentRow.elements.isEmpty == false {
            rows.append(currentRow)
        }

        return rows
    }

    private func measuredSize(for subview: LayoutSubviews.Element, maxWidth: CGFloat) -> CGSize {
        let proposedWidth = max(maxWidth, 1)
        let proposedSize = subview.sizeThatFits(ProposedViewSize(width: proposedWidth, height: nil))

        return CGSize(
            width: min(proposedSize.width, proposedWidth),
            height: proposedSize.height
        )
    }
}

private struct FlowRow {
    var elements: [FlowElement] = []
    var width: CGFloat = 0
    var height: CGFloat = 0

    mutating func append(subview: LayoutSubviews.Element, size: CGSize, spacing: CGFloat) {
        if elements.isEmpty {
            width = size.width
        } else {
            width += spacing + size.width
        }
        height = max(height, size.height)
        elements.append(FlowElement(subview: subview, size: size))
    }
}

private struct FlowElement {
    let subview: LayoutSubviews.Element
    let size: CGSize
}
