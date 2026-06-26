# Knowledge Anchor Point iOS Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the first iPhone SwiftUI version of Knowledge Anchor Point with offline curated concept content, search, favorites, recent history, and a compact related-anchor graph.

**Architecture:** Start with a Swift Package that owns models, bundled JSON loading, search, relationship validation, and local library state so core behavior can be tested quickly. Then add the SwiftUI iOS app target and compose the app from focused views backed by the package APIs. Keep v1 offline-only and local-state-only.

**Tech Stack:** Swift 6 or current Xcode Swift, SwiftUI, XCTest, Foundation JSON decoding, UserDefaults for local state, bundled JSON resource.

---

## File Structure

Create this structure:

```text
KnowledgeAnchorPoint/
  Package.swift
  Sources/
    KnowledgeAnchorCore/
      Models/
        AnchorTerm.swift
        Discipline.swift
      Data/
        AnchorRepository.swift
        AnchorRepositoryError.swift
      State/
        UserLibraryStore.swift
      Resources/
        anchor_terms.json
  Tests/
    KnowledgeAnchorCoreTests/
      AnchorRepositoryTests.swift
      UserLibraryStoreTests.swift
KnowledgeAnchorPointApp/
  KnowledgeAnchorPointApp.swift
  RootTabView.swift
  ExploreView.swift
  DisciplinesView.swift
  LibraryView.swift
  SearchView.swift
  TermDetailView.swift
  RelatedGraphView.swift
```

Responsibilities:

- `KnowledgeAnchorCore` contains all non-UI behavior and must be testable without launching iOS Simulator.
- `anchor_terms.json` is the v1 offline content seed. It starts small for implementation and can grow to 100-150 entries.
- `KnowledgeAnchorPointApp` contains SwiftUI views only. It depends on `KnowledgeAnchorCore`.
- `AnchorRepository` loads and validates entries, exposes search, discipline filtering, id lookup, related lookup, and path lookup.
- `UserLibraryStore` manages favorites and recent ids through injectable `UserDefaults`.

## Scope Check

This plan implements a working v1 foundation and a small seed content library. It does not produce the full 100-150 final entries in one pass. Content expansion should be a later content-production task using the same JSON schema and validation tests.

## Tasks

### Task 1: Core Package Scaffold

**Files:**
- Create: `Package.swift`
- Create: `Sources/KnowledgeAnchorCore/Models/Discipline.swift`
- Create: `Sources/KnowledgeAnchorCore/Models/AnchorTerm.swift`
- Create: `Sources/KnowledgeAnchorCore/Data/AnchorRepositoryError.swift`
- Create: `Sources/KnowledgeAnchorCore/Resources/anchor_terms.json`
- Create: `Tests/KnowledgeAnchorCoreTests/AnchorRepositoryTests.swift`

- [ ] **Step 1: Write the package manifest**

Create `Package.swift`:

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "KnowledgeAnchorPoint",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "KnowledgeAnchorCore",
            targets: ["KnowledgeAnchorCore"]
        )
    ],
    targets: [
        .target(
            name: "KnowledgeAnchorCore",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "KnowledgeAnchorCoreTests",
            dependencies: ["KnowledgeAnchorCore"]
        )
    ]
)
```

- [ ] **Step 2: Add the discipline model**

Create `Sources/KnowledgeAnchorCore/Models/Discipline.swift`:

```swift
import Foundation

public enum Discipline: String, Codable, CaseIterable, Identifiable, Sendable {
    case psychology
    case economics

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .psychology:
            "心理学"
        case .economics:
            "经济学"
        }
    }
}
```

- [ ] **Step 3: Add the anchor term model**

Create `Sources/KnowledgeAnchorCore/Models/AnchorTerm.swift`:

```swift
import Foundation

public struct AnchorTerm: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let discipline: Discipline
    public let topics: [String]
    public let summary: String
    public let explanation: [String]
    public let example: String
    public let misconception: String
    public let useCases: [String]
    public let relatedIds: [String]
    public let paths: [[String]]

    public init(
        id: String,
        title: String,
        discipline: Discipline,
        topics: [String],
        summary: String,
        explanation: [String],
        example: String,
        misconception: String,
        useCases: [String],
        relatedIds: [String],
        paths: [[String]]
    ) {
        self.id = id
        self.title = title
        self.discipline = discipline
        self.topics = topics
        self.summary = summary
        self.explanation = explanation
        self.example = example
        self.misconception = misconception
        self.useCases = useCases
        self.relatedIds = relatedIds
        self.paths = paths
    }
}
```

- [ ] **Step 4: Add repository error types**

Create `Sources/KnowledgeAnchorCore/Data/AnchorRepositoryError.swift`:

```swift
import Foundation

public enum AnchorRepositoryError: Error, Equatable, LocalizedError {
    case resourceMissing(String)
    case invalidRelatedId(termId: String, relatedId: String)
    case invalidPathId(termId: String, pathId: String)

