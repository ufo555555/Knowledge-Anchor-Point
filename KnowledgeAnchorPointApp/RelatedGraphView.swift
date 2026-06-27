import SwiftUI
import KnowledgeAnchorCore

struct RelatedGraphView: View {
    let term: AnchorTerm
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore
    let navigationTrail: [String]

    private var relatedTerms: [AnchorTerm] {
        repository.relatedTerms(for: term.id).filter { relatedTerm in
            navigationTrail.contains(relatedTerm.id) == false
        }
    }

    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: 140), spacing: 12)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("相关锚点", systemImage: "point.3.connected.trianglepath.dotted")
                .font(.headline.weight(.bold))
                .foregroundStyle(KATheme.ink)

            VStack(spacing: 12) {
                ZStack {
                    RelatedDottedLines()
                        .stroke(
                            KATheme.anchorBlue.opacity(0.28),
                            style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 7])
                        )
                        .frame(height: 74)

                    Text(term.title)
                        .font(.headline.weight(.bold))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(KATheme.anchorBlue.opacity(0.12), in: Capsule())
                        .foregroundStyle(KATheme.anchorBlue)
                        .frame(maxWidth: .infinity)
                }

                if relatedTerms.isEmpty {
                    EmptySketchCard(
                        systemImage: "point.3.connected.trianglepath.dotted",
                        title: "暂无相关锚点",
                        message: "继续探索后，这里会展示相关概念。"
                    )
                } else {
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 12) {
                        ForEach(relatedTerms) { relatedTerm in
                            NavigationLink {
                                TermDetailView(
                                    term: relatedTerm,
                                    repository: repository,
                                    libraryStore: libraryStore,
                                    navigationTrail: navigationTrail + [relatedTerm.id]
                                )
                            } label: {
                                RelatedTermCard(term: relatedTerm)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(14)
            .parchmentCard(radius: 20, fill: Color.white.opacity(0.56))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct RelatedDottedLines: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let points = [
            CGPoint(x: rect.minX + 18, y: rect.maxY - 10),
            CGPoint(x: rect.minX + rect.width * 0.28, y: rect.minY + 8),
            CGPoint(x: rect.maxX - rect.width * 0.28, y: rect.maxY - 8),
            CGPoint(x: rect.maxX - 18, y: rect.minY + 12)
        ]

        for point in points {
            path.move(to: center)
            path.addQuadCurve(to: point, control: CGPoint(x: (center.x + point.x) / 2, y: center.y - 24))
        }

        return path
    }
}

private struct RelatedTermCard: View {
    let term: AnchorTerm

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(term.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(KATheme.ink)
                .lineLimit(2)

            Text(term.discipline.displayName)
                .font(.caption)
                .foregroundStyle(KATheme.color(for: term.discipline))

            Text(term.summary)
                .font(.caption)
                .foregroundStyle(KATheme.ink.opacity(0.62))
                .lineLimit(3)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .background(Color.white.opacity(0.70), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(KATheme.color(for: term.discipline).opacity(0.22))
        }
    }
}
