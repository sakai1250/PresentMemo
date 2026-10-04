import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

enum ScriptImportMode: Int, CaseIterable {
    case extractTerms
    case memorizeLines

    var label: String {
        switch self {
        case .extractTerms: return L("script.tab.extract_terms")
        case .memorizeLines: return L("script.tab.memorize_lines")
        }
    }
}

struct ScriptImportView: View {
    @EnvironmentObject var deckVM: DeckViewModel
    @Environment(\.dismiss) private var dismiss

    var initialDeckName: String = ""
    var onComplete: (() -> Void)? = nil

    @State private var mode: ScriptImportMode = .extractTerms
    @State private var deckName: String = ""
    @State private var scriptText: String = ""
    @State private var hasTargetDate: Bool = false
    @State private var targetDate: Date = Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()
    @State private var isProcessing: Bool = false
    @State private var statusMessage: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Mode Picker
                    Picker("", selection: $mode) {
                        ForEach(ScriptImportMode.allCases, id: \.self) { m in
                            Text(m.label).tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    // Deck Name & Presentation Date
                    VStack(alignment: .leading, spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(L("create.deck.name"))
                                .font(.caption).bold().foregroundStyle(.secondary)
                            TextField(L("deck.script.name"), text: $deckName)
                                .textFieldStyle(.roundedBorder)
                        }

                        Toggle(isOn: $hasTargetDate) {
                            Label(L("deck.target_date"), systemImage: "calendar")
                                .font(.subheadline)
                        }

                        if hasTargetDate {
                            DatePicker(
                                "",
                                selection: $targetDate,
                                in: Date()...,
                                displayedComponents: [.date]
                            )
                            .datePickerStyle(.compact)
                            .labelsHidden()
                        }
                    }
                    .padding()
                    .background(StudyTheme.card)
                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(StudyTheme.border, lineWidth: 0.5))
                    .cornerRadius(11)
                    .padding(.horizontal)

                    // Script Input Box
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(L("script.import_title"))
                                .font(.headline)
                            Spacer()
                            Button {
                                pasteFromClipboard()
                            } label: {
                                Label(L("script.paste_clipboard"), systemImage: "doc.on.clipboard")
                                    .font(.caption.bold())
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)

                            if !scriptText.isEmpty {
                                Button(L("script.clear")) {
                                    scriptText = ""
                                }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                        }

                        ZStack(alignment: .topLeading) {
                            TextEditor(text: $scriptText)
                                .frame(minHeight: 200, maxHeight: 320)
                                .padding(8)
                                .background(Color(uiColor: .systemBackground))
                                .cornerRadius(10)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(StudyTheme.border, lineWidth: 0.5))