    public var errorDescription: String? {
        switch self {
        case .resourceMissing(let resource):
            "Missing bundled resource: \(resource)"
        case .invalidRelatedId(let termId, let relatedId):
            "Term \(termId) references missing related id \(relatedId)"
        case .invalidPathId(let termId, let pathId):
            "Term \(termId) references missing path id \(pathId)"
        }
    }
}
```

- [ ] **Step 5: Add seed JSON content**

Create `Sources/KnowledgeAnchorCore/Resources/anchor_terms.json`:

```json
[
  {
    "id": "loss-aversion",
    "title": "损失厌恶",
    "discipline": "economics",
    "topics": ["行为经济学", "决策"],
    "summary": "人们对损失的痛苦通常大于获得同等收益的快乐。",
    "explanation": [
      "损失厌恶描述的是人在面对收益和损失时并不完全对称。相同金额的损失通常比相同金额的获得更能影响人的情绪和选择。",
      "这个概念常用于解释投资、消费、谈判和产品定价中的非理性行为。"
    ],
    "example": "投资者亏损后迟迟不愿卖出股票，因为确认亏损带来的痛苦强过重新配置资金的理性收益。",
    "misconception": "损失厌恶不是单纯害怕风险，而是对损失本身赋予更高心理权重。",
    "useCases": ["投资决策", "产品定价", "谈判", "个人选择"],
    "relatedIds": ["prospect-theory", "endowment-effect", "sunk-cost-fallacy"],
    "paths": [
      ["loss-aversion", "endowment-effect", "prospect-theory"],
      ["loss-aversion", "sunk-cost-fallacy"]
    ]
  },
  {
    "id": "prospect-theory",
    "title": "前景理论",
    "discipline": "economics",
    "topics": ["行为经济学", "决策"],
    "summary": "人们会根据参考点评估收益和损失，而不是只看最终财富水平。",
    "explanation": [
      "前景理论认为，人在不确定情境下的决策会受到参考点、损失厌恶和概率权重的影响。",
      "它解释了为什么人在盈利时更保守，在亏损时反而可能更冒险。"
    ],
    "example": "同样是获得 100 元，如果一个人原本预期获得 200 元，他可能感到失落；如果原本预期没有收入，他会感到高兴。",
    "misconception": "前景理论不是说人永远不理性，而是指出人在风险决策中会稳定地偏离传统理性模型。",
    "useCases": ["投资行为", "保险", "营销", "风险沟通"],
    "relatedIds": ["loss-aversion", "endowment-effect"],
    "paths": [
      ["prospect-theory", "loss-aversion", "endowment-effect"]
    ]
  },
  {
    "id": "endowment-effect",
    "title": "禀赋效应",
    "discipline": "economics",
    "topics": ["行为经济学", "心理账户"],
    "summary": "人们一旦拥有某物，往往会高估它的价值。",
    "explanation": [
      "禀赋效应说明所有权会改变人对物品价值的判断。",
      "它和损失厌恶有关，因为放弃已经拥有的东西会被感受为一种损失。"
    ],
    "example": "一个人买到杯子后，愿意出售的价格可能明显高于他原本愿意购买的价格。",
    "misconception": "禀赋效应不是物品真的变得更有价值，而是拥有状态改变了人的主观估值。",
    "useCases": ["二手交易", "产品试用", "用户留存", "谈判"],
    "relatedIds": ["loss-aversion", "prospect-theory"],
    "paths": [
      ["endowment-effect", "loss-aversion", "prospect-theory"]
    ]
  },
  {
    "id": "sunk-cost-fallacy",
    "title": "沉没成本谬误",
    "discipline": "economics",
    "topics": ["决策", "行为经济学"],
    "summary": "人们会因为已经投入成本而继续坚持不值得的选择。",
    "explanation": [
      "沉没成本是已经发生且无法收回的成本。理性决策应关注未来成本和未来收益。",
      "沉没成本谬误出现时，人会把过去投入当成继续投入的理由。"
    ],
    "example": "一部电影很难看，但因为票已经买了，观众仍然坚持看完。",
    "misconception": "沉没成本谬误不是说过去经验不重要，而是说无法收回的投入不应单独决定未来选择。",
    "useCases": ["项目管理", "投资止损", "时间管理", "产品决策"],
    "relatedIds": ["loss-aversion", "commitment-escalation"],
    "paths": [
      ["sunk-cost-fallacy", "commitment-escalation"]
    ]
  },
  {
    "id": "commitment-escalation",
    "title": "承诺升级",
    "discipline": "psychology",
    "topics": ["社会心理", "决策"],
    "summary": "人在公开承诺后，可能会为了保持一致而加码错误选择。",
    "explanation": [
      "承诺升级指人在已经投入资源或公开表态后，即使证据变差，也继续强化原有决定。",
      "它常和面子、一致性需求、责任归因以及沉没成本交织在一起。"
    ],
    "example": "团队负责人公开支持某个项目后，即使数据持续变差，也继续追加预算以证明自己最初判断正确。",
    "misconception": "承诺升级不是坚持本身有问题，而是在新证据表明方向错误时仍然拒绝调整。",
    "useCases": ["组织决策", "项目复盘", "谈判", "个人目标管理"],
    "relatedIds": ["sunk-cost-fallacy", "cognitive-dissonance"],
    "paths": [
      ["commitment-escalation", "sunk-cost-fallacy"],
      ["commitment-escalation", "cognitive-dissonance"]
    ]
  },
  {
    "id": "cognitive-dissonance",
    "title": "认知失调",
    "discipline": "psychology",
    "topics": ["社会心理", "自我认知"],
    "summary": "当行为、信念或态度互相冲突时，人会感到不适并试图恢复一致。",
    "explanation": [
      "认知失调强调人会主动降低内在冲突带来的心理不适。",
      "常见方式包括改变信念、重新解释行为、寻找支持信息或贬低相反证据。"
    ],
    "example": "一个重视健康的人长期熬夜，可能会告诉自己工作特殊、以后会补回来，以缓解冲突感。",
    "misconception": "认知失调不是普通纠结，而是自我形象、行为和信念之间出现了需要被解释的冲突。",
    "useCases": ["习惯改变", "品牌选择", "组织行为", "自我反思"],
    "relatedIds": ["commitment-escalation", "confirmation-bias"],
    "paths": [
      ["cognitive-dissonance", "confirmation-bias"]
    ]
  },
  {
    "id": "confirmation-bias",
    "title": "确认偏误",
    "discipline": "psychology",
    "topics": ["认知偏差", "判断"],
    "summary": "人们更容易寻找、相信和记住支持自己原有观点的信息。",
    "explanation": [
      "确认偏误会让人对同一组事实做出选择性解读。",
      "它会强化既有信念，使讨论、投资判断和学习过程变得封闭。"
    ],
    "example": "投资者看好某家公司后，更愿意阅读利好分析，而忽略财务风险和竞争压力。",
    "misconception": "确认偏误不是只有固执的人才有，它是普通人在信息处理中的常见倾向。",
    "useCases": ["投资研究", "学习", "团队讨论", "媒体识读"],
    "relatedIds": ["cognitive-dissonance"],
    "paths": [
      ["confirmation-bias", "cognitive-dissonance"]
    ]
  }
]
```

- [ ] **Step 6: Write the first failing decode test**

Create `Tests/KnowledgeAnchorCoreTests/AnchorRepositoryTests.swift`:

```swift
import XCTest
@testable import KnowledgeAnchorCore

