# CLAUDE.md

このファイルはこのリポジトリでコードを扱う際の指針をClaudeに提供します。

## プロジェクト概要

**Pandemic iPadOS** はボードゲーム「パンデミック」をiPadで実装するプロジェクト。1台のiPadを複数人（2～4人）で共有しながらプレイする。

ゲームルールの詳細は `RULES.md` を参照。

## 開発環境

- **ターゲット** — iPadOS 26以上
- **Xcode** — 27以上
- **言語・UI** — Swift, SwiftUI
- **永続化** — UserDefaults（ゲーム状態の保存・復元、ユーザー設定）
- **外部通信** — 不要（iPad 単体のローカルプレイ）

## ディレクトリ構造

```
pandemic_ipad/
├── Pandemic/                 # Xcodeプロジェクト
│   ├── Pandemic/             # アプリケーションターゲット
│   │   ├── Sources/
│   │   │   ├── PandemicApp.swift
│   │   │   ├── ContentView.swift
│   │   │   └── Views/
│   │   │       ├── Game/
│   │   │       │   ├── GameView.swift
│   │   │       │   └── ViewModel/
│   │   │       │       └── GameViewModel.swift
│   │   │       ├── GameTracks/
│   │   │       │   ├── GameTracksView.swift
│   │   │       │   └── ViewModel/
│   │   │       │       └── GameTracksViewModel.swift
│   │   │       ├── Map/
│   │   │       │   ├── MapView.swift
│   │   │       │   └── ViewModel/
│   │   │       │       └── MapViewModel.swift
│   │   │       └── ...（その他の要素も同様）
│   │   ├── Resources/        # リソース（ローカライズなど）
│   │   └── Assets.xcassets/  # アセット（画像、色など）
│   └── Pandemic.xcodeproj/   # Xcodeプロジェクトファイル
├── RULES.md                  # ゲームルール定義
└── CLAUDE.md                 # このファイル
```

## アーキテクチャ方針

MVVM とクリーンアーキテクチャの原則に基づいた設計を目指す：

- **Model** — ゲームロジック、ドメインモデル、ルール検証
- **View** — SwiftUI コンポーネント、UI レイアウト
- **ViewModel** — UI 状態管理、ユーザー入力処理
- **レイヤー分離** — ビジネスロジックを UI から独立させ、テスト可能性と再利用性を確保

## 🚨 最重要項目

**推測で物を語らない。わかりませんと言い、確認してから答える。**

- ユーザーの指示は一字一句正確に読む
- 疑問や別の判断がある場合は、推測せずに確認する
- ファイルシステム構造、ビルド設定、コンパイラ挙動など確認可能なことは、実際に確認してから答える
- 指示された通りに実行する
- 確認なく別の判断をしない

## コーディングガイドライン

### ファイル構成と命名

- **1ファイル1View の厳守** — SwiftUI の View（構造体）は必ず個別ファイルにする
  - ファイル名 = View 名（例：`GameView.swift`, `PlayerCardBoxView.swift`）
  - 同一ファイル内に複数の View を定義しない
  - 軽微なコンポーネント（数行程度のヘルパー）でも個別ファイルを作成する
  - 例外なし

### ディレクトリ構造

- **`<要素名>/` ディレクトリ** — 各要素ごとにフォルダを作成
  - 例：`Game/`, `GameTracks/`, `Map/`, `PlayerCards/`
- **`<要素名>/<要素名>View.swift`** — View ファイル
  - 例：`Game/GameView.swift`, `Map/MapView.swift`
- **`<要素名>/ViewModel/<要素名>ViewModel.swift`** — ViewModel ファイル
  - 例：`Game/ViewModel/GameViewModel.swift`, `Map/ViewModel/MapViewModel.swift`
- **`Widgets/` ディレクトリ** — 細かい部品（軽微なコンポーネント）を配置
  - 複数の親 View から利用されるボタン、インジケーター、ラベルなど
  - 例：`Widgets/CureIcon.swift`
  - 1ファイル1View の鉄則は変わらず適用

### 状態管理

- **すべての状態変数は ViewModel で管理する** — View は UI 表示のみ
  - `@State` は View 内で使わない
  - `@ObservedObject` で ViewModel をバインド
  - ViewModel は `ObservableObject` を採用、`@Published` プロパティを定義
- **`@Published` は自動的に MainThread で UI 更新するため、ViewModel クラスに `@MainActor` を付与する必要はない**
  - バックグラウンドスレッドから `@Published` プロパティを更新する場合は `DispatchQueue.main.async` を使用
- 例外なし

### View 設計

- 依存性は `@ObservedObject` で ViewModel を受け取る
- ファイルサイズは 200行以下を目指す
- ボタン等のユーザーアクションから呼ぶ ViewModel のメソッドは `<機能>ButtonTapped()` と命名する
  - 例：`startGameButtonTapped()`, `randomizeRolesButtonTapped()`

### ViewModel と Repository の構成

ViewModel や Repository は下記の属性で区切り、`// MARK: - 属性名` として整理する。すべての属性を使うわけではなく、必要なものだけを使用する：

- **Enum** — ローカルな列挙型定義
- **State** — `@Published` で管理される状態変数
- **Property** — 計算プロパティ、定数、その他プロパティ
- **Dependency** — 依存性注入（他の ViewModel、Repository など）
- **Initialization** — `init()` メソッド
- **Action** — ユーザーアクション、業務ロジック
- **Private** — プライベートメソッド、ヘルパーメソッド

**例：**
```swift
@MainActor
final class MapViewModel: ObservableObject {
    // MARK: - Enum
    enum SortOption { case byName, byDistance }

    // MARK: - State
    @Published var cities: [City] = []
    @Published var selectedCityId: String?

    // MARK: - Property
    let minScale: CGFloat = 1.0
    let maxScale: CGFloat = 5.0

    // MARK: - Dependency
    private let mapRepository: MapRepository

    // MARK: - Initialization
    init(mapRepository: MapRepository) {
        self.mapRepository = mapRepository
    }

    // MARK: - Action
    func playersInCity(_ cityId: String) -> [(id: String, role: PlayerRole)] {
        // ...
    }

    // MARK: - Private
    private func calculateDistance() {
        // ...
    }
}
```

### リファクタリング時の注意

- **View と ViewModel は常に対で修正する** — View を分割したら、対応する ViewModel も一緒に確認・更新する
  - View の職責が変わったら、ViewModel から不要なプロパティを削除する
  - 逆に新しい View を追加したら、新しい ViewModel も作成する
- **不要なプロパティはすぐに削除する** — テンポラリなままにしない
- **構造変更時は全体の整合性を確認する** — 一部の View/ViewModel だけ修正して、他を見落とさない
  - チェックリスト：親 View で使用されているコンポーネント、不要になった状態変数、ファイルシステムの整理

## 参考資料

- `RULES.md` — 完全なゲームルール定義
