# タスクリスト: ユーザー体験向上 & セリフコピペ機能

## 概要
ユーザー体験を向上させるための3つのフェーズ改善と、「セリフコピペ機能」の3つのアプローチをすべて実装・統合しました。

---

## 1. ドキュメント整備
- [x] トピック用ディレクトリの作成 (`docs/ux_improvements_and_script_paste/`)
- [x] `task.md` の作成・更新
- [x] `implementation_plan.md` の作成・更新
- [x] `walkthrough.md` の作成

---

## 2. セリフコピペ機能（3つのアプローチ）
- [x] **アプローチ1: 原稿から重要単語デッキを自動生成**
  - [x] 原稿文字数カウント & 推定発表時間の自動算出 (約300字/分)
  - [x] 日本語形態素/文脈を考慮した重要単語・専門用語・キーフレーズ抽出ロジック
  - [x] カード生成プレビューとデッキ化 (`ScriptImportView.swift`)
- [x] **アプローチ2: スライドにセリフ・原稿を一括流し込み**
  - [x] `BatchSlideNotesSheet.swift` の新規作成
  - [x] スライド番号タグ（`[1]`, `Slide 1:`, `スライド1`）や空行でのスマート分割パーサー
  - [x] デッキ詳細画面（`DeckDetailView`）からの呼び出し動線と `slideNotes` への一括反映
- [x] **アプローチ3: セリフそのものを暗記・聞き流し**
  - [x] 段落/スライド別のセリフカードデッキ自動生成（表面: 見出し/出だし、裏面: セリフ全文）
  - [x] 聞き流し（ListeningMode）でのセリフ読み上げ対応

---

## 3. Phase 1 (即効性・基盤)
- [x] **`CardStudyView` の進捗保存不整合の解消**
  - [x] `deckVM` の確実な注入とカード学習状態の永続化
- [x] **`QuizView` / `QuizViewModel` の改善**
  - [x] 回答結果によるカード習得度の永続化 (`deckVM`)
  - [x] 間違えた問題（`wrongQuestions`）の記録と「間違えた問題だけ再挑戦」機能
  - [x] 回答時の触覚フィードバック（正解: success, 不正解: error）
- [x] **ホーム画面からのインポート直結動線**
  - [x] `HomeView` のモードカードから対象インポート（PPTX, 原稿コピペ, PDF, 手動）を直接起動可能に改善

---

## 4. Phase 2 (操作性・心地よさ)
- [x] **フラッシュカードのスワイプ操作 & 触覚振動**
  - [x] ドラッグスワイプジェスチャー（右: 覚えた、左: 復習）
  - [x] ドラッグ量に応じたカードの傾き（rotationEffect）とスタンプバッジの透明度変化
  - [x] スワイプ完了時・カードタップ時の触覚フィードバック (`UIImpactFeedbackGenerator`)
  - [x] 発音TTSボタン
- [x] **聞き流しモードのバックグラウンド再生 & 速度変更**
  - [x] `AVAudioSession` のバックグラウンド再生カテゴリ設定 (`.playback`, `.spokenAudio`)
  - [x] 再生速度（0.8x, 1.0x, 1.2x, 1.5x）切り替えUIと `AVSpeechUtterance.rate` の連動

---

## 5. Phase 3 (独自価値・プレゼン特化)
- [x] **発表日カウントダウン機能**
  - [x] `Deck` モデルに `targetPresentationDate: Date?` 追加
  - [x] 残り日数計算プロパティ (`daysUntilPresentation`, `presentationCountdownText`)
  - [x] `DeckDetailView` にカウントダウンバナーと発表日設定・編集機能
  - [x] `HomeView` のデッキ行にカウントダウンバッジ表示
- [x] **リハーサルの経過時間計測 & スライド逆引き**
  - [x] `RehearsalViewModel` での総経過時間タイマーとスライド別滞在時間計測
  - [x] リハーサル完了サマリー画面の追加（各スライドの所要時間一覧と総時間）
  - [x] `CardStudyView` でのカード元スライド逆引きプレビュー (`SlidePreviewSheet`)

---

## 6. プロジェクト統合・検証
- [x] 多言語リソース更新 (`ja.lproj/Localizable.strings`, `en.lproj/Localizable.strings`)
- [x] Xcodeプロジェクト整合性確認 (`PresentMemo.xcodeproj`)
- [x] `xcodebuild` によるビルド成功の確認（BUILD SUCCEEDED）
- [x] `walkthrough.md` の作成と完了報告