final class AnchorRepositoryTests: XCTestCase {
    func testBundledTermsDecode() throws {
        let terms = try AnchorRepository.loadBundledTerms()

        XCTAssertGreaterThanOrEqual(terms.count, 7)
        XCTAssertTrue(terms.contains { $0.id == "loss-aversion" })
        XCTAssertEqual(terms.first { $0.id == "loss-aversion" }?.title, "损失厌恶")
    }
}
```

- [ ] **Step 7: Run the test to verify it fails**

Run:

```bash
swift test --filter AnchorRepositoryTests/testBundledTermsDecode
```

Expected: FAIL because `AnchorRepository` does not exist yet.

- [ ] **Step 8: Commit scaffold**

```bash
git add Package.swift Sources Tests
git commit -m "test: add core package scaffold and seed content"
```

### Task 2: Repository Loading and Validation

**Files:**
- Create: `Sources/KnowledgeAnchorCore/Data/AnchorRepository.swift`
- Modify: `Tests/KnowledgeAnchorCoreTests/AnchorRepositoryTests.swift`

- [ ] **Step 1: Add repository validation tests**

Replace `Tests/KnowledgeAnchorCoreTests/AnchorRepositoryTests.swift` with:

```swift
import XCTest
@testable import KnowledgeAnchorCore

final class AnchorRepositoryTests: XCTestCase {
    func testBundledTermsDecode() throws {
        let terms = try AnchorRepository.loadBundledTerms()

        XCTAssertGreaterThanOrEqual(terms.count, 7)
        XCTAssertTrue(terms.contains { $0.id == "loss-aversion" })
        XCTAssertEqual(terms.first { $0.id == "loss-aversion" }?.title, "损失厌恶")
    }

    func testBundledTermsValidateRelationships() throws {
        let repository = try AnchorRepository.bundled()

        XCTAssertNoThrow(try repository.validateRelationships())
    }

