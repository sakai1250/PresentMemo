# 実装計画: ユーザー体験向上 & セリフコピペ機能 (Implementation Plan)

## 1. 目的
本計画は、ユーザー体験（UX）の抜本的改善（Phase 1〜Phase 3）と、要望された「セリフコピペ機能（3つのアプローチ）」を統合し、プレゼンテーション特化の暗記・リハーサルアプリとしての完成度を高めることを目的とします。

---

## 2. 実装詳細

### A. セリフコピペ機能（3つのアプローチ）
1. **アプローチ1: 原稿から重要単語デッキを自動生成 (`ScriptImportView.swift`)**
   - 文字数カウントと推定スピーチ時間（日本語平均約300文字/分）のリアルタイム表示。
   - スピーチ原稿を形態素/句読点/文脈で解析し、重要名詞・キーワード・重要フレーズを抽出してフラッシュカード化（表面: キーワード、裏面: 文脈と説明）。
2. **アプローチ2: スライドにセリフ・原稿を一括流し込み (`BatchSlideNotesSheet.swift`)**
   - デッキ詳細画面から呼び出し可能。
   - `[1]`, `Slide 1:`, `スライド1` などの記法、または空行（2連続改行）を自動検知して各スライド番号へ振り分け。
   - プレビュー確認後にワンタップでデッキの `slideNotes` へ一括反映。
3. **アプローチ3: セリフそのものを暗記・聞き流し (`ScriptImportView.swift`)**
   - 原稿を段落やスライド単位に切り分け、セリフ自体を暗記するためのカードデッキを自動作成。
   - 表面に「スライド/段落要約・出だし」、裏面に「発話原稿全文」を設定。

---

### B. Phase 1 (即効性・基盤)
1. **`CardStudyView` & `QuizView` の進捗保存不整合の解消**
   - `StudyViewModel` および `QuizViewModel` に親の `DeckViewModel` を連携。
   - 学習・クイズ回答による `mastery` 更新が確実に永続化（UserDefaults / JSON）されるようにする。
2. **`QuizView` の弱点リベンジ機能**
   - 不正解となった問題を `wrongQuestions` として記憶。
   - クイズ結果画面に「間違えた問題だけ再挑戦」ボタンを配置。
   - 正解時・不正解時の触覚フィードバック（Haptics）。
3. **ホーム画面からのインポート直結動線**
   - `HomeView` の「新規デッキ作成」モード一覧から、各モード（PPTXインポート、原稿コピペ、CSV、手動）に応じたシートが直接開くように改善。

---

### C. Phase 2 (操作性・心地よさ)
1. **フラッシュカードのスワイプ操作 & 触覚振動**
   - `CardStudyView` における左右ドラッグジェスチャー（右スワイプ: 覚えた、左スワイプ: 復習）。
   - ドラッグ量に応じたカードの傾き（rotationEffect）とスタンプバッジの透明度変化。
   - 決定時の触覚フィードバック（`UIImpactFeedbackGenerator(style: .medium)`）。
   - カード表面/裏面の発音読み上げボタン（TTS）の追加。
2. **聞き流しのバックグラウンド再生 & 速度変更**
   - `AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.duckOthers])` を設定し、他アプリや画面オフ時でも音声が継続するように対応。
   - 再生速度（0.8x, 1.0x, 1.2x, 1.5x）のセグメント切り替えUIを搭載。

---

### D. Phase 3 (独自価値・プレゼン特化)
1. **発表日カウントダウン機能**
   - `Deck` モデルに `targetPresentationDate: Date?` を保持。
   - 残り日数（「あと○日」「本日発表！」）のバッジをホーム画面およびデッキ詳細画面に表示。
   - デッキ詳細画面で発表日の設定・編集が可能。
2. **リハーサルの経過時間計測 & スライド逆引き**
   - `RehearsalViewModel` にて「総合経過時間」および「スライドごとの滞在時間」をタイマー計測。
   - 完了時にスライド別所要時間の一覧と目標時間との差異を確認できるサマリー画面を表示。
   - `CardStudyView` にて、カードに紐づくスライド番号がある場合、ワンタップでスライド画像・原稿をシート表示する逆引きプレビュー機能。

---

## 3. 変更対象ファイル一覧
1. `docs/ux_improvements_and_script_paste/task.md`
2. `docs/ux_improvements_and_script_paste/implementation_plan.md`
3. `docs/ux_improvements_and_script_paste/walkthrough.md`
4. `PresentMemo/ja.lproj/Localizable.strings`
5. `PresentMemo/en.lproj/Localizable.strings`
6. `PresentMemo/Views/BatchSlideNotesSheet.swift` (新規)
7. `PresentMemo/ViewModels/QuizViewModel.swift`
8. `PresentMemo/Views/QuizView.swift`
9. `PresentMemo/Views/ListeningModeView.swift`
10. `PresentMemo/ViewModels/RehearsalViewModel.swift`
11. `PresentMemo/Views/RehearsalView.swift`
12. `PresentMemo/Views/DeckDetailView.swift`
13. `PresentMemo/Views/HomeView.swift`
