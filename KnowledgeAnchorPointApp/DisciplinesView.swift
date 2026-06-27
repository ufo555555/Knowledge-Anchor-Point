import SwiftUI
import KnowledgeAnchorCore

struct DisciplinesView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        ZStack {
            ParchmentBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("学科地图")
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .foregroundStyle(KATheme.anchorBlue)
                        Text("像翻开贴满便签的笔记本一样，从学科和主题进入知识网络。")
                            .font(.callout)
                            .foregroundStyle(KATheme.ink.opacity(0.66))
                            .lineSpacing(3)
                    }
                    .padding(.top, 8)

                    ForEach(Discipline.allCases) { discipline in
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(discipline.displayName)
                                        .font(.title3.bold())
                                        .foregroundStyle(KATheme.ink)
                                    Text("\(repository.terms(in: discipline).count) 个锚点")
                                        .font(.footnote)
                                        .foregroundStyle(KATheme.ink.opacity(0.56))
                                }

                                Spacer()

                                Image(systemName: "paperclip")
                                    .font(.title2.weight(.semibold))
                                    .foregroundStyle(KATheme.color(for: discipline))
                                    .rotationEffect(.degrees(10))
                            }

                            ForEach(topics(in: discipline), id: \.self) { topic in
                                DisclosureGroup {
                                    VStack(spacing: 10) {
                                        ForEach(terms(in: discipline, topic: topic)) { term in
                                            NavigationLink {
                                                TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                                            } label: {
                                                TermRow(term: term)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.top, 10)
                                } label: {
                                    HStack {
                                        Text(topic)
                                            .font(.headline.weight(.semibold))
                                            .foregroundStyle(KATheme.ink)
                                        Spacer()
                                        Text("\(terms(in: discipline, topic: topic).count)")
                                            .font(.caption.weight(.bold))
                                            .foregroundStyle(KATheme.color(for: discipline))
                                            .padding(.horizontal, 9)
                                            .padding(.vertical, 5)
                                            .background(KATheme.color(for: discipline).opacity(0.12), in: Capsule())
                                    }
                                }
                                .tint(KATheme.color(for: discipline))
                                .padding(12)
                                .background(Color.white.opacity(0.58), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                        }
                        .padding(16)
                        .parchmentCard(radius: 22, fill: KATheme.color(for: discipline).opacity(0.10))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
        }
        .navigationTitle("学科")
        .navigationBarTitleDisplayMode(.inline)
        .scrollContentBackground(.hidden)
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    private func topics(in discipline: Discipline) -> [String] {
        let topics = repository.terms(in: discipline).flatMap(\.topics)
        return Array(Set(topics)).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    private func terms(in discipline: Discipline, topic: String) -> [AnchorTerm] {
        repository.terms(in: discipline).filter { term in
            term.topics.contains(topic)
        }
    }
}