    func testLookupByIdReturnsExpectedTerm() throws {
        let repository = try AnchorRepository.bundled()

        XCTAssertEqual(repository.term(id: "loss-aversion")?.title, "损失厌恶")
        XCTAssertNil(repository.term(id: "missing-id"))
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run:

```bash
swift test --filter AnchorRepositoryTests
```

Expected: FAIL because `AnchorRepository` has not been implemented.

- [ ] **Step 3: Implement repository loading and validation**

Create `Sources/KnowledgeAnchorCore/Data/AnchorRepository.swift`:

```swift
import Foundation

public final class AnchorRepository: Sendable {
    public let terms: [AnchorTerm]
    private let termsById: [String: AnchorTerm]

    public init(terms: [AnchorTerm]) {
        self.terms = terms
        self.termsById = Dictionary(uniqueKeysWithValues: terms.map { ($0.id, $0) })
    }

    public static func bundled() throws -> AnchorRepository {
        try AnchorRepository(terms: loadBundledTerms())
    }

    public static func loadBundledTerms() throws -> [AnchorTerm] {
        guard let url = Bundle.module.url(forResource: "anchor_terms", withExtension: "json") else {
            throw AnchorRepositoryError.resourceMissing("anchor_terms.json")
        }

        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([AnchorTerm].self, from: data)
    }

    public func term(id: String) -> AnchorTerm? {
        termsById[id]
    }

    public func validateRelationships() throws {
        for term in terms {
            for relatedId in term.relatedIds where termsById[relatedId] == nil {
                throw AnchorRepositoryError.invalidRelatedId(termId: term.id, relatedId: relatedId)
            }

            for path in term.paths {
                for pathId in path where termsById[pathId] == nil {
                    throw AnchorRepositoryError.invalidPathId(termId: term.id, pathId: pathId)
                }
            }
        }
    }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run:

```bash
swift test --filter AnchorRepositoryTests
```

Expected: PASS.

- [ ] **Step 5: Commit repository loading**

```bash
git add Sources/KnowledgeAnchorCore/Data/AnchorRepository.swift Tests/KnowledgeAnchorCoreTests/AnchorRepositoryTests.swift
git commit -m "feat: load and validate bundled anchor terms"
```

### Task 3: Repository Queries and Search

**Files:**
- Modify: `Sources/KnowledgeAnchorCore/Data/AnchorRepository.swift`
- Modify: `Tests/KnowledgeAnchorCoreTests/AnchorRepositoryTests.swift`

- [ ] **Step 1: Add query and search tests**

Append these tests inside `AnchorRepositoryTests`:

```swift
func testTermsCanBeFilteredByDiscipline() throws {
    let repository = try AnchorRepository.bundled()

    let economicsTerms = repository.terms(in: .economics)
    let psychologyTerms = repository.terms(in: .psychology)

    XCTAssertTrue(economicsTerms.contains { $0.id == "loss-aversion" })
    XCTAssertTrue(psychologyTerms.contains { $0.id == "cognitive-dissonance" })
    XCTAssertFalse(psychologyTerms.contains { $0.id == "loss-aversion" })
}

func testTermsCanBeFilteredByTopic() throws {
    let repository = try AnchorRepository.bundled()

    let behavioralTerms = repository.terms(matchingTopic: "行为经济学")

    XCTAssertTrue(behavioralTerms.contains { $0.id == "loss-aversion" })
    XCTAssertTrue(behavioralTerms.contains { $0.id == "prospect-theory" })
}

func testSearchMatchesTitleTopicsAndSummary() throws {
    let repository = try AnchorRepository.bundled()

    XCTAssertEqual(repository.search("损失").first?.id, "loss-aversion")
    XCTAssertTrue(repository.search("行为经济学").contains { $0.id == "prospect-theory" })
    XCTAssertTrue(repository.search("支持自己原有观点").contains { $0.id == "confirmation-bias" })
    XCTAssertTrue(repository.search("not-present").isEmpty)
}

func testRelatedTermsResolveInOriginalOrder() throws {
    let repository = try AnchorRepository.bundled()

    let related = repository.relatedTerms(for: "loss-aversion")

    XCTAssertEqual(related.map(\.id), ["prospect-theory", "endowment-effect", "sunk-cost-fallacy"])
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run:

```bash
swift test --filter AnchorRepositoryTests
```

Expected: FAIL because query and search APIs do not exist.

- [ ] **Step 3: Implement query and search APIs**

Replace `Sources/KnowledgeAnchorCore/Data/AnchorRepository.swift` with:

```swift
import Foundation

public final class AnchorRepository: Sendable {
    public let terms: [AnchorTerm]
    private let termsById: [String: AnchorTerm]

    public init(terms: [AnchorTerm]) {
        self.terms = terms
        self.termsById = Dictionary(uniqueKeysWithValues: terms.map { ($0.id, $0) })
    }

    public static func bundled() throws -> AnchorRepository {
        try AnchorRepository(terms: loadBundledTerms())
    }

    public static func loadBundledTerms() throws -> [AnchorTerm] {
        guard let url = Bundle.module.url(forResource: "anchor_terms", withExtension: "json") else {
            throw AnchorRepositoryError.resourceMissing("anchor_terms.json")
        }

        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([AnchorTerm].self, from: data)
    }

    public func term(id: String) -> AnchorTerm? {
        termsById[id]
    }

    public func terms(in discipline: Discipline) -> [AnchorTerm] {
        terms.filter { $0.discipline == discipline }
    }

    public func terms(matchingTopic topic: String) -> [AnchorTerm] {
        terms.filter { $0.topics.contains(topic) }
    }

    public func search(_ query: String) -> [AnchorTerm] {
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).localizedLowercase
        guard normalizedQuery.isEmpty == false else {
            return []
        }

        return terms.filter { term in
            term.title.localizedLowercase.contains(normalizedQuery)
                || term.summary.localizedLowercase.contains(normalizedQuery)
                || term.topics.contains { $0.localizedLowercase.contains(normalizedQuery) }
        }
    }

    public func relatedTerms(for termId: String) -> [AnchorTerm] {
        guard let term = termsById[termId] else {
            return []
        }

        return term.relatedIds.compactMap { termsById[$0] }
    }

    public func validateRelationships() throws {
        for term in terms {
            for relatedId in term.relatedIds where termsById[relatedId] == nil {
                throw AnchorRepositoryError.invalidRelatedId(termId: term.id, relatedId: relatedId)
            }

            for path in term.paths {
                for pathId in path where termsById[pathId] == nil {
                    throw AnchorRepositoryError.invalidPathId(termId: term.id, pathId: pathId)
                }
            }
        }
    }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run:

```bash
swift test --filter AnchorRepositoryTests
```

Expected: PASS.

- [ ] **Step 5: Commit repository queries**

```bash
git add Sources/KnowledgeAnchorCore/Data/AnchorRepository.swift Tests/KnowledgeAnchorCoreTests/AnchorRepositoryTests.swift
git commit -m "feat: add anchor repository queries"
```

### Task 4: Local Favorites and Recent History

**Files:**
- Create: `Sources/KnowledgeAnchorCore/State/UserLibraryStore.swift`
- Create: `Tests/KnowledgeAnchorCoreTests/UserLibraryStoreTests.swift`

- [ ] **Step 1: Write local state tests**

Create `Tests/KnowledgeAnchorCoreTests/UserLibraryStoreTests.swift`:

```swift
import XCTest
@testable import KnowledgeAnchorCore

final class UserLibraryStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "UserLibraryStoreTests-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)!
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        suiteName = nil
        super.tearDown()
    }

    func testFavoritesCanBeAddedRemovedAndPersisted() {
        let store = UserLibraryStore(userDefaults: defaults)

        store.addFavorite("loss-aversion")
        XCTAssertTrue(store.isFavorite("loss-aversion"))

        let reloaded = UserLibraryStore(userDefaults: defaults)
        XCTAssertTrue(reloaded.isFavorite("loss-aversion"))

        reloaded.removeFavorite("loss-aversion")
        XCTAssertFalse(reloaded.isFavorite("loss-aversion"))
    }

    func testRecentTermsAreUniqueAndMostRecentFirst() {
        let store = UserLibraryStore(userDefaults: defaults, maxRecentCount: 3)

        store.recordRecent("loss-aversion")
        store.recordRecent("prospect-theory")
        store.recordRecent("loss-aversion")
        store.recordRecent("endowment-effect")
        store.recordRecent("sunk-cost-fallacy")

        XCTAssertEqual(store.recentIds, ["sunk-cost-fallacy", "endowment-effect", "loss-aversion"])
    }
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run:

```bash
swift test --filter UserLibraryStoreTests
```

Expected: FAIL because `UserLibraryStore` does not exist.

- [ ] **Step 3: Implement local library store**

Create `Sources/KnowledgeAnchorCore/State/UserLibraryStore.swift`:

```swift
import Foundation

public final class UserLibraryStore {
    private enum Keys {
        static let favoriteIds = "knowledgeAnchor.favoriteIds"
        static let recentIds = "knowledgeAnchor.recentIds"
    }

    private let userDefaults: UserDefaults
    private let maxRecentCount: Int

    public init(userDefaults: UserDefaults = .standard, maxRecentCount: Int = 20) {
        self.userDefaults = userDefaults
        self.maxRecentCount = maxRecentCount
    }

    public var favoriteIds: [String] {
        userDefaults.stringArray(forKey: Keys.favoriteIds) ?? []
    }

    public var recentIds: [String] {
        userDefaults.stringArray(forKey: Keys.recentIds) ?? []
    }

    public func isFavorite(_ id: String) -> Bool {
        favoriteIds.contains(id)
    }

    public func addFavorite(_ id: String) {
        var ids = favoriteIds
        guard ids.contains(id) == false else {
            return
        }
        ids.append(id)
        userDefaults.set(ids, forKey: Keys.favoriteIds)
    }

    public func removeFavorite(_ id: String) {
        let ids = favoriteIds.filter { $0 != id }
        userDefaults.set(ids, forKey: Keys.favoriteIds)
    }

    public func toggleFavorite(_ id: String) {
        if isFavorite(id) {
            removeFavorite(id)
        } else {
            addFavorite(id)
        }
    }

    public func recordRecent(_ id: String) {
        var ids = recentIds.filter { $0 != id }
        ids.insert(id, at: 0)
        ids = Array(ids.prefix(maxRecentCount))
        userDefaults.set(ids, forKey: Keys.recentIds)
    }
}
```

- [ ] **Step 4: Run all package tests**

Run:

```bash
swift test
```

Expected: PASS.

- [ ] **Step 5: Commit local state**

```bash
git add Sources/KnowledgeAnchorCore/State/UserLibraryStore.swift Tests/KnowledgeAnchorCoreTests/UserLibraryStoreTests.swift
git commit -m "feat: add local user library store"
```

### Task 5: SwiftUI App Shell

**Files:**
- Create: `KnowledgeAnchorPointApp/KnowledgeAnchorPointApp.swift`
- Create: `KnowledgeAnchorPointApp/RootTabView.swift`

- [ ] **Step 1: Add the app entry point**

Create `KnowledgeAnchorPointApp/KnowledgeAnchorPointApp.swift`:

```swift
import SwiftUI
import KnowledgeAnchorCore

@main
struct KnowledgeAnchorPointApp: App {
    private let repository: AnchorRepository
    private let libraryStore = UserLibraryStore()

    init() {
        do {
            let repository = try AnchorRepository.bundled()
            try repository.validateRelationships()
            self.repository = repository
        } catch {
            self.repository = AnchorRepository(terms: [])
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(repository: repository, libraryStore: libraryStore)
        }
    }
}
```

- [ ] **Step 2: Add root tabs**

Create `KnowledgeAnchorPointApp/RootTabView.swift`:

```swift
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
```

- [ ] **Step 3: Create placeholder views so the app compiles**

Create `KnowledgeAnchorPointApp/ExploreView.swift`:

```swift
import SwiftUI
import KnowledgeAnchorCore

struct ExploreView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        Text("探索")
            .navigationTitle("知识锚点")
    }
}
```

Create `KnowledgeAnchorPointApp/DisciplinesView.swift`:

```swift
import SwiftUI
import KnowledgeAnchorCore

struct DisciplinesView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        Text("学科")
            .navigationTitle("学科")
    }
}
```

Create `KnowledgeAnchorPointApp/LibraryView.swift`:

```swift
import SwiftUI
import KnowledgeAnchorCore

struct LibraryView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        Text("收藏")
            .navigationTitle("收藏")
    }
}
```

- [ ] **Step 4: Wire these files into an iOS app target**

Use Xcode to create a new iOS App target named `KnowledgeAnchorPointApp` in this repository, then add the local Swift package at repository root as a dependency and link `KnowledgeAnchorCore` to the app target. Keep the existing files above as the app source files.

Expected project settings:

```text
Product Name: KnowledgeAnchorPoint
Interface: SwiftUI
Language: Swift
Minimum Deployment: iOS 17.0
Bundle Identifier: a reverse-DNS identifier owned by the developer
```

- [ ] **Step 5: Build app target**

Run:

```bash
xcodebuild -scheme KnowledgeAnchorPoint -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Expected: BUILD SUCCEEDED.

- [ ] **Step 6: Commit app shell**

```bash
git add KnowledgeAnchorPoint.xcodeproj KnowledgeAnchorPointApp
git commit -m "feat: add SwiftUI app shell"
```

### Task 6: Explore, Discipline, and Search Views

**Files:**
- Modify: `KnowledgeAnchorPointApp/ExploreView.swift`
- Modify: `KnowledgeAnchorPointApp/DisciplinesView.swift`
- Create: `KnowledgeAnchorPointApp/SearchView.swift`

- [ ] **Step 1: Implement Explore view**

Replace `KnowledgeAnchorPointApp/ExploreView.swift` with:

```swift
import SwiftUI
import KnowledgeAnchorCore

struct ExploreView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    private var dailyTerm: AnchorTerm? {
        repository.terms.first
    }

    var body: some View {
        List {
            if let dailyTerm {
                Section("今日锚点") {
                    NavigationLink {
                        TermDetailView(term: dailyTerm, repository: repository, libraryStore: libraryStore)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(dailyTerm.title)
                                .font(.headline)
                            Text(dailyTerm.summary)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Section("推荐探索") {
                ForEach(repository.terms.prefix(6)) { term in
                    NavigationLink {
                        TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                    } label: {
                        TermRow(term: term)
                    }
                }
            }
        }
        .navigationTitle("知识锚点")
        .searchable(text: .constant(""))
        .toolbar {
            NavigationLink {
                SearchView(repository: repository, libraryStore: libraryStore)
            } label: {
                Image(systemName: "magnifyingglass")
            }
        }
    }
}

struct TermRow: View {
    let term: AnchorTerm

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(term.title)
                    .font(.headline)
                Spacer()
                Text(term.discipline.displayName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Text(term.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
    }
}
```

- [ ] **Step 2: Implement Disciplines view**

Replace `KnowledgeAnchorPointApp/DisciplinesView.swift` with:

```swift
import SwiftUI
import KnowledgeAnchorCore

struct DisciplinesView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        List {
            ForEach(Discipline.allCases) { discipline in
                Section(discipline.displayName) {
                    ForEach(repository.terms(in: discipline)) { term in
                        NavigationLink {
                            TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                        } label: {
                            TermRow(term: term)
                        }
                    }
                }
            }
        }
        .navigationTitle("学科")
    }
}
```

- [ ] **Step 3: Implement Search view**

Create `KnowledgeAnchorPointApp/SearchView.swift`:

```swift
import SwiftUI
import KnowledgeAnchorCore

struct SearchView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore
    @State private var query = ""

    private var results: [AnchorTerm] {
        repository.search(query)
    }

    var body: some View {
        List {
            if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                ContentUnavailableView("搜索知识锚点", systemImage: "magnifyingglass", description: Text("输入词条、主题或摘要关键词。"))
            } else if results.isEmpty {
                ContentUnavailableView("没有结果", systemImage: "questionmark.circle", description: Text("换一个关键词试试。"))
            } else {
                ForEach(results) { term in
                    NavigationLink {
                        TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                    } label: {
                        TermRow(term: term)
                    }
                }
            }
        }
        .navigationTitle("搜索")
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always))
    }
}
```

- [ ] **Step 4: Build app target**

Run:

```bash
xcodebuild -scheme KnowledgeAnchorPoint -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Expected: BUILD SUCCEEDED.

