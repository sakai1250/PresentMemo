# 修正内容の確認 (Walkthrough): ユーザー体験向上 & セリフコピペ機能

本ドキュメントでは、実装された新機能およびUX改善の内容、各変更ファイル、動作確認手順をまとめます。

---

## 1. 実装内容の全体像

### A. セリフコピペ機能（3つのアプローチ）
1. **アプローチ1: 原稿から重要単語デッキを自動生成 (`ScriptImportView.swift`)**
   - 原稿を貼り付けると、文字数および推定スピーチ時間（日本語平均約300字/分）をリアルタイムに算出。
   - 自然言語トークナイザー（文脈・品詞・句読点解析）により、プレゼン原稿からキーワード・専門用語を自動抽出し、表面「用語」、裏面「文脈・解説」のフラッシュカードを自動生成。
2. **アプローチ2: スライドにセリフ・原稿を一括流し込み (`BatchSlideNotesSheet.swift`)**
   - デッキ詳細画面（`DeckDetailView`）のスライドノート一覧から「原稿一括流し込み」シートを起動可能。
   - `[1]`, `Slide 1:`, `スライド1` 等の番号マーカー、あるいは空行による段落区切りを自動判別し、各スライドのノート（セリフ）へ一括で割り当て。
   - スライドごとのプレビューを確認後、ワンタップでデッキに適用。
3. **アプローチ3: セリフそのものを暗記・聞き流し (`ScriptImportView.swift`)**
   - セリフ暗記タブを選択することで、原稿をスライド/段落ごとにカード化。
   - 表面に「スライド・段落番号 / 出だし」、裏面に「セリフ全文」を設定し、聞き流しやカード学習でセリフそのものを暗記可能。

---

### B. Phase 1 (即効性・基盤)
1. **学習・クイズ進捗保存の完全連携 (`CardStudyView.swift`, `QuizView.swift`, `QuizViewModel.swift`)**
   - `deckVM` を親環境から確実に同期し、カードのスワイプ学習やクイズ回答時の習得度（mastery: 0〜5）が正しく永続化。
2. **クイズの弱点リベンジ機能**
   - 不正解だったカードを自動記録し、結果画面で「間違えた問題だけ再挑戦 (%d問)」ボタンを表示。間違えた問題だけを集中復習可能。
   - 回答時の触覚フィードバック（正解: success, 不正解: error）。
3. **ホーム画面からのインポート直結動線 (`HomeView.swift`)**
   - ホーム画面のモードカード（原稿コピペ、PowerPoint、PDF）をタップすると、直接それぞれのインポート画面が立ち上がる直結動線を構築。

---

### C. Phase 2 (操作性・心地よさ)
1. **フラッシュカードのスワイプ操作 & 触覚振動 (`CardStudyView.swift`, `FlipCardView.swift`)**
   - カードを左右にドラッグして直感的に「覚えた（右スワイプ）」「復習（左スワイプ）」を選択可能。
   - ドラッグ量に応じたカードの傾きと、緑の「覚えた」/ 赤の「復習」スタンプの動的表示。
   - カードタップ時のめくり触覚、スワイプ完了時のフィードバック、音声TTS読み上げボタンを搭載。
2. **聞き流しモードのバックグラウンド再生 & 速度変更 (`ListeningModeView.swift`)**
   - `AVAudioSession` カテゴリを `.playback` / `.spokenAudio` に設定し、画面ロック時や別画面への遷移時でも音声が継続。
   - 4段階の再生速度（0.8x, 1.0x, 1.2x, 1.5x）切り替えUIを追加。

---

### D. Phase 3 (独自価値・プレゼン特化)
1. **発表日カウントダウン機能 (`Deck.swift`, `HomeView.swift`, `DeckDetailView.swift`, `CreateDeckView.swift`)**
   - 各デッキに発表予定日（`targetPresentationDate: Date?`）を設定可能。
   - 残り日数（「本番まで あと○日」「🔥 今日が本番です！」「本番終了」）のバッジをホーム画面およびデッキ詳細画面に表示。
   - デッキ詳細画面からいつでも発表日の変更・解除が可能。
2. **リハーサルの経過時間計測 & スライド逆引き (`RehearsalView.swift`, `RehearsalViewModel.swift`, `CardStudyView.swift`)**
   - リハーサル中に「全体の総経過時間タイマー」と「現在スライドの滞在時間」を常時リアルタイム計測・表示。
   - 画面左上の「終了」ボタンまたは最終スライド到達時に「リハーサル結果サマリー」画面を表示し、スライドごとの所要時間を一覧で振り返り可能。
   - フラッシュカード学習中（`CardStudyView`）に、カードが元々どのスライドから抽出されたかを確認できる「スライド ○ を確認」逆引きプレビューボタンを搭載。

---

## 2. 変更ファイル一覧

| ファイルパス | 主な変更内容 |
|---|---|
| `PresentMemo/Models/AppMode.swift` | `.scriptPaste` モードの追加（アイコン、色、文言設定） |
| `PresentMemo/Models/Deck.swift` | `targetPresentationDate`、残り日数プロパティ追加 |
| `PresentMemo/Views/BatchSlideNotesSheet.swift` | **【新規】** 原稿一括流し込み・スライド自動分割シート |
| `PresentMemo/Views/ScriptImportView.swift` | **【新規】** 原稿分析・重要単語抽出・セリフ暗記カード生成 |
| `PresentMemo/ViewModels/QuizViewModel.swift` | `wrongQuestions` 記録、`restartWrongOnly()` 追加 |
| `PresentMemo/Views/QuizView.swift` | Haptics、弱点リベンジボタン、パーフェクト表示 |
| `PresentMemo/Views/FlipCardView.swift` | タップ時触覚、TTS発音再生ボタン追加 |
| `PresentMemo/Views/CardStudyView.swift` | スワイプドラッグ操作、スタンプ、スライド逆引きプレビュー |
| `PresentMemo/Views/ListeningModeView.swift` | バックグラウンド再生、再生速度切替（0.8x〜1.5x） |
| `PresentMemo/ViewModels/RehearsalViewModel.swift` | 総経過時間タイマー、スライド別滞在時間計測 |
| `PresentMemo/Views/RehearsalView.swift` | タイマーバッジ、終了ボタン、スライド別所要時間完了サマリー |
| `PresentMemo/Views/CreateDeckView.swift` | 初期モード直通、発表予定日ピッカー |
| `PresentMemo/Views/DeckDetailView.swift` | カウントダウンバナー、発表日設定シート、一括流し込みボタン |
| `PresentMemo/Views/HomeView.swift` | インポート直通動線、カウントダウンバッジ |
| `PresentMemo/ja.lproj/Localizable.strings` | 全新機能の日本語ローカライズ文言 |
| `PresentMemo/en.lproj/Localizable.strings` | 全新機能の英語ローカライズ文言 |
| `PresentMemo.xcodeproj/project.pbxproj` | 新規ファイル参照・ビルドフェーズ登録 |

---

## 3. 検証結果

- **ビルドテスト**:
  `xcodebuild -scheme PresentMemo -destination 'generic/platform=iOS Simulator' build`
  👉 **`** BUILD SUCCEEDED **`** を確認済み。
