# Knowledge Anchor Point v1 Design

## Summary

Knowledge Anchor Point is an iPhone-first SwiftUI learning app for exploring psychology and economics concepts through curated entries and lightweight concept relationships. Version 1 focuses on a polished offline experience that can be submitted to the App Store without accounts, servers, AI generation, or cloud sync.

The product direction is a dual-entry exploration app:

- Users can browse a guided exploration surface when they do not know what to learn.
- Users can browse by discipline and topic when they have a clearer intent.
- Users can move from one concept to related concepts through small in-entry anchor graphs.

## Goals

- Ship a native iPhone app with a focused, reliable App Store-ready scope.
- Provide 100-150 curated psychology and economics entries.
- Make each concept independently understandable and connected to related concepts.
- Support offline use.
- Preserve useful personal state locally through favorites and recent viewing history.

## Non-Goals

- User accounts or cloud sync.
- AI-generated entries.
- User comments, community features, public sharing, or collaborative notes.
- A fully draggable, zoomable, map-scale knowledge graph.
- Courses, quizzes, check-ins, or full spaced repetition.
- Android, iPad-specific, or web versions.
- Subscriptions, in-app purchases, or paywalls.

## Target Platform

Version 1 targets iPhone only, implemented as a native SwiftUI app. The design should not block later iPad support, but iPad-specific layout work is outside the first release.

## Information Architecture

The app has three bottom tabs:

1. Explore
   - The main product entry.
   - Shows a daily anchor, recommended exploration paths, and a mixed psychology/economics concept surface.
   - Helps users start learning without needing a specific search query.

2. Disciplines
   - Provides structured browsing by Psychology and Economics.
   - Each discipline has topic groups.
   - Example psychology topics: cognitive biases, motivation, memory, social psychology.
   - Example economics topics: incentives, markets, game theory, behavioral economics.

3. Library
   - Shows favorites and recent entries.
   - Uses local-only storage.
   - Does not require sign-in.

Primary navigation flow:

```text
Explore / Disciplines / Search -> Term Detail -> Related Anchor -> Next Term Detail
```

## Term Detail Design

The term detail page is the core learning unit. Each entry includes:

- Title, discipline, topic labels, and a favorite action.
- One-sentence definition.
- Detailed explanation in 2-4 short paragraphs.
- A realistic example.
- Common misconception.
- Applicable scenarios.
- Related anchors shown as a small concept graph.
- Suggested exploration paths.

The term detail page should read as a concise learning card with enough substance for serious understanding. It should not feel like a long article or a course lesson.

## Knowledge Graph Design

Version 1 uses a two-layer graph approach:

- Lists and grouped browsing provide clear navigation.
- Each term detail page includes a small related-anchor graph.

The related graph places the current term at the center and shows 5-8 related concepts around it. Each related concept is tappable and navigates to its own detail page. The first version does not include free dragging, zooming, force-directed layout, or a full-screen graph map.

## Content Model

Content is bundled as an offline JSON resource. The app loads it at launch and exposes query methods through a repository layer.

Example entry shape:

```json
{
  "id": "loss-aversion",
  "title": "损失厌恶",
  "discipline": "economics",
  "topics": ["行为经济学", "决策"],
  "summary": "人们对损失的痛苦通常大于获得同等收益的快乐。",
  "explanation": ["段落 1", "段落 2"],
  "example": "比如投资者亏损后不愿卖出股票，因为确认亏损带来的痛苦更强。",
  "misconception": "损失厌恶不是单纯害怕风险，而是对损失本身赋予更高心理权重。",
  "useCases": ["投资决策", "产品定价", "谈判", "个人选择"],
  "relatedIds": ["prospect-theory", "endowment-effect", "sunk-cost-fallacy"],
  "paths": [
    ["loss-aversion", "endowment-effect", "prospect-theory"]
  ]
}
```

Recommended v1 content scale:

- 60-75 psychology entries.
- 60-75 economics entries.
- 5-8 related concept links per entry.
- 4-6 topic groups per discipline.

## App Architecture

The first implementation should keep the codebase small and explicit.

Suggested modules:

- Models
  - `AnchorTerm`
  - `Discipline`
  - `TopicGroup`
  - `ExplorePath`

- Data
  - `AnchorRepository`
  - Loads bundled JSON.
  - Provides lookups by id, discipline, topic, search query, related ids, and suggested paths.

- State
  - `UserLibraryStore`
  - Stores favorites and recent term ids locally.
  - Uses `UserDefaults` or another lightweight local-only persistence mechanism.

- Views
  - `RootTabView`
  - `ExploreView`
  - `DisciplineView`
  - `FavoritesView`
  - `SearchView`
  - `TermDetailView`
  - `RelatedGraphView`

- Resources
  - `anchor_terms.json`

## Core Screens

### Explore

Explore should feel like the default place to start. It includes:

- A daily anchor concept.
- Recommended exploration paths.
- A mixed set of psychology and economics anchors.
- A search affordance.

### Disciplines

Disciplines gives users a structured way to browse. It includes:

- Psychology and Economics entry points.
- Topic groups within each discipline.
- Lists of terms inside each topic.

### Library

Library includes:

- Favorites.
- Recently viewed terms.
- Empty states for users who have not saved or opened anything yet.

### Search

Search matches:

- Term title.
- Topic labels.
- Summary text.

Search should remain local and fast because all content is bundled.

### Term Detail

Term detail renders all standard entry fields and supports navigation into related anchors.

### Related Graph

Related graph is a stable, compact SwiftUI component. It should:

- Keep the current term visually centered.
- Show 5-8 related anchors.
- Avoid overlap on smaller iPhone screens.
- Allow tap navigation to related terms.
- Degrade gracefully when fewer related anchors exist.

## Error Handling

- If JSON loading fails, show a readable app-level fallback state instead of crashing.
- If an entry references a missing `relatedId`, omit that related node and surface the issue in tests.
- If a term has no related anchors, show a simple "No related anchors yet" state.
- If favorites or recents contain ids no longer present in content, ignore those ids.
- Long text should wrap cleanly and not overlap other UI.

## Testing Scope

Automated tests should cover:

- Bundled JSON parses into `AnchorTerm` values.
- Every `relatedId` resolves to an existing entry.
- Every path id resolves to an existing entry.
- Search matches title, topics, and summary.
- Favorites can be added, removed, and persisted.
- Recent term tracking stores and orders recent entries correctly.
- Detail view handles long text, missing related anchors, and empty local library state.

Manual visual verification should cover:

- Small iPhone viewport layout.
- Related graph overlap and tap targets.
- Empty favorites.
- Search with no results.
- Long Chinese text wrapping.

## App Store v1 Scope

The first App Store submission should present the app as an offline curated learning product. It should avoid claims that require server-side freshness, live expert review, or AI personalization.

Recommended positioning:

- "Explore psychology and economics concepts through curated knowledge anchors."
- "Learn concise definitions, examples, common misconceptions, use cases, and related ideas."
- "Works offline with a built-in concept library."

## Roadmap

### v1.1

- Add more entries.
- Improve search ranking.
- Improve recent-history surfacing.
- Add more curated exploration paths.

### v1.2

- Add mastered/read status.
- Add a daily anchor habit surface.
- Add lightweight review prompts.

### v2.0

- Add remote content updates.
- Add optional account sync.
- Add more disciplines.

### v3.0

- Add AI-assisted explanations.
- Add personalized learning paths.
- Add a full knowledge graph view.