- [ ] **Step 5: Commit browse and search views**

```bash
git add KnowledgeAnchorPointApp/ExploreView.swift KnowledgeAnchorPointApp/DisciplinesView.swift KnowledgeAnchorPointApp/SearchView.swift
git commit -m "feat: add exploration and search views"
```

### Task 7: Term Detail and Related Graph

**Files:**
- Create: `KnowledgeAnchorPointApp/TermDetailView.swift`
- Create: `KnowledgeAnchorPointApp/RelatedGraphView.swift`

- [ ] **Step 1: Implement term detail view**

Create `KnowledgeAnchorPointApp/TermDetailView.swift`:

```swift
import SwiftUI
import KnowledgeAnchorCore

struct TermDetailView: View {
    let term: AnchorTerm
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore
    @State private var isFavorite: Bool

    init(term: AnchorTerm, repository: AnchorRepository, libraryStore: UserLibraryStore) {
        self.term = term
        self.repository = repository
        self.libraryStore = libraryStore
        self._isFavorite = State(initialValue: libraryStore.isFavorite(term.id))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                section("一句话定义", term.summary)
                explanation
                section("现实例子", term.example)
                section("常见误解", term.misconception)
                useCases
                RelatedGraphView(term: term, relatedTerms: repository.relatedTerms(for: term.id), repository: repository, libraryStore: libraryStore)
                paths
            }
            .padding()
        }
        .navigationTitle(term.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            libraryStore.recordRecent(term.id)
        }
        .toolbar {
            Button {
                libraryStore.toggleFavorite(term.id)
                isFavorite = libraryStore.isFavorite(term.id)
            } label: {
                Image(systemName: isFavorite ? "bookmark.fill" : "bookmark")
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(term.title)
                .font(.largeTitle.bold())
            HStack {
                Text(term.discipline.displayName)
                ForEach(term.topics, id: \.self) { topic in
                    Text(topic)
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    private var explanation: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("详细解释")
                .font(.headline)
            ForEach(term.explanation, id: \.self) { paragraph in
                Text(paragraph)
                    .font(.body)
            }
        }
    }

    private var useCases: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("适用场景")
                .font(.headline)
            FlowLayout(items: term.useCases)
        }
    }

    private var paths: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("继续探索")
                .font(.headline)
            ForEach(term.paths, id: \.self) { path in
                Text(path.compactMap { repository.term(id: $0)?.title }.joined(separator: " -> "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func section(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
            Text(body)
                .font(.body)
        }
    }
}

struct FlowLayout: View {
    let items: [String]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.thinMaterial, in: Capsule())
            }
        }
    }
}
```

