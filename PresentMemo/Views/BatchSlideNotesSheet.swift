import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct BatchSlideNotesSheet: View {
    @Environment(\.dismiss) private var dismiss

    let currentNotes: [String]
    let totalSlides: Int
    let onApply: ([String]) -> Void

    @State private var inputText: String = ""
    @State private var parsedNotes: [String] = []

    init(currentNotes: [String], totalSlides: Int = 0, onApply: @escaping ([String]) -> Void) {
        self.currentNotes = currentNotes
        self.totalSlides = max(totalSlides, currentNotes.count)
        self.onApply = onApply
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Instruction Card
                    VStack(alignment: .leading, spacing: 8) {
                        Text(L("batch_notes.instruction"))
                            .font(.subheadline)
                            .foregroundStyle(.primary)

                        Text(L("batch_notes.hint"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.secondary.opacity(0.08))
                    .cornerRadius(12)
                    .padding(.horizontal)

                    // Text Editor Box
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

                            if !inputText.isEmpty {
                                Button(L("script.clear")) {
                                    inputText = ""
                                    parseText()
                                }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                        }

                        TextEditor(text: $inputText)
                            .frame(minHeight: 180)
                            .padding(8)
                            .background(Color(uiColor: .systemBackground))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(StudyTheme.border, lineWidth: 1))
                            .cornerRadius(10)
                            .onChange(of: inputText) { _, _ in
                                parseText()
                            }
                    }
                    .padding(.horizontal)

                    // Preview Section
                    if !parsedNotes.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(String(format: L("batch_notes.preview"), parsedNotes.count))
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(Array(parsedNotes.enumerated()), id: \.offset) { index, note in
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(String(format: L("batch_notes.slide_label"), index + 1))
                                            .font(.caption.bold())
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(Color.accentColor)
                                            .cornerRadius(6)
                                        Spacer()
                                        Text("\(note.count)文字")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }

                                    Text(note.isEmpty ? L("deck.slide_notes_empty") : note)
                                        .font(.subheadline)
                                        .foregroundStyle(note.isEmpty ? .secondary : .primary)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .padding(12)
                                .background(StudyTheme.card)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(StudyTheme.border, lineWidth: 1))
                                .cornerRadius(10)
                                .padding(.horizontal)
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(StudyTheme.background.ignoresSafeArea())
            .navigationTitle(L("batch_notes.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("button.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("batch_notes.apply")) {
                        applyNotes()
                    }
                    .disabled(parsedNotes.isEmpty)
                    .bold()
                }
            }
            .onAppear {
                if !currentNotes.isEmpty && inputText.isEmpty {
                    // Pre-fill existing notes if available
                    let lines = currentNotes.enumerated().map { "[\($0.offset + 1)] \($0.element)" }
                    inputText = lines.joined(separator: "\n\n")
                    parseText()
                }
            }
        }
    }

    private func pasteFromClipboard() {
        #if canImport(UIKit)
        if let clip = UIPasteboard.general.string, !clip.isEmpty {
            inputText = clip
            parseText()
        }
        #endif
    }

    private func parseText() {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            parsedNotes = []
            return
        }

        // Try parsing by slide tags like [1], Slide 1:, スライド1:
        let tagRegex = try? NSRegularExpression(
            pattern: "(?:\\[(?:スライド|Slide)?\\s*(\\d+)\\]|(?:スライド|Slide)\\s*(\\d+)[:：\\s])",
            options: .caseInsensitive
        )

        let matches = tagRegex?.matches(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)) ?? []

        if !matches.isEmpty {
            var extracted: [Int: String] = [:]
            var lastIndex: Int = 1

            for (idx, match) in matches.enumerated() {
                // Determine slide index number
                var slideNum = lastIndex
                for g in 1...2 {
                    if let range = Range(match.range(at: g), in: trimmed),
                       let num = Int(trimmed[range]) {
                        slideNum = num
                        break
                    }
                }

                let contentStart = match.range.location + match.range.length
                let contentEnd: Int
                if idx + 1 < matches.count {
                    contentEnd = matches[idx + 1].range.location
                } else {
                    contentEnd = (trimmed as NSString).length
                }

                if contentEnd >= contentStart {
                    let subRange = NSRange(location: contentStart, length: contentEnd - contentStart)
                    let subText = (trimmed as NSString).substring(with: subRange).trimmingCharacters(in: .whitespacesAndNewlines)
                    extracted[slideNum] = subText
                }
                lastIndex = slideNum + 1
            }

            let maxSlide = max(extracted.keys.max() ?? 1, totalSlides)
            var result: [String] = []
            for i in 1...maxSlide {
                result.append(extracted[i] ?? "")
            }
            parsedNotes = result
        } else {
            // Split by double newline or blank lines
            let paragraphs = trimmed.components(separatedBy: "\n\n")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }

            if !paragraphs.isEmpty {
                parsedNotes = paragraphs
            } else {
                parsedNotes = [trimmed]
            }
        }
    }

    private func applyNotes() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
        onApply(parsedNotes)
        dismiss()
    }
}
