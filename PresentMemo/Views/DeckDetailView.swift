import SwiftUI
import UniformTypeIdentifiers

struct DeckDetailView: View {
    @EnvironmentObject var deckVM: DeckViewModel
    @EnvironmentObject var coachMark: CoachMarkManager
    let deck: Deck

    @State private var editorMode: CardEditorMode?
    @State private var pendingDeleteCard: Flashcard?
    @State private var editingNoteIndex: Int? = nil
    @State private var showCardCSVImporter = false
    @State private var cardImportMessage: String?
    @State private var showCardImportAlert = false
    @State private var showDatePicker = false
    @State private var showBatchSlideNotes = false

    var currentDeck: Deck { deckVM.decks.first { $0.id == deck.id } ?? deck }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Presentation Target Date Banner
                targetDateBanner

                // Progress header
                VStack(spacing: 10) {
                    ProgressRing(progress: currentDeck.progressRatio, size: 88)
                    Text("\(currentDeck.masteredCount) / \(currentDeck.cards.count) \(L("stats.mastered"))")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 18)
                .frame(maxWidth: .infinity)
                .glassCard(cornerRadius: 20)
                .padding(.horizontal)

                // Action buttons
                HStack(spacing: 12) {
                    NavigationLink {
                        CardStudyView(deck: currentDeck)
                    } label: {
                        ActionButton(title: L("deck.study"), icon: "rectangle.stack.fill", color: AppCleanColor.sky)
                    }
                    NavigationLink {
                        QuizView(deck: currentDeck)
                    } label: {
                        ActionButton(title: L("deck.quiz"), icon: "questionmark.circle.fill", color: AppCleanColor.violet)
                    }
                    NavigationLink {
                        ListeningModeView(deck: currentDeck)
                    } label: {
                        ActionButton(title: L("deck.listen"), icon: "speaker.wave.2.fill", color: AppCleanColor.mint)
                    }
                    if !currentDeck.slideNotes.isEmpty || !currentDeck.slideTexts.isEmpty {
                        NavigationLink {
                            RehearsalView(deck: currentDeck)
                        } label: {
                            ActionButton(title: L("deck.rehearsal"), icon: "play.rectangle.fill", color: AppCleanColor.coral)
                        }
                    }
                }
                .buttonStyle(PopPressButtonStyle())
                .padding(.horizontal)

                // Slide notes section
                slideNotesSection

                // Cards list
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("\(L("deck.cards_count") |> { String(format: $0, currentDeck.cards.count) })")
                            .font(.headline)
                        Spacer()
                        Menu {
                            Button {
                                showCardCSVImporter = true
                            } label: {
                                Label(L("csv.import"), systemImage: "square.and.arrow.down")
                            }
                            if !currentDeck.cards.isEmpty {
                                ShareLink(
                                    item: CSVService.exportFlashcards(currentDeck.cards),
                                    subject: Text(currentDeck.name),
                                    preview: SharePreview(currentDeck.name)
                                ) {
                                    Label(L("csv.export"), systemImage: "square.and.arrow.up")
                                }
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                                .font(.subheadline)
                        }
                    }
                    .padding(.horizontal)

