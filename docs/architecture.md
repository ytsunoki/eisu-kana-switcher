# アーキテクチャ

ソースは `eisu-kana-switcher/` にある。

| ファイル | 役割 |
|---|---|
| `CommandTapDetector.swift` | ⌘単押しの判定を行う純粋なステートマシン（`commandChanged` / `otherInput` / `reset`）。副作用なし |
| `KeyMonitor.swift` | `CGEventTap`（`.defaultTap`）でキーイベントを監視し、`CommandTapDetector` に渡す。イベントは常にそのまま通す |
| `InputSourceController.swift` | 入力ソースの取得は TIS API（`isJapanese` / `current`）、切り替えは JIS の英数/かなキーのイベント送信（`select`） |
| `Settings.swift` | `SwitchMode`（absolute / toggle）、`target(for:current:)`、`SettingsKey` |
| `eisu_kana_switcherApp.swift` | `MenuBarExtra` の UI、`PermissionState`（権限状態）、`AppDelegate`（監視開始・権限要求・1秒ごとの再試行・`handleTap`） |
| `AppIcon.icon` | Icon Composer 形式のアイコン（Liquid Glass 対応） |

## 切り替えモード
- absolute: 左⌘=英数、右⌘=かな
- toggle: どちらの⌘でも現在の入力ソースをトグル

## テスト
`eisu-kana-switcherTests/`（XCTest、ホストアプリ型）。判定ロジックと設定を対象にしている。キー監視、キーイベント送信、TIS は実機確認が必要。
