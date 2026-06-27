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
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                DetailSection(title: "一句话定义") {
                    Text(term.summary)
                        .font(.body)
                }

                DetailSection(title: "详细解释") {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(term.explanation.enumerated()), id: \.offset) { _, paragraph in
                            Text(paragraph)
                                .font(.body)
                                .lineSpacing(3)
                        }
                    }
                }

                DetailSection(title: "现实例子") {
                    Text(term.example)
                        .font(.body)
                }

                DetailSection(title: "常见误解") {
                    Text(term.misconception)
                        .font(.body)
                }

                DetailSection(title: "适用场景") {
                    FlowLayout(spacing: 8) {
                        ForEach(term.useCases, id: \.self) { useCase in
                            Text(useCase)
                                .font(.subheadline)
                                .lineLimit(2)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(.thinMaterial, in: Capsule())
                        }
                    }
                }

                RelatedGraphView(
                    term: term,
                    repository: repository,
                    libraryStore: libraryStore,
                    navigationTrail: navigationTrail
                )

                DetailSection(title: "继续探索") {
                    if term.paths.isEmpty {
                        ContentUnavailableView(
                            "暂无路径",
                            systemImage: "point.3.connected.trianglepath.dotted",
                            description: Text("这个锚点还没有关联学习路径。")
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
        }
        .navigationTitle(term.title)
        .navigationBarTitleDisplayMode(.inline)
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
                }
                .accessibilityLabel(isFavorite ? "取消收藏" : "收藏")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(term.title)
                .font(.largeTitle.bold())

            HStack(spacing: 10) {
                Text(term.discipline.displayName)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.blue.opacity(0.12), in: Capsule())
                    .foregroundStyle(.blue)

                if isFavorite {
                    Label("已收藏", systemImage: "bookmark.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }

            if term.topics.isEmpty == false {
                FlowLayout(spacing: 8) {
                    ForEach(term.topics, id: \.self) { topic in
                        Text(topic)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.secondary.opacity(0.10), in: Capsule())
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct DetailSection<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            content
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
                .foregroundStyle(.secondary)

            FlowLayout(spacing: 8) {
                ForEach(Array(termIds.enumerated()), id: \.offset) { offset, termId in
                    HStack(spacing: 8) {
                        Text(title(for: termId))
                            .font(.subheadline)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)

                        if offset < termIds.count - 1 {
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(.thinMaterial, in: Capsule())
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
