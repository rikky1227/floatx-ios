# FLOAT X（iOS版）Xcodeプロジェクト

Android版 FLOAT X の iOS 移植プロジェクトです。SwiftUI（Swift 5 / iOS 16以上 / iPhone専用、Bundle ID: `jp.muse.floatx`、iOS版 v1.1）。

> **大事な前提（正直な明記）**
> - このプロジェクトは Linux 環境で作成されており、**Xcode が無いためコンパイル検証はできていません**。`project.pbxproj` の参照整合性と Info.plist / JSON の構文チェックのみ実施済みです。Mac の Xcode で開いてビルド確認をしてください。
> - **署名は含まれていません**。署名は各自で取得・設定してください（手順は下記）。
> - AppIcon はプレースホルダ（空の appiconset）です。必要なら Xcode の Assets.xcassets からアイコン画像を設定してください。

## iOS版の仕様と制限（Android版との違い）

iOS の仕様上、Android版のような「他のアプリの上に常駐するオーバーレイサイドバー」は **作れません**（アプリ外にUIを出す仕組みがOSで許可されていません）。そのため iOS 版は **アプリ内サイドバー** 仕様です：

- FLOAT X アプリを開いている間だけ、左端スワイプ／メニューボタンでサイドバーが開きます。
- 他のアプリを使っている最中には呼び出せません。

その他の制限：

- **アプリ起動は URL スキーム方式**です。相手アプリが URL スキームに対応していないと直接開けません。その場合は Web 版 URL にフォールバックします（プリセットは Web URL を併記済み）。どちらの方法でも開けない場合はエラーを表示します。
- **App Store 検索から追加したアプリ**は、URL スキーム／ユニバーサルリンクに対応している場合にアプリ本体が開きますが、対応していない場合は **App Store のページや開発元の Web サイトが開くことがあります**（iOS の仕様上の限界です）。
- インストール済みアプリの一覧取得は iOS ではできないため、ランチャーは「プリセット＋自分で追加したリンク」で構成されます。
- 設定アプリを開く `App-Prefs:` スキームは審査・仕様上不安定なため使っていません。

## 実装済み機能

- **アプリ内サイドバー**: 左端スワイプ（DragGesture）／左上ボタンで開閉、アニメーション付き、背景タップ・✕・左スワイプで閉じる。幅は設定で 240〜360pt に変更でき保存される。ダークネイビー＋青アクセント、日本語 UI。
- **クイック起動ランチャー**（Android版と同じく「お気に入りが上の段、その他が下」のアイコン＋名前の一覧表示）:
  - プリセット：LINE（`line://`）、X（`twitter://`）、Instagram（`instagram://`）、YouTube（`youtube://`）、Google マップ（`comgooglemaps://`）、Google（Web）。各プリセットに Web フォールバック URL と実アイコン画像付き。
  - スキーム確認に必要な `LSApplicationQueriesSchemes` は Info.plist に列挙済み（line / twitter / instagram / youtube / comgooglemaps）。
  - カスタムリンクの追加・削除・↑↓並び替え・お気に入り。**自動並び替えはしません**（手動順をそのまま保存）。UserDefaults に JSON 保存。カスタムスキームは Info.plist 未宣言でも直接起動を試し、失敗したら Web URL にフォールバックする。
  - **App Store検索から追加**：設定のリンク管理でアプリ名を検索し、アイコン＋名前＋開発元を見てタップで追加できる（iTunes Search API 使用・キー不要）。主要アプリ（LINE / X / Instagram / YouTube / Google マップ）は bundleId から既知の URL スキームを自動で入れ、それ以外は開発元のサイト（無ければ App Store ページ）を Web リンクとして登録する。
  - **実アイコン表示**：プリセットと App Store から追加したリンクは、App Store のアートワーク画像をアイコンとして表示する（取得できない場合は名前の頭文字アイコン）。プリセットのアイコンURLは iTunes Lookup API で実取得したものを埋め込み済み。**すでに旧バージョンで保存したリンクには自動反映されないため、プリセットのアイコンを反映するには設定から「リンクと設定を初期化」を実行してください**（メモは残ります）。
- **ミニツール**（アプリ内で動作）:
  - 電卓：四則演算・括弧・%・小数対応の式計算
  - メモ：追加・一覧・削除（UserDefaults 保存）
  - タイマー：分・秒設定、スタート／一時停止／リセット
  - 検索：入力→Safari で Google 検索を開く
  - 時計：秒までライブ表示
- **設定**: サイドバー幅、ツールの表示 ON/OFF、リンク管理、リンクと設定の初期化。

## Mac での手順

### 実機で動かす（自分の署名を使う）

1. このプロジェクトを Mac にコピーし、Xcode（14.3 以降推奨）で `FloatX.xcodeproj` を開く。
2. 左ペインでプロジェクト「FloatX」→ ターゲット「FloatX」→ **Signing & Capabilities** で自分の Team（Apple ID / 開発者証明書）を選ぶ。Bundle ID `jp.muse.floatx` が自分の証明書で使えない場合は、末尾を変更してください（例：`jp.muse.floatx.riki`）。
3. iPhone を接続して選び、▶ Run でビルド＆インストール。
4. iPhone 側で「設定 → 一般 → VPNとデバイス管理」から開発者を信頼する（無料証明書の場合）。

### 未署名 .ipa を作る（署名は別途取る場合）

1. Xcode で Product → Archive（または `xcodebuild archive`）。
2. Organizer から .app を書き出すか、DerivedData 内の `FloatX.app` を取り出す。
3. フォルダ `Payload` を作り、その中に `FloatX.app` を入れる。
4. `Payload` を ZIP 圧縮し、拡張子を `.ipa` に変える → 未署名 IPA の完成（署名は各自の方法で付与してください）。

コマンドライン例：

```sh
xcodebuild -project FloatX.xcodeproj -scheme FloatX -configuration Release \
  -archivePath build/FloatX.xcarchive archive CODE_SIGNING_ALLOWED=NO
mkdir -p Payload
cp -R build/FloatX.xcarchive/Products/Applications/FloatX.app Payload/
zip -r FloatX-unsigned.ipa Payload
```

## ファイル構成

| ファイル | 役割 |
|---|---|
| `FloatX.xcodeproj/project.pbxproj` | Xcode プロジェクト定義 |
| `FloatX/FloatXApp.swift` | @main エントリ（SwiftUI App ライフサイクル） |
| `FloatX/AppState.swift` | データ型・状態管理・保存（UserDefaults＋JSON）・リンク起動ロジック |
| `FloatX/ContentView.swift` | メイン画面、アプリ内サイドバー、ランチャー |
| `FloatX/Tools.swift` | 電卓（計算エンジン含む）・メモ・タイマー・検索・時計 |
| `FloatX/SettingsView.swift` | 設定画面、リンク管理（追加・削除・並び替え・お気に入り） |
| `FloatX/Info.plist` | アプリ情報、`LSApplicationQueriesSchemes` |
| `FloatX/Assets.xcassets` | アイコン等（AppIcon はプレースホルダ） |