- [ ] **Step 2: Implement related graph view**

Create `KnowledgeAnchorPointApp/RelatedGraphView.swift`:

```swift
import SwiftUI
import KnowledgeAnchorCore

struct RelatedGraphView: View {
    let term: AnchorTerm
    let relatedTerms: [AnchorTerm]
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("相关锚点")
                .font(.headline)

            if relatedTerms.isEmpty {
                Text("暂无相关锚点")
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 12) {
                    Text(term.title)
                        .font(.headline)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.accentColor.opacity(0.15), in: Capsule())

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
                        ForEach(relatedTerms) { relatedTerm in
                            NavigationLink {
                                TermDetailView(term: relatedTerm, repository: repository, libraryStore: libraryStore)
                            } label: {
                                Text(relatedTerm.title)
                                    .font(.subheadline.weight(.medium))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .padding(.horizontal, 10)
                                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}
```

- [ ] **Step 3: Build app target**

Run:

```bash
xcodebuild -scheme KnowledgeAnchorPoint -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Expected: BUILD SUCCEEDED.

- [ ] **Step 4: Commit detail and graph views**

```bash
git add KnowledgeAnchorPointApp/TermDetailView.swift KnowledgeAnchorPointApp/RelatedGraphView.swift
git commit -m "feat: add term detail and related graph"
```

### Task 8: Library View

**Files:**
- Modify: `KnowledgeAnchorPointApp/LibraryView.swift`

- [ ] **Step 1: Implement library view**

Replace `KnowledgeAnchorPointApp/LibraryView.swift` with:

```swift
import SwiftUI
import KnowledgeAnchorCore

