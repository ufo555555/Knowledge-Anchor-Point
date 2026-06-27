import SwiftUI
import KnowledgeAnchorCore

struct ExploreView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    private var dailyTerm: AnchorTerm? {
        repository.terms.first
    }

    private var featuredTerms: [AnchorTerm] {
        Array(repository.terms.dropFirst().prefix(8))
    }

    var body: some View {
        ZStack {
            ParchmentBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    hero

                    if let dailyTerm {
                        NavigationLink {
                            TermDetailView(term: dailyTerm, repository: repository, libraryStore: libraryStore)
                        } label: {
                            DailyAnchorCard(term: dailyTerm)
                        }
                        .buttonStyle(.plain)
                    }

                    disciplineRail

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: "推荐探索", subtitle: "从一个概念出发，连到下一张知识卡片")

                        ForEach(featuredTerms) { term in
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
                .padding(.top, 6)
                .padding(.bottom, 112)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            NavigationLink {
                SearchView(repository: repository, libraryStore: libraryStore)
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.headline)
                    .foregroundStyle(KATheme.anchorBlue)
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("知识锚点")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(KATheme.anchorBlue)
                        .minimumScaleFactor(0.76)

                    Text("锚定重点，连接知识，构建属于你的知识网络")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(KATheme.ink.opacity(0.72))
                        .lineSpacing(3)
                        .lineLimit(2)
                }

                Spacer(minLength: 12)

                AnchorBadge()
            }

            KnowledgeMapSketch()
                .frame(height: 86)
        }
        .padding(16)
        .parchmentCard(radius: 24, fill: Color.white.opacity(0.62))
    }

    private var disciplineRail: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "学科地图", subtitle: "\(Discipline.allCases.count) 个学科，\(repository.terms.count) 个锚点")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Discipline.allCases) { discipline in
                        NavigationLink {
                            DisciplinesView(repository: repository, libraryStore: libraryStore)
                        } label: {
                            DisciplinePill(
                                discipline: discipline,
                                count: repository.terms(in: discipline).count
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }
}

struct TermRow: View {
    let term: AnchorTerm

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(KATheme.color(for: term.discipline).opacity(0.18))
                .frame(width: 42, height: 42)
                .overlay {
                    Image(systemName: "tag")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(KATheme.color(for: term.discipline))
                }

            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .firstTextBaseline) {
                    Text(term.title)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(KATheme.ink)
                        .lineLimit(1)

                    Spacer(minLength: 8)

                    Text(term.discipline.displayName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(KATheme.color(for: term.discipline))
                        .lineLimit(1)
                }

                Text(term.summary)
                    .font(.subheadline)
                    .foregroundStyle(KATheme.ink.opacity(0.66))
                    .lineLimit(2)
                    .lineSpacing(2)
            }
        }
        .padding(14)
        .parchmentCard(radius: 16)
    }
}

private struct SectionHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(KATheme.ink)
            Text(subtitle)
                .font(.footnote)
                .foregroundStyle(KATheme.ink.opacity(0.58))
        }
    }
}

private struct DailyAnchorCard: View {
    let term: AnchorTerm

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("今日锚点", systemImage: "sparkles")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(KATheme.sun)
                Spacer()
                Text(term.discipline.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(KATheme.color(for: term.discipline))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(KATheme.color(for: term.discipline).opacity(0.12), in: Capsule())
            }

            Text(term.title)
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundStyle(KATheme.anchorBlue)
                .lineLimit(2)

            Text(term.summary)
                .font(.body)
                .foregroundStyle(KATheme.ink.opacity(0.72))
                .lineSpacing(4)

            HStack {
                Text("从理解到记忆，再到应用")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(KATheme.ink.opacity(0.58))
                Spacer()
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title2)
                    .foregroundStyle(KATheme.anchorBlue)
            }
        }
        .padding(18)
        .parchmentCard(radius: 22, fill: Color(red: 1.00, green: 0.97, blue: 0.88).opacity(0.82))
    }
}

private struct DisciplinePill: View {
    let discipline: Discipline
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "point.3.connected.trianglepath.dotted")
                .font(.title3.weight(.semibold))
                .foregroundStyle(KATheme.color(for: discipline))

            Text(discipline.displayName)
                .font(.headline.weight(.semibold))
                .foregroundStyle(KATheme.ink)

            Text("\(count) 个锚点")
                .font(.caption)
                .foregroundStyle(KATheme.ink.opacity(0.58))
        }
        .frame(width: 118, alignment: .leading)
        .padding(14)
        .parchmentCard(radius: 18, fill: KATheme.color(for: discipline).opacity(0.12))
    }
}

private struct AnchorBadge: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(KATheme.sun.opacity(0.18))
                .frame(width: 58, height: 58)
            Image(systemName: "link.circle.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(KATheme.anchorBlue)
        }
    }
}

private struct KnowledgeMapSketch: View {
    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height

            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: width * 0.12, y: height * 0.64))
                    path.addCurve(
                        to: CGPoint(x: width * 0.50, y: height * 0.34),
                        control1: CGPoint(x: width * 0.24, y: height * 0.18),
                        control2: CGPoint(x: width * 0.40, y: height * 0.82)
                    )
                    path.addCurve(
                        to: CGPoint(x: width * 0.88, y: height * 0.58),
                        control1: CGPoint(x: width * 0.62, y: height * 0.02),
                        control2: CGPoint(x: width * 0.76, y: height * 0.86)
                    )
                }
                .stroke(
                    KATheme.anchorBlue.opacity(0.34),
                    style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 7])
                )

                SketchNode(title: "核心概念", color: KATheme.sun)
                    .position(x: width * 0.50, y: height * 0.34)
                SketchNode(title: "知识链接", color: KATheme.anchorBlue)
                    .position(x: width * 0.16, y: height * 0.66)
                SketchNode(title: "关键记忆", color: KATheme.mint)
                    .position(x: width * 0.86, y: height * 0.58)
            }
        }
    }
}

private struct SketchNode: View {
    let title: String
    let color: Color

    var body: some View {
        Text(title)
            .font(.caption.weight(.bold))
            .foregroundStyle(KATheme.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.78), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(color.opacity(0.55), lineWidth: 1.2)
            }
    }
}
