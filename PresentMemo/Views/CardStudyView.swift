import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct CardStudyView: View {
    @EnvironmentObject var deckVM: DeckViewModel
    @StateObject private var vm: StudyViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var dragOffset: CGSize = .zero
    @State private var previewSlideIndex: Int? = nil

    init(deck: Deck) {
        _vm = StateObject(wrappedValue: StudyViewModel(deck: deck, deckVM: DeckViewModel()))
    }

    var body: some View {
        Group {
            if vm.isComplete {
                completeView
            } else if let card = vm.current {
                studyView(card: card)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(vm.deck.name)
        .onAppear {
            vm.deckVM = deckVM
        }
        .sheet(item: Binding(
            get: { previewSlideIndex.map { SlidePreviewItem(index: $0) } },
            set: { previewSlideIndex = $0?.index }
        )) { item in
            SlidePreviewSheet(deck: vm.deck, slideIndex: item.index)
        }
    }

    private func studyView(card: Flashcard) -> some View {
        VStack(spacing: 20) {
            // Progress
            ProgressView(value: vm.progress)
                .tint(.accentColor)
                .padding(.horizontal)
            Text("\(vm.currentIndex + 1) / \(vm.studyCards.count)")
                .font(.caption).foregroundStyle(.secondary)

            // Slide origin link (if card relates to a slide)
            if let sIndex = relatedSlideIndex(for: card) {
                Button {
                    previewSlideIndex = sIndex
                } label: {
                    Label(String(format: L("deck.slide_origin"), sIndex + 1), systemImage: "photo.on.rectangle")
                        .font(.caption)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.accentColor.opacity(0.12))
                        .foregroundStyle(Color.accentColor)
                        .cornerRadius(12)
                }
            }

            Spacer()

            // Flip card with swipe gesture
            ZStack {
                FlipCardView(front: card.term,
                             back: card.definition,
                             example: card.example,
                             isFlipped: $vm.isFlipped)

                // Swipe feedback stamps
                if dragOffset.width > 30 {
                    HStack {
                        Text(L("study.know"))
                            .font(.title2.bold())
                            .foregroundStyle(.green)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.green.opacity(0.15))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.green, lineWidth: 2))
                            .cornerRadius(10)
                            .rotationEffect(.degrees(-12))
                            .opacity(Double(min(1.0, (dragOffset.width - 30) / 70)))
                            .padding(.leading, 30)
                        Spacer()
                    }
                } else if dragOffset.width < -30 {
                    HStack {
                        Spacer()
                        Text(L("study.dontknow"))
                            .font(.title2.bold())
                            .foregroundStyle(.red)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.red.opacity(0.15))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.red, lineWidth: 2))
                            .cornerRadius(10)
                            .rotationEffect(.degrees(12))
                            .opacity(Double(min(1.0, (-dragOffset.width - 30) / 70)))
                            .padding(.trailing, 30)
                    }
                }
            }
            .offset(x: dragOffset.width, y: dragOffset.height * 0.2)
            .rotationEffect(.degrees(Double(dragOffset.width) / 22))
            .gesture(
                DragGesture(minimumDistance: 15)
                    .onChanged { gesture in
                        dragOffset = gesture.translation
                    }
                    .onEnded { gesture in
                        if gesture.translation.width > 110 {
                            #if canImport(UIKit)
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                            #endif
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                dragOffset = .zero
                                vm.rate(knew: true)
                            }
                        } else if gesture.translation.width < -110 {
                            #if canImport(UIKit)
                            UINotificationFeedbackGenerator().notificationOccurred(.warning)
                            #endif
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                dragOffset = .zero
                                vm.rate(knew: false)
                            }
                        } else {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                                dragOffset = .zero
                            }
                        }
                    }
            )
            .padding(.horizontal)

            Text(L("study.swipe_hint"))
                .font(.caption2)
                .foregroundStyle(.tertiary)

            VStack(spacing: 8) {
                Button {
                    vm.explainCurrentCardFromExample()
                } label: {
                    Label("例文・文脈を見る", systemImage: "text.quote")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .padding(.horizontal)

                if !vm.explanationText.isEmpty {
                    ScrollView {
                        Text(vm.explanationText)
                            .font(.caption)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                    }
                    .frame(maxWidth: .infinity, minHeight: 60, maxHeight: 110)
                    .background(Color.primary.opacity(0.04))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }
            }

            Spacer()

            // Rating buttons
            HStack(spacing: 16) {
                Button {
                    #if canImport(UIKit)
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    #endif
                    withAnimation { vm.rate(knew: false) }
                } label: {
                    Label(L("study.dontknow"), systemImage: "xmark.circle.fill")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(AppCleanColor.berry.opacity(0.14))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(AppCleanColor.berry.opacity(0.4), lineWidth: 1.5)
                        )
                        .foregroundStyle(AppCleanColor.berry)
                }
                .buttonStyle(PopPressButtonStyle())

                Button {
                    #if canImport(UIKit)
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    #endif
                    withAnimation { vm.rate(knew: true) }
                } label: {
                    Label(L("study.know"), systemImage: "checkmark.circle.fill")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(AppCleanColor.mint)
                                .shadow(color: AppCleanColor.mint.opacity(0.32), radius: 8, y: 4)
                        )
                        .foregroundStyle(.white)
                }
                .buttonStyle(PopPressButtonStyle())
            }
            .padding(.horizontal)

            // Nav arrows
            HStack {
                Button { vm.back() } label: {
                    Image(systemName: "chevron.left.circle")
                        .font(.title2).foregroundStyle(vm.currentIndex > 0 ? .primary : .tertiary)
                }.disabled(vm.currentIndex == 0)
                Spacer()
                Button { withAnimation { vm.advance() } } label: {
                    Image(systemName: "chevron.right.circle")
                        .font(.title2).foregroundStyle(.primary)
                }
            }
            .padding(.horizontal, 32).padding(.bottom)
        }
    }

    private var completeView: some View {
        VStack(spacing: 24) {
            Image(systemName: "star.fill").font(.system(size: 60)).foregroundStyle(.yellow)
            Text(L("study.complete")).font(.title).bold()
            ProgressRing(progress: Double(vm.deck.masteredCount) / Double(max(vm.deck.cards.count, 1)), size: 100)
            Button(L("study.restart")) { vm.restart() }
                .buttonStyle(.borderedProminent).controlSize(.large)
        }
    }

    private func relatedSlideIndex(for card: Flashcard) -> Int? {
        let termLower = card.term.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !termLower.isEmpty else { return nil }

        // Slide X pattern
        if let match = termLower.range(of: #"(?:slide|スライド)\s*(\d+)"#, options: .regularExpression) {
            let numStr = termLower[match].components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
            if let num = Int(numStr), num > 0, num <= max(vm.deck.slideTexts.count, vm.deck.slideNotes.count) {
                return num - 1
            }
        }

        // Substring match in slide notes
        for (i, note) in vm.deck.slideNotes.enumerated() {
            if note.lowercased().contains(termLower) { return i }
        }

        // Substring match in slide texts
        for (i, text) in vm.deck.slideTexts.enumerated() {
            if text.lowercased().contains(termLower) { return i }
        }

        return nil
    }
}

private struct SlidePreviewItem: Identifiable {
    let index: Int
    var id: Int { index }
}

private struct SlidePreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let deck: Deck
    let slideIndex: Int

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    #if canImport(UIKit)
                    if slideIndex < deck.slideImageData.count,
                       let uiImage = UIImage(data: deck.slideImageData[slideIndex]) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(12)
                            .shadow(radius: 4)
                    }
                    #endif

                    if slideIndex < deck.slideNotes.count, !deck.slideNotes[slideIndex].isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(L("deck.slide_notes"))
                                .font(.headline)
                            Text(deck.slideNotes[slideIndex])
                                .font(.body)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.primary.opacity(0.04))
                                .cornerRadius(10)
                        }
                    }

                    if slideIndex < deck.slideTexts.count, !deck.slideTexts[slideIndex].isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("スライド本文")
                                .font(.headline)
                            Text(deck.slideTexts[slideIndex])
                                .font(.body)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.primary.opacity(0.04))
                                .cornerRadius(10)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(String(format: L("scoring.slide_number"), slideIndex + 1))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("button.close")) { dismiss() }
                }
            }
        }
    }
}
