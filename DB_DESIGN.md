# Pandemic iPad DB 設計書

**作成日**: 2026-10-21  
**対象**: ローカルストレージ（UserDefaults）

## 1. ER図

```
┌────────────────────────┐
│   Players (PK: id)     │
├────────────────────────┤
│ • id: String           │
│ • role: PlayerRole     │
└────────────────────────┘
         │
         │ FK
         ├──────────────────┬──────────────────┐
         │                  │                  │
         ↓                  ↓                  ↓
┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
│  CurrentTurn     │  │ PlayerState      │  │ (独立テーブル群) │
│  (PK: なし)      │  │  (PK: playerId)  │  │                  │
├──────────────────┤  ├──────────────────┤  │ CityStates       │
│ • currentPlayer  │  │ • playerId (FK)  │  │ InfectionState   │
│   Id (FK)        │  │ • hand: [String] │  │ OutbreakState    │
│ • phase          │  │ • currentCityId  │  │ CuresState       │
│ • actionCount    │  └──────────────────┘  │ PlayerCardDeck   │
└──────────────────┘                        │ InfectionCardDeck│
                                            └──────────────────┘
```

## 2. テーブル定義

### 2.1 Players テーブル

```swift
[Player]  // [Player] を直接 JSON エンコード

struct Player: Identifiable, Codable {
    let id: String
    let role: PlayerRole
}
```

**UserDefaults キー**: `"players"`

**役割**: プレイヤーの ID と役割を管理（マスタデータ）

---

### 2.2 CurrentTurn テーブル

```swift
struct CurrentTurn: Codable {
    var currentPlayerId: String
    var phase: Phase  // action, cardDraw, infection
    var actionCount: Int  // phase == .action の時は 1-4、それ以外は 0
}

enum Phase: String, Codable {
    case action = "action"
    case cardDraw = "cardDraw"
    case infection = "infection"
}
```

**UserDefaults キー**: `"currentTurn"`

**役割**: 現在のターン進行状態を管理

**注**: actionCount は phase が .action の時のみ意味を持つ（1-4）。それ以外の phase では 0 に自動倒される

---

### 2.3 PlayerState テーブル

```swift
[String: PlayerState]  // [playerId: state] を直接 JSON エンコード

struct PlayerState: Codable {
    let playerId: String
    var hand: [String]  // 都市カード ID 配列
    var currentCityId: String
}
```

**UserDefaults キー**: `"playerState"`

**役割**: 各プレイヤーの動的状態（手札、現在地）を管理

---

### 2.4 CityStates テーブル

```swift
[String: CityState]  // [cityId: state] を直接 JSON エンコード

struct CityState: Codable {
    let cityId: String
    var cubes: [VirusColor: Int]  // {blue: 2, yellow: 0, ...}
    var hasResearchStation: Bool
}
```

**UserDefaults キー**: `"cityStates"`

**役割**: 各都市の ウイルスキューブ数と研究施設有無を管理

**注**: ウイルス供給キューブ残数は CityStates から逆算可能（計算プロパティで実装）

---

### 2.5 PlayerCardDeck テーブル

```swift
struct PlayerCardDeck: Codable {
    var drawPile: [String]  // 残りのカード ID 配列（順序保持）
    var discardPile: [String]  // 捨て札（順序不要だが保持）
}
```

**UserDefaults キー**: `"playerCardDeck"`

**役割**: プレイヤーカード山札と捨て札を管理

---

### 2.6 InfectionCardDeck テーブル

```swift
struct InfectionCardDeck: Codable {
    var drawPile: [String]  // 残りの感染カード ID 配列（順序保持）
    var discardPile: [String]  // 捨て札
}
```

**UserDefaults キー**: `"infectionCardDeck"`

**役割**: 感染カード山札と捨て札を管理

---

### 2.7 InfectionState テーブル

```swift
struct InfectionState: Codable {
    var infectionRatePosition: Int  // 1-7
}
```

**UserDefaults キー**: `"infectionState"`

**役割**: 感染率の現在位置を管理

---

### 2.8 OutbreakState テーブル

```swift
struct OutbreakState: Codable {
    var outbreakCount: Int  // 0-8
}
```

**UserDefaults キー**: `"outbreakState"`

**役割**: アウトブレイク数を管理

---

### 2.9 CuresState テーブル

```swift
struct CuresState: Codable {
    var blue: CureStatus
    var yellow: CureStatus
    var black: CureStatus
    var red: CureStatus
}

enum CureStatus: String, Codable {
    case notDiscovered = "not_discovered"
    case discovered = "discovered"
    case eradicated = "eradicated"
}
```

**UserDefaults キー**: `"curesState"`

**役割**: 治療薬の発見・根絶状態を管理

---

