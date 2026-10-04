import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct QuizView: View {
    @EnvironmentObject var deckVM: DeckViewModel
    @StateObject private var vm: QuizViewModel

    init(deck: Deck) {
        _vm = StateObject(wrappedValue: QuizViewModel(deck: deck, deckVM: DeckViewModel()))
    }

    var body: some View {
        Group {
            if vm.isComplete {
                resultView
            } else if let q = vm.current {
                questionView(q)
            } else {
                ProgressView()
            }
        }
        .navigationTitle(L("quiz.title"))
        .onAppear {
            vm.deckVM = deckVM
        }
    }

    private func questionView(_ q: QuizQuestion) -> some View {
        VStack(spacing: 20) {
            ProgressView(value: vm.progress).padding(.horizontal)
            Text(String(format: L("quiz.question"), vm.currentIndex + 1, vm.questions.count))
                .font(.caption).foregroundStyle(.secondary)

            // Term
            Text(q.card.term)
                .font(.title2).bold()
                .multilineTextAlignment(.center)
                .padding(24)
                .frame(maxWidth: .infinity)
                .background(Color.accentColor.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 11)
                        .stroke(Color.accentColor.opacity(0.2), lineWidth: 0.5)
                )
                .cornerRadius(11)
                .padding(.horizontal)

            // Choices
            VStack(spacing: 10) {
                ForEach(0..<q.choices.count, id: \.self) { i in
                    ChoiceButton(
                        text: q.choices[i],
                        state: choiceState(i, q),
                        action: {
                            handleAnswer(index: i, question: q)
                        }
                    )
                    .disabled(vm.revealed)
                }
            }
            .padding(.horizontal)

            if vm.revealed {
                VStack(spacing: 10) {
                    if let sel = vm.selected {
                        Label(sel == q.correctIndex ? L("quiz.correct") : L("quiz.wrong"),
                              systemImage: sel == q.correctIndex ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(sel == q.correctIndex ? .green : .red)
                            .font(.headline)
                    }
                    Button(L("quiz.next")) { withAnimation { vm.next() } }
                        .buttonStyle(.borderedProminent).controlSize(.large)
                }
                .padding()
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            Spacer()
        }
    }

    private func handleAnswer(index: Int, question: QuizQuestion) {
        vm.select(index)
        #if canImport(UIKit)
        if index == question.correctIndex {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
        #endif
    }

    private func choiceState(_ i: Int, _ q: QuizQuestion) -> ChoiceButton.State {
        guard vm.revealed else { return .normal }
        if i == q.correctIndex { return .correct }
        if i == vm.selected    { return .wrong }
        return .normal
    }

    private var resultView: some View {
        VStack(spacing: 24) {
            Image(systemName: vm.wrongQuestions.isEmpty ? "trophy.fill" : "chart.bar.doc.horizontal.fill")
                .font(.system(size: 60))
                .foregroundStyle(vm.wrongQuestions.isEmpty ? .yellow : .accentColor)

            Text(L("quiz.complete")).font(.title).bold()

            Text(String(format: L("quiz.score"), vm.score, vm.questions.count))
                .font(.title2).bold()

            if vm.wrongQuestions.isEmpty {
                Text(L("quiz.perfect"))
                    .font(.headline)
                    .foregroundStyle(.green)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.12))
                    .cornerRadius(8)
            } else {
                Text(String(format: L("quiz.wrong_count"), vm.wrongQuestions.count))
                    .font(.subheadline)
                    .foregroundStyle(.red)

                Button {
                    withAnimation {
                        vm.restartWrongOnly()
                    }
                } label: {
                    Label(String(format: L("quiz.revenge"), vm.wrongQuestions.count), systemImage: "arrow.clockwise")
                        .bold()
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .controlSize(.large)
            }

            Button(L("quiz.restart")) {
                withAnimation {
                    vm.restart()
                }
            }
            .buttonStyle(.bordered)
            .controlSize(.large)
        }
        .padding()
    }
}

struct ChoiceButton: View {
    enum State { case normal, correct, wrong }
    let text: String; let state: State; let action: () -> Void

    var bg: Color {
        switch state {
        case .normal:  return Color(uiColor: .secondarySystemBackground)
        case .correct: return Color.green.opacity(0.15)
        case .wrong:   return Color.red.opacity(0.15)
        }
    }
    var border: Color {
        switch state {
        case .normal:  return Color(uiColor: .separator).opacity(0.4)
        case .correct: return .green
        case .wrong:   return .red
        }
    }
    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.body.weight(.medium))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(bg)
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(border, lineWidth: state == .normal ? 0.5 : 1.5))
                .cornerRadius(11)
        }
        .buttonStyle(.plain)
    }
}
