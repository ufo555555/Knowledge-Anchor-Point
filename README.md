# Knowledge Anchor Point

Knowledge Anchor Point 是一个用 SwiftUI 构建的 iOS 知识卡片应用。它把心理学、经济学、管理学、哲学、社会学、传播学、统计学、投资学中的关键概念整理成「知识锚点」，帮助用户快速理解概念、收藏重点，并沿着关联路径继续探索。

## 功能亮点

- 首页知识轮播：用视觉化卡片展示重点概念。
- 探索页：提供今日锚点、推荐概念和学科入口。
- 学科地图：按 8 个学科和主题浏览 207 个知识锚点。
- 词条详情：包含一句话定义、详细解释、现实例子、常见误解、适用场景和继续探索路径。
- 关联图谱：展示当前概念与相关概念之间的连接。
- 搜索：支持按标题、摘要和主题关键词检索。
- 收藏与最近浏览：通过本地 `UserDefaults` 保存个人学习记录。

## 技术栈

- Swift 6
- SwiftUI
- Swift Package Manager
- iOS 17+
- macOS 14+（核心包测试环境）

## 项目结构

```text
.
├── KnowledgeAnchorPointApp/        # iOS App SwiftUI 界面
├── Sources/KnowledgeAnchorCore/    # 可测试的核心模型、数据仓库和资源
├── Tests/KnowledgeAnchorCoreTests/ # 核心逻辑单元测试
├── Image/                          # 首页展示图片资源
├── docs/                           # 设计和发布记录
├── Package.swift                   # SwiftPM 包定义
└── README.md
```

## 快速开始

### 环境要求

- Xcode 16 或更新版本
- iOS 17 或更新版本的模拟器
- macOS 14 或更新版本

### 运行 App

1. 打开 `KnowledgeAnchorPoint.xcodeproj`。
2. 选择 `KnowledgeAnchorPoint` scheme。
3. 选择一个 iOS 模拟器或真机。
4. 点击 Run。

### 运行测试

```bash
swift test
```

测试会覆盖核心知识库加载、检索、关系校验，以及收藏/最近浏览等状态逻辑。

## 数据维护

知识卡片数据位于：

```text
Sources/KnowledgeAnchorCore/Resources/anchor_terms.json
```

每个锚点包含：

- `id`：稳定唯一标识。
- `title`：概念名称。
- `discipline`：所属学科。
- `topics`：主题标签。
- `summary`：一句话定义。
- `explanation`：详细解释段落。
- `example`：现实例子。
- `misconception`：常见误解。
- `useCases`：适用场景。
- `relatedIds`：相关概念。
- `paths`：继续探索路径。

修改数据后建议运行：

```bash
swift test
```

应用启动时也会校验关联关系，避免无效的相关概念或路径进入运行态。

## 视觉资源

首页图片资源放在 `Image/` 目录，当前包含：

- `知识锚点.png`
- `锚定效应.png`
- `损失厌恶.png`
- `沉没成本谬论.png`

如果添加新的首页卡片，请同步更新 `HomeView` 中的图片名称和词条 ID。

## 许可

当前仓库尚未声明开源许可。如需公开复用，请先补充合适的 LICENSE 文件。
