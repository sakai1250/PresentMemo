import SwiftUI
import AVFoundation
#if canImport(UIKit)
import UIKit
#endif

private let cardSynthesizer = AVSpeechSynthesizer()

struct FlipCardView: View {
    let front: String
    let back: String
    let example: String
    @Binding var isFlipped: Bool

    private var japaneseTranslation: String? {
        let trimmed = example.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("日本語訳:") else { return nil }
        let value = trimmed.replacingOccurrences(of: "日本語訳:", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }

    var body: some View {
        ZStack {
            // Back
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(uiColor: .secondarySystemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(uiColor: .separator).opacity(0.4), lineWidth: 0.5)
                )
                .shadow(color: .black.opacity(0.06), radius: 6, y: 2)
                .overlay(
                    VStack(spacing: 12) {
                        HStack {
                            Spacer()
                            Button {
                                speak(back)
                            } label: {
                                Image(systemName: "speaker.wave.2.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(Color.accentColor)
                                    .padding(8)
                                    .background(Color.primary.opacity(0.06))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }

                        Text(front).font(.title3).bold().foregroundStyle(.secondary)
                        Divider()
                        Text(back).font(.body).multilineTextAlignment(.center)

                        if let translated = japaneseTranslation {
                            Text(translated)
                                .font(.title3.weight(.semibold))
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.center)
                                .padding(.top, 4)
                        } else if !example.isEmpty {
                            Text(example).font(.caption).italic()
                                .foregroundStyle(.secondary).multilineTextAlignment(.center)
                                .padding(.top, 4)
                        }
                    }
                    .padding(20)
                )
                .rotation3DEffect(.degrees(isFlipped ? 0 : -180), axis: (0, 1, 0))
                .opacity(isFlipped ? 1 : 0)

            // Front
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.accentColor)
                .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
                .overlay(
                    VStack(spacing: 8) {
                        HStack {
                            Spacer()
                            Button {
                                speak(front)
                            } label: {
                                Image(systemName: "speaker.wave.2.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(.white)
                                    .padding(8)
                                    .background(Color.white.opacity(0.2))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }

                        Spacer()
                        Text(front).font(.largeTitle).bold().foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                        Spacer()
                        Text(L("study.tap_flip")).font(.caption).foregroundStyle(.white.opacity(0.7))
                    }
                    .padding(20)
                )
                .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (0, 1, 0))
                .opacity(isFlipped ? 0 : 1)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 260)
        .contentShape(Rectangle())
        .onTapGesture {
            #if canImport(UIKit)
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            #endif
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isFlipped.toggle()
            }
        }
    }

    private func speak(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        cardSynthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = AVSpeechSynthesisVoice(language: containsJapanese(trimmed) ? "ja-JP" : "en-US")
        utterance.rate = 0.48
        cardSynthesizer.speak(utterance)
    }

    private func containsJapanese(_ text: String) -> Bool {
        for s in text.unicodeScalars {
            switch s.value {
            case 0x3040...0x309F, 0x30A0...0x30FF, 0x4E00...0x9FFF:
                return true
            default:
                continue
            }
        }
        return false
    }
}