                    if currentDeck.cards.isEmpty {
                        Text(L("deck.empty_cards"))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    } else {
                        ForEach(currentDeck.cards) { card in
                            CardRow(
                                card: card,
                                onEdit: { editorMode = .edit(card) },
                                onDelete: { pendingDeleteCard = card }
                            )
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .background(StudyTheme.background.ignoresSafeArea())
        .navigationTitle(currentDeck.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editorMode = .create
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                }
                .coachMarkTarget(.addCard)
            }
        }
        .sheet(item: $editorMode) { mode in
            CardEditorSheet(mode: mode) { term, definition, example in
                switch mode {
                case .create:
                    let newCard = Flashcard(
                        term: term,
                        definition: definition,
                        example: example
                    )
                    deckVM.addCard(newCard, toDeck: currentDeck.id)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        coachMark.advance(from: .fillCard)
                    }
                case .edit(let card):
                    var updated = card
                    updated.term = term
                    updated.definition = definition
                    updated.example = example
                    deckVM.updateCard(updated, inDeck: currentDeck.id)
                }
            }
        }
        .sheet(isPresented: $showDatePicker) {
            TargetDatePickerSheet(
                currentDate: currentDeck.targetPresentationDate,
                onSave: { newDate in
                    var updated = currentDeck
                    updated.targetPresentationDate = newDate
                    updated.updatedAt = Date()
                    deckVM.update(updated)
                }
            )
        }
        .sheet(isPresented: $showBatchSlideNotes) {
            BatchSlideNotesSheet(
                currentNotes: currentDeck.slideNotes,
                totalSlides: max(currentDeck.slideNotes.count, currentDeck.slideTexts.count)
            ) { newNotes in
                var updated = currentDeck
                updated.slideNotes = newNotes
                updated.updatedAt = Date()
                deckVM.update(updated)
            }
        }
        .alert(
            L("deck.delete_card"),
            isPresented: Binding(
                get: { pendingDeleteCard != nil },
                set: { isPresented in
                    if !isPresented { pendingDeleteCard = nil }
                }
            ),
            presenting: pendingDeleteCard
        ) { card in
            Button(L("button.cancel"), role: .cancel) { pendingDeleteCard = nil }
            Button(L("button.delete"), role: .destructive) {
                deckVM.deleteCard(card.id, fromDeck: currentDeck.id)
                pendingDeleteCard = nil
            }
        } message: { _ in
            Text(L("deck.delete_card_confirm"))
        }
        .sheet(item: Binding(
            get: { editingNoteIndex.map { SlideNoteEditItem(index: $0) } },
            set: { editingNoteIndex = $0?.index }
        )) { item in
            SlideNoteEditorSheet(
                index: item.index,
                initialText: item.index < currentDeck.slideNotes.count ? currentDeck.slideNotes[item.index] : ""
            ) { newText in
                var updated = currentDeck
                while updated.slideNotes.count <= item.index {
                    updated.slideNotes.append("")
                }
                updated.slideNotes[item.index] = newText
                updated.updatedAt = Date()
                deckVM.update(updated)
            }
        }
        .fileImporter(
            isPresented: $showCardCSVImporter,
            allowedContentTypes: [UTType.commaSeparatedText, UTType.plainText],
            allowsMultipleSelection: false
        ) { result in
            handleCardCSVImport(result)
        }
        .alert(cardImportMessage ?? "", isPresented: $showCardImportAlert) {
            Button(L("button.close"), role: .cancel) { }
        }
        .onAppear {
            coachMark.advance(from: .tapDeck)
        }
        .onChange(of: editorMode?.id) { _, newID in
            if newID == "create" {
                coachMark.advance(from: .addCard)
            }
        }
    }

    // MARK: - Subviews

    private var targetDateBanner: some View {
        Button {
            showDatePicker = true
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(AppCleanColor.coral.opacity(0.16))
                        .frame(width: 38, height: 38)
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(AppCleanColor.coral)
                }

                VStack(alignment: .leading, spacing: 2) {
                    if let countdown = currentDeck.presentationCountdownText {
                        Text(countdown)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)

                        if let target = currentDeck.targetPresentationDate {
                            let formatted = DateFormatter.localizedString(from: target, dateStyle: .medium, timeStyle: .none)
                            Text(String(format: L("deck.target_date_banner"), formatted))
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text(L("deck.set_target_date"))
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(AppCleanColor.coral.opacity(0.75))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .glassCard(cornerRadius: 18)
            .padding(.horizontal)
        }
        .buttonStyle(PopPressButtonStyle())
    }

    private var slideNotesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L("deck.slide_notes"))
                    .font(.headline)
                Spacer()
                Button {
                    showBatchSlideNotes = true
                } label: {
                    Label(L("deck.batch_slide_notes"), systemImage: "doc.text.badge.plus")
                        .font(.caption.bold())
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
            .padding(.horizontal)

            if !currentDeck.slideNotes.isEmpty {
                ForEach(Array(currentDeck.slideNotes.enumerated()), id: \.offset) { index, note in
                    SlideNoteRow(
                        index: index,
                        note: note,
                        imageData: index < currentDeck.slideImageData.count ? currentDeck.slideImageData[index] : nil,
                        onEdit: { editingNoteIndex = index }
                    )
                    .padding(.horizontal)
                }
            }
        }
    }

    private func handleCardCSVImport(_ result: Result<[URL], Error>) {
        guard case .success(let urls) = result, let url = urls.first else { return }
        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }

        guard let content = try? String(contentsOf: url, encoding: .utf8) else { return }
        let cards = CSVService.parseFlashcards(from: content)
        if cards.isEmpty {
            cardImportMessage = L("csv.no_data")
        } else {
            deckVM.addCards(cards, toDeck: currentDeck.id)
            cardImportMessage = String(format: L("csv.imported_cards"), cards.count)
        }
        showCardImportAlert = true
    }
}