struct LibraryView: View {
    let repository: AnchorRepository
    let libraryStore: UserLibraryStore
    @State private var refreshToken = UUID()

    private var favoriteTerms: [AnchorTerm] {
        libraryStore.favoriteIds.compactMap { repository.term(id: $0) }
    }

    private var recentTerms: [AnchorTerm] {
        libraryStore.recentIds.compactMap { repository.term(id: $0) }
    }

    var body: some View {
        List {
            Section("收藏") {
                if favoriteTerms.isEmpty {
                    Text("还没有收藏的锚点")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(favoriteTerms) { term in
                        NavigationLink {
                            TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                        } label: {
                            TermRow(term: term)
                        }
                    }
                }
            }

            Section("最近浏览") {
                if recentTerms.isEmpty {
                    Text("打开一个词条后会显示在这里")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(recentTerms) { term in
                        NavigationLink {
                            TermDetailView(term: term, repository: repository, libraryStore: libraryStore)
                        } label: {
                            TermRow(term: term)
                        }
                    }
                }
            }
        }
        .id(refreshToken)
        .navigationTitle("收藏")
        .onAppear {
            refreshToken = UUID()
        }
    }
}
```

- [ ] **Step 2: Build app target**

Run:

```bash
xcodebuild -scheme KnowledgeAnchorPoint -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Expected: BUILD SUCCEEDED.

