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
            Text("相关锚点")
                .font(.headline)

            VStack(spacing: 12) {
                Text(term.title)
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(.blue.opacity(0.12), in: Capsule())
                    .foregroundStyle(.blue)
                    .frame(maxWidth: .infinity)

                if relatedTerms.isEmpty {
                    ContentUnavailableView(
                        "暂无相关锚点",
                        systemImage: "point.3.connected.trianglepath.dotted",
                        description: Text("继续探索后，这里会展示相关概念。")
                    )
                    .frame(minHeight: 140)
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
            .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct RelatedTermCard: View {
    let term: AnchorTerm

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(term.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(2)

            Text(term.discipline.displayName)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(term.summary)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .background(.background, in: RoundedRectangle(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .stroke(.secondary.opacity(0.15))
        }
    }
}
