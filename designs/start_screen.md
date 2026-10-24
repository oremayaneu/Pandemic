# スタート画面 設計書

## 概要
スタート画面は、新規ゲーム開始と続きゲーム再開を切り替えるTabView。新規ゲーム時はプレイヤー数・難易度・役職を選択し、ゲーム初期化を行う。続き再開時はセーブデータから復元してゲーム画面へ遷移する。

## 画面構成

### 基本レイアウト
- TopView: NavigationStack（全体制御）
- 親View: TabView（2つのタブ）
  - タブ1: NewGameView（新規ゲーム）
  - タブ2: ResumeGameView（続きから再開）
- 背景色: RGB(17, 33, 73) — ゲーム盤と同じ深い青色
- テキスト色: 白（全体）
- ナビゲーションタイトル: 「パンデミック」

### ツールバー
**iOS（iPad）:**
- 右: ヘルプボタン（？アイコン）
  - タップ時: RoleDescriptionsPanel を inspector で表示

**macOS:**
- 自動配置: ヘルプボタン

## ビューの構成

### 1. StartView（親View）
```
TabView {
  NewGameView → "新規" タブ（plus.circle.fill）
  ResumeGameView → "再開" タブ（arrow.counterclockwise）
}
.navigationTitle("パンデミック")
.toolbar { ヘルプボタン }
.inspector { RoleDescriptionsPanel }
```

### 2. NewGameView（新規ゲーム用）
`VStack(spacing: 40)`で構成：

#### 上部：ScrollView
- **セクション1: プレイヤー数**
  - タイトル: 「プレイヤー数」
  - ボタン: 「2人」「3人」「4人」（HStack、均等配分）
  - 選択状態: 選択済みは青、未選択はグレー

- **セクション2: 難易度**
  - タイトル: 「難易度」
  - ボタン: 3つ（VStack）
    - 「入門」（Color.green） → エピデミック4枚
    - 「標準」（Color.orange） → エピデミック5枚
    - 「英雄的」（Color.red） → エピデミック6枚
  - 選択状態: 選択済みはボタン色、未選択はグレー

- **セクション3: 役職選択**（プレイヤー数選択後に表示）
  - タイトル: 「役職選択」
  - サブボタン: 「ランダム」（ロール再ランダマイズ）
  - 各プレイヤーごと:
    - プレイヤーラベル: 「プレイヤー 1」
    - Picker: ドロップダウンメニュー（PlayerRole 選択）
  - 役職の重複不可（validation）

#### 下部：ゲーム開始ボタン
- テキスト: 「ゲーム開始」
- 状態: 条件達成時は青、未達成はグレーで disabled
- 条件: プレイヤー数 AND 難易度 AND 全役職選択 AND 役職が重複しない

### 3. ResumeGameView（続きから再開用）
`VStack(spacing: 40)`で構成：

#### 上部：ScrollView
- **セーブデータ表示エリア**
  - タイトル: 「セーブデータ」
  - TODO: セーブデータ検出時に一覧表示
  - 現在: 「セーブデータがありません」をグレーで表示

#### 下部：ゲーム再開ボタン
- テキスト: 「ゲームを再開」
- 状態: セーブデータがない場合は disabled
- TODO: データ復元処理未実装

### 4. RoleDescriptionsPanel（ヘルプパネル）
Swift標準 `inspector` で右側に表示（detents: 50%, large）

**コンテンツ:**
- タイトル: 「役職説明」
- 各役職ごと（ForEach）:
  - カラーサークル（役職色）
  - 役職名: displayName（日本語）
  - 能力説明: abilityText（ゲーム原文）
  - 背景: systemGray6 で角丸ボックス
  - 横幅: maxWidth: .infinity で画面幅に揃える

## 状態管理（StartViewModel）

### State（@Published）
```swift
@Published var selectedPlayerCount: Int?
@Published var selectedDifficulty: Difficulty?
@Published var selectedRoles: [PlayerRole] = []
@Published var isReadyToStart: Bool = false
@Published var isNavigatingToGame: Bool = false
@Published var showRoleInfo: Bool = false
@Published var hasGameInProgress: Bool = false
```

### ViewModel Method

#### NewGameView 用
- `selectPlayerCount(_ count: Int)` — プレイヤー数選択時、ロール自動ランダム化
- `selectDifficulty(_ difficulty: Difficulty)` — 難易度選択
- `selectRole(for playerIndex: Int, role: PlayerRole)` — 役職選択
- `randomizeRolesButtonTapped()` — ランダムボタン押下時
- `startGameButtonTapped()` — ゲーム開始ボタン押下時、ゲーム初期化実行

#### ResumeGameView 用
- `resumeGameButtonTapped()` — 再開ボタン押下時、セーブデータ復元実行

#### 共通
- `toolButtonTapped()` — ヘルプボタン押下時、showRoleInfo トグル

### Private Method

#### Validation & Calculation
- `updateReadyState()` — isReadyToStart を再計算
- `allRolesAreUnique(_ roles: [PlayerRole])` → Bool — 役職重複チェック
- `assignRandomRoles(for count: Int)` — ロール自動割当（重複なし）

#### Game Initialize
- `checkGameInProgress()` — ゲーム状態確認（セーブデータ有無）
- `initializeGame(...)` — ゲーム初期化処理（TODO）

## ディレクトリ構成

```
Views/Start/
├── StartView.swift                    # TabView 親
├── Widgets/
│   ├── NewGameView.swift              # 新規ゲーム画面
│   ├── ResumeGameView.swift           # 続きから再開画面
│   └── RoleDescriptionsPanel.swift    # ヘルプパネル
└── ViewModel/
    └── StartViewModel.swift           # 状態管理
```

## インタラクション

### タブ切り替え
- TabView でスワイプ / タップで切り替え
- 各タブは独立した状態管理

### ボタン状態
- プレイヤー数未選択 → 役職選択セクションは非表示
- プレイヤー数選択 → 役職選択セクション表示、ロール自動ランダム化
- 条件不足 → ゲーム開始ボタン disabled

### ヘルプパネル
- ？ボタン押下 → inspector で右側パネル表示
- Scroll可能（パネル内スクロール）
- パネル詳細は `RoleDescriptionsPanel` を参照

## デザイン確定事項

- ✅ TabView による2つの導線（新規 / 続き）
- ✅ プレイヤー数 2-4 人をサポート
- ✅ 難易度 3段階（入門 / 標準 / 英雄的）
- ✅ 役職 7種類、重複不可
- ✅ Swift標準 `inspector` でヘルプパネル表示
- ✅ navigationTitle + navigationBarTitleDisplayMode でタイトル配置

## 実装予定（TODO）

- [ ] セーブデータ検出実装（UserDefaults）
- [ ] セーブデータ一覧表示と選択
- [ ] ゲーム初期化処理の完全実装
- [ ] セーブデータ復元処理の実装
- [ ] Previewの検証と UI レイアウト確認