## 3. UserDefaults キー一覧

| テーブル | キー | 型 |
|---------|------|-----|
| Players | `"players"` | JSON |
| CurrentTurn | `"currentTurn"` | JSON |
| PlayerState | `"playerState"` | JSON |
| CityStates | `"cityStates"` | JSON |
| PlayerCardDeck | `"playerCardDeck"` | JSON |
| InfectionCardDeck | `"infectionCardDeck"` | JSON |
| InfectionState | `"infectionState"` | JSON |
| OutbreakState | `"outbreakState"` | JSON |
| CuresState | `"curesState"` | JSON |

## 4. ViewModel との対応

| ViewModel | 読み込み | 書き込み |
|-----------|--------|--------|
| MapViewModel | cityStates, playerState | cityStates, playerState |
| GameViewModel | currentTurn, players, playerState | currentTurn, playerState |
| PlayerCardsAreaViewModel | players, playerState | playerState (hand のみ) |
| InfectionRateViewModel | infectionState | infectionState |
| InfectionDeckViewModel | playerCardDeck, infectionCardDeck | playerCardDeck, infectionCardDeck |
| OutbreakViewModel | outbreakState | outbreakState |
| CuresDiscoveredViewModel | curesState | curesState |
| VirusCubeRemainingViewModel | cityStates（逆算） | - |

## 5. 保存・読み込みフロー

### 5.1 新規ゲーム開始

```
「新規ゲーム」タップ
  ↓
セットアップ実行（RULES.md に従う）
  ↓
各テーブルインスタンス作成
  ↓
各テーブルを JSON エンコード → UserDefaults に保存
  ↓
各 ViewModel に展開 → GameView 表示
```

### 5.2 ゲーム続行

```
「続きから」タップ
  ↓
全テーブルキーの存在確認
  ├─ 全て存在 → 読み込み進行
  └─ 1つでも欠ける → 「新規ゲーム」へ
  ↓
各テーブルを UserDefaults から読み込み → JSON デコード
  ↓
各 ViewModel に展開 → GameView 表示
```

### 5.3 ゲーム進行中の自動セーブ

```
ViewModel の @Published 変更検知
  ↓
対応テーブルのみ再構成
  ↓
JSON エンコード → UserDefaults に上書き保存
```

**例**: プレイヤーが都市移動
- PlayerState テーブルのみ更新
- その他のテーブルは変更されない

### 5.4 ゲーム終了（勝利・敗北）

```
勝利 / 敗北 判定
  ↓
ゲーム終了画面表示
  ↓
ユーザーが「メニューに戻る」タップ
  ↓
全テーブルキーを UserDefaults から削除：
  - "players"
  - "currentTurn"
  - "playerState"
  - "cityStates"
  - "playerCardDeck"
  - "infectionCardDeck"
  - "infectionState"
  - "outbreakState"
  - "curesState"
  ↓
メニュー画面へ
```

## 6. 実装ファイル構成

```
Sources/
├── Domain/
│   ├── Entities/
│   │   ├── Player.swift
│   │   ├── PlayerRole.swift
│   │   ├── VirusColor.swift
│   │   ├── CureStatus.swift
│   │   ├── City.swift
│   │   └── CityEdge.swift
│   └── Utilities/
│
├── Data/
│   └── Models/
│       ├── CurrentTurn.swift
│       ├── PlayerState.swift
│       ├── CityState.swift
│       ├── PlayerCardDeck.swift
│       ├── InfectionCardDeck.swift
│       ├── InfectionState.swift
│       ├── OutbreakState.swift
│       └── CuresState.swift
│
└── Presentation/
    ├── ViewModels/
    └── Views/
```

## 7. 起動時の判定ロジック

```swift
func hasActiveGame() -> Bool {
    let keys = [
        "players",
        "currentTurn",
        "playerState",
        "cityStates",
        "playerCardDeck",
        "infectionCardDeck",
        "infectionState",
        "outbreakState",
        "curesState"
    ]
    return keys.allSatisfy { key in
        UserDefaults.standard.object(forKey: key) != nil
    }
}
```

**使用場面**: メニュー画面で「続きから」ボタンの表示・非表示を判定

## 8. 実装チェックリスト

- [ ] 各テーブル Codable struct 作成
- [ ] GameStateManager クラス作成（save/load/delete メソッド）
- [ ] 起動時 hasActiveGame() で判定
- [ ] メニュー画面で「新規」「続き」分岐
- [ ] ゲーム進行中の自動セーブ（各 ViewModel が変更時に呼び出し）
- [ ] ゲーム終了時の全テーブル削除処理
- [ ] エラーハンドリング（デコード失敗時など）
- [ ] VirusCubeRemainingViewModel で CityStates から逆算