                            if scriptText.isEmpty {
                                Text(L("script.paste_placeholder"))
                                    .font(.subheadline)
                                    .foregroundStyle(.tertiary)
                                    .padding(16)
                                    .allowsHitTesting(false)
                            }
                        }

                        // Stats: Character count & Estimated speech time
                        HStack {
                            Text(String(format: L("script.char_count"), characterCount))
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)

                            Spacer()

                            Text(String(format: L("script.est_time"), estimatedSpeechTime))
                                .font(.caption.bold())
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                    .padding()
                    .background(StudyTheme.card)
                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(StudyTheme.border, lineWidth: 0.5))
                    .cornerRadius(11)
                    .padding(.horizontal)

                    // Mode description banner
                    HStack(spacing: 12) {
                        Image(systemName: mode == .extractTerms ? "text.badge.checkmark" : "text.bubble.fill")
                            .font(.title2)
                            .foregroundStyle(Color.accentColor)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(mode == .extractTerms ? "重要単語を自動抽出" : "セリフ暗記・聞き流し")
                                .font(.subheadline.bold())
                            Text(mode == .extractTerms ? "原稿から専門用語と使われている文脈を自動でカード化します。" : "スライドや段落ごとにセリフをカード化し、口から出るまで練習できます。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color.accentColor.opacity(0.08))
                    .cornerRadius(12)
                    .padding(.horizontal)

                    // Submit Button
                    Button {
                        processScript()
                    } label: {
                        if isProcessing {
                            HStack(spacing: 8) {
                                ProgressView().tint(.white)
                                Text(statusMessage.isEmpty ? L("script.analyzing") : statusMessage)
                                    .bold()
                            }
                            .frame(maxWidth: .infinity)
                        } else {
                            Text(mode == .extractTerms ? L("script.extract_button") : L("script.create_lines_button"))
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .disabled(scriptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isProcessing)
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
                .padding(.vertical)
            }
            .background(StudyTheme.background.ignoresSafeArea())
            .navigationTitle(L("mode.script"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("button.cancel")) { dismiss() }
                }
            }
            .onAppear {
                if deckName.isEmpty {
                    deckName = initialDeckName.isEmpty ? L("deck.script.name") : initialDeckName
                }
            }
        }
    }

    private var characterCount: Int {
        scriptText.trimmingCharacters(in: .whitespacesAndNewlines).count
    }

    private var estimatedSpeechTime: String {
        let count = characterCount
        guard count > 0 else { return "0秒" }
        // 一般的なスピーチ速度: 1分あたり約300文字
        let totalSeconds = Int((Double(count) / 300.0) * 60.0)
        let mins = totalSeconds / 60
        let secs = totalSeconds % 60
        if mins > 0 {
            return "\(mins)分\(secs)秒"
        } else {
            return "\(secs)秒"
        }
    }

    private func pasteFromClipboard() {
        #if canImport(UIKit)
        if let string = UIPasteboard.general.string, !string.isEmpty {
            scriptText = string
        }
        #endif
    }

    private func processScript() {
        let trimmedScript = scriptText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedScript.isEmpty else { return }

        let finalDeckName = deckName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? L("deck.script.name")
            : deckName.trimmingCharacters(in: .whitespacesAndNewlines)

        let target = hasTargetDate ? targetDate : nil
        isProcessing = true

        Task {
            switch mode {
            case .extractTerms:
                await handleExtractTerms(script: trimmedScript, deckName: finalDeckName, targetDate: target)
            case .memorizeLines:
                await handleMemorizeLines(script: trimmedScript, deckName: finalDeckName, targetDate: target)
            }
        }
    }

    private func handleExtractTerms(script: String, deckName: String, targetDate: Date?) async {
        statusMessage = "重要単語を抽出中..."
        let analyzer = PDFAnalyzer()
        let localTerms = await analyzer.extractKeyTerms(from: script, max: 60)

        statusMessage = "AI文脈解析中..."
        let aiTerms = await AIExtractionService.shared.extractTermContextPairs(
            from: script,
            max: 50,
            domain: .presentation
        )

        var candidateMap: [String: String] = [:]
        for item in localTerms {
            let key = item.term.trimmingCharacters(in: .whitespacesAndNewlines)
            if !key.isEmpty { candidateMap[key] = item.context }
        }
        for item in aiTerms {
            let key = item.term.trimmingCharacters(in: .whitespacesAndNewlines)
            if !key.isEmpty && candidateMap[key] == nil { candidateMap[key] = item.context }
        }

        statusMessage = "単語カードを生成中..."
        let cards: [Flashcard]
        if !candidateMap.isEmpty {
            cards = candidateMap.prefix(40).map { term, context in
                let sentence = context.trimmingCharacters(in: .whitespacesAndNewlines)
                return Flashcard(term: term, definition: sentence.isEmpty ? term : sentence, example: sentence)
            }
        } else {
            // Fallback: split paragraphs
            let paragraphs = script.components(separatedBy: "\n\n")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            cards = paragraphs.prefix(30).enumerated().map { i, text in
                Flashcard(term: "セリフ \(i + 1)", definition: text, example: text)
            }
        }

        // Split script into slide chunks if possible
        let chunks = splitScriptIntoChunks(script)

        await MainActor.run {
            let deck = Deck(
                name: deckName,
                mode: .scriptPaste,
                cards: cards,
                slideTexts: chunks,
                slideNotes: chunks,
                targetPresentationDate: targetDate
            )
            deckVM.add(deck)
            isProcessing = false
            onComplete?()
            dismiss()
        }
    }

    private func handleMemorizeLines(script: String, deckName: String, targetDate: Date?) async {
        statusMessage = "セリフをスライド・文単位に分割中..."
        let chunks = splitScriptIntoChunks(script)

        let cards: [Flashcard] = chunks.enumerated().map { i, text in
            let title = extractChunkTitle(from: text, index: i + 1)
            return Flashcard(term: title, definition: text, example: text)
        }

        await MainActor.run {
            let deck = Deck(
                name: deckName,
                mode: .scriptPaste,
                cards: cards,
                slideTexts: chunks,
                slideNotes: chunks,
                targetPresentationDate: targetDate
            )
            deckVM.add(deck)
            isProcessing = false
            onComplete?()
            dismiss()
        }
    }

    private func splitScriptIntoChunks(_ text: String) -> [String] {
        // Look for slide markers like [1], [スライド1], Slide 1:, etc.
        let lines = text.components(separatedBy: "\n")
        var chunks: [String] = []
        var currentChunk: [String] = []

        let slideMarkerPattern = #"^(?:\[(?:スライド\s*)?\d+\]|slide\s*\d+:?|スライド\s*\d+:?|第\s*\d+\s*(?:スライド|章))"#

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if let _ = trimmed.range(of: slideMarkerPattern, options: [.regularExpression, .caseInsensitive]) {
                if !currentChunk.isEmpty {
                    let joined = currentChunk.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
                    if !joined.isEmpty { chunks.append(joined) }
                    currentChunk.removeAll()
                }
            }
            currentChunk.append(line)
        }

        if !currentChunk.isEmpty {
            let joined = currentChunk.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
            if !joined.isEmpty { chunks.append(joined) }
        }

        // If no slide markers were found, split by double linebreaks or paragraphs
        if chunks.count <= 1 {
            let paragraphs = text.components(separatedBy: "\n\n")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
            if paragraphs.count > 1 {
                return paragraphs
            }
        }

        return chunks.isEmpty ? [text] : chunks
    }

    private func extractChunkTitle(from text: String, index: Int) -> String {
        let firstLine = text.components(separatedBy: "\n").first?.trimmingCharacters(in: .whitespaces) ?? ""
        if firstLine.hasPrefix("[") && firstLine.contains("]") {
            if let closingIndex = firstLine.firstIndex(of: "]") {
                return String(firstLine[...closingIndex])
            }
        }
        if firstLine.lowercased().hasPrefix("slide") || firstLine.hasPrefix("スライド") {
            let parts = firstLine.components(separatedBy: ":")
            if let first = parts.first, !first.isEmpty { return first }
        }
        return "スライド \(index)"
    }
}