// MARK: - Target Date Picker Sheet
private struct TargetDatePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let currentDate: Date?
    let onSave: (Date?) -> Void

    @State private var hasDate: Bool
    @State private var selectedDate: Date

    init(currentDate: Date?, onSave: @escaping (Date?) -> Void) {
        self.currentDate = currentDate
        self.onSave = onSave
        _hasDate = State(initialValue: currentDate != nil)
        _selectedDate = State(initialValue: currentDate ?? (Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()))
    }

    var body: some View {
        NavigationStack {
            Form {
                Toggle(L("deck.set_target_date"), isOn: $hasDate)

                if hasDate {
                    DatePicker(
                        L("deck.target_date"),
                        selection: $selectedDate,
                        in: Date()...,
                        displayedComponents: [.date]
                    )
                    .datePickerStyle(.graphical)
                }
            }
            .navigationTitle(L("deck.edit_target_date"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("button.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("button.save")) {
                        onSave(hasDate ? selectedDate : nil)
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
}

private enum CardEditorMode: Identifiable {
    case create
    case edit(Flashcard)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let card):
            return card.id.uuidString
        }
    }

    var title: String {
        switch self {
        case .create:
            return L("deck.add_card")
        case .edit:
            return L("deck.edit_card")
        }
    }
}

private struct CardEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var coachMark: CoachMarkManager
    let mode: CardEditorMode
    let onSave: (String, String, String) -> Void

    @State private var term: String
    @State private var definition: String
    @State private var example: String

    init(mode: CardEditorMode, onSave: @escaping (String, String, String) -> Void) {
        self.mode = mode
        self.onSave = onSave
        switch mode {
        case .create:
            _term = State(initialValue: "")
            _definition = State(initialValue: "")
            _example = State(initialValue: "")
        case .edit(let card):
            _term = State(initialValue: card.term)
            _definition = State(initialValue: card.definition)
            _example = State(initialValue: card.example)
        }
    }

    var canSave: Bool {
        !term.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !definition.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if coachMark.currentStep == .fillCard {
                    HStack(spacing: 8) {
                        Image(systemName: "lightbulb.fill")
                            .foregroundStyle(.yellow)
                        Text(CoachMarkStep.fillCard.message)
                            .font(.subheadline)
                        Spacer()
                    }
                    .padding()
                    .background(Color.accentColor.opacity(0.12))
                }
                Form {
                    TextField(L("label.term"), text: $term)
                    TextField(L("label.definition"), text: $definition, axis: .vertical)
                        .lineLimit(3...6)
                    TextField(L("label.example"), text: $example, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle(mode.title)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("button.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("button.save")) {
                        onSave(
                            term.trimmingCharacters(in: .whitespacesAndNewlines),
                            definition.trimmingCharacters(in: .whitespacesAndNewlines),
                            example.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}

// Simple pipe-forward operator for formatting
infix operator |>: AdditionPrecedence
func |><A, B>(a: A, f: (A) -> B) -> B { f(a) }

struct ActionButton: View {
    let title: String; let icon: String; let color: Color
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.18))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(color)
            }
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(StudyTheme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(color.opacity(0.28), lineWidth: 1.4)
        )
        .shadow(color: color.opacity(0.14), radius: 8, x: 0, y: 4)
    }
}

struct CardRow: View {
    let card: Flashcard
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(card.term).font(.subheadline).bold()
                Text(card.definition).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
            Spacer()
            MasteryDot(level: card.masteryLevel)
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundStyle(.blue)
            }
            .buttonStyle(.plain)
            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(StudyTheme.card)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(StudyTheme.border, lineWidth: 1)
        )
        .cornerRadius(10)
        .shadow(color: .black.opacity(0.04), radius: 3, y: 1)
    }
}

struct MasteryDot: View {
    let level: MasteryLevel
    var color: Color {
        switch level {
        case .new: return .gray
        case .learning: return .red
        case .reviewing: return .yellow
        case .mastered: return .green
        }
    }
    var body: some View {
        Circle().fill(color).frame(width: 10, height: 10)
    }
}

// MARK: - Slide Note Editing

private struct SlideNoteEditItem: Identifiable {
    let index: Int
    var id: Int { index }
}

struct SlideNoteRow: View {
    let index: Int
    let note: String
    let imageData: Data?
    let onEdit: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            #if canImport(UIKit)
            if let data = imageData, !data.isEmpty, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 56, height: 42)
                    .cornerRadius(6)
            } else {
                slideIndexPlaceholder
            }
            #else
            slideIndexPlaceholder
            #endif

            VStack(alignment: .leading, spacing: 2) {
                Text(String(format: L("scoring.slide_number"), index + 1))
                    .font(.subheadline).bold()
                Text(note.isEmpty ? L("deck.slide_notes_empty") : note)
                    .font(.caption)
                    .foregroundStyle(note.isEmpty ? .tertiary : .secondary)
                    .lineLimit(2)
            }
            Spacer()
            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundStyle(.blue)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(StudyTheme.card)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(StudyTheme.border, lineWidth: 1)
        )
        .cornerRadius(10)
        .shadow(color: .black.opacity(0.04), radius: 3, y: 1)
    }

    private var slideIndexPlaceholder: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color.gray.opacity(0.15))
            .frame(width: 56, height: 42)
            .overlay(Text("\(index + 1)").font(.caption2).foregroundStyle(.secondary))
    }
}

private struct SlideNoteEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    let index: Int
    let onSave: (String) -> Void

    @State private var text: String

    init(index: Int, initialText: String, onSave: @escaping (String) -> Void) {
        self.index = index
        self.onSave = onSave
        _text = State(initialValue: initialText)
    }

    var body: some View {
        NavigationStack {
            TextEditor(text: $text)
                .padding()
                .navigationTitle(String(format: L("scoring.slide_number"), index + 1))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(L("button.cancel")) { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(L("button.save")) {
                            onSave(text)
                            dismiss()
                        }
                    }
                }
        }
    }
}