- [ ] **Step 3: Commit library view**

```bash
git add KnowledgeAnchorPointApp/LibraryView.swift
git commit -m "feat: add library view"
```

### Task 9: Verification and App Store Readiness Notes

**Files:**
- Modify: `docs/superpowers/specs/2026-06-26-knowledge-anchor-point-design.md`
- Create: `docs/app-store-v1-notes.md`

- [ ] **Step 1: Run package tests**

Run:

```bash
swift test
```

Expected: PASS.

- [ ] **Step 2: Build iPhone app**

Run:

```bash
xcodebuild -scheme KnowledgeAnchorPoint -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Expected: BUILD SUCCEEDED.

- [ ] **Step 3: Launch on Simulator for manual verification**

Run:

```bash
xcodebuild -scheme KnowledgeAnchorPoint -destination 'platform=iOS Simulator,name=iPhone 16' build
```

Then launch from Xcode or use XcodeBuildMCP simulator run tooling.

Expected manual checks:

```text
Explore tab opens and shows 今日锚点.
Disciplines tab shows 心理学 and 经济学 sections.
Search returns 损失厌恶 when querying 损失.
Term detail shows definition, explanation, example, misconception, use cases, related anchors, and paths.
Related anchor taps navigate to the next term.
Bookmark button toggles favorite state.
Library tab shows favorites and recent terms after navigation.
Long Chinese text wraps without overlap on a small iPhone simulator.
```

- [ ] **Step 4: Add App Store v1 notes**

Create `docs/app-store-v1-notes.md`:

```markdown
# App Store v1 Notes

## Product Positioning

Knowledge Anchor Point is an offline curated learning app for exploring psychology and economics concepts.

## v1 Claims To Use

- Explore psychology and economics concepts through curated knowledge anchors.
- Learn concise definitions, examples, misconceptions, use cases, and related ideas.
- Works offline with a built-in concept library.

## v1 Claims To Avoid

- Real-time updates.
- Expert-reviewed live content.
- AI-personalized learning paths.
- Complete psychology or economics coverage.
- Medical, financial, or professional advice.

## Review Notes

The app does not require login, does not collect personal information, and stores favorites and recent history locally on device.
```

- [ ] **Step 5: Commit verification notes**

```bash
git add docs/app-store-v1-notes.md
git commit -m "docs: add app store v1 notes"
```

## Plan Self-Review

Spec coverage:

- iPhone SwiftUI app: covered by Tasks 5-9.
- Offline curated content: covered by Tasks 1-3.
- Psychology and economics seed content: covered by Task 1, with later content expansion explicitly scoped outside this build pass.
- Search: covered by Tasks 3 and 6.
- Favorites and recents: covered by Tasks 4 and 8.
- Standard term detail fields: covered by Tasks 1 and 7.
- Related anchors and compact graph: covered by Tasks 2, 3, and 7.
- Error handling for missing relationships: covered by Task 2 validation and RelatedGraph empty state in Task 7.
- App Store positioning: covered by Task 9.

Placeholder scan:

- The plan contains no placeholder work items or vague test instructions.

Type consistency:

- `AnchorTerm`, `Discipline`, `AnchorRepository`, and `UserLibraryStore` names are consistent across tasks.
- `TermDetailView`, `RelatedGraphView`, `SearchView`, `ExploreView`, `DisciplinesView`, and `LibraryView` constructor signatures are consistent across tasks.
