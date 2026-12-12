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
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(StudyTheme.card)
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(AppCleanColor.sky.opacity(0.35), lineWidth: 2)
                )
                .shadow(color: StudyTheme.cardShadow, radius: 14, y: 6)
                .overlay(
                    VStack(spacing: 12) {
                        HStack {
                            Text("ANSWER")
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .tracking(1.2)
                                .foregroundStyle(AppCleanColor.mint)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(AppCleanColor.mint.opacity(0.15)))
                            Spacer()
                            Button {
                                speak(back)
                            } label: {
                                Image(systemName: "speaker.wave.2.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(AppCleanColor.primaryAccent)
                                    .padding(9)
                                    .background(AppCleanColor.primaryAccent.opacity(0.12))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(PopPressButtonStyle())
                        }

                        Text(front)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(.secondary)
                        Divider()
                        Text(back)
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .multilineTextAlignment(.center)

                        if let translated = japaneseTranslation {
                            Text(translated)
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.center)
                                .padding(.top, 4)
                        } else if !example.isEmpty {
                            Text(example)
                                .font(.caption)
                                .italic()
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.top, 4)
                        }
                    }
                    .padding(22)
                )
                .rotation3DEffect(.degrees(isFlipped ? 0 : -180), axis: (0, 1, 0))
                .opacity(isFlipped ? 1 : 0)

            // Front
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(AppCleanColor.primaryAccent)
                .overlay(
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.14))
                            .frame(width: 150, height: 150)
                            .offset(x: -115, y: -90)
                        Circle()
                            .fill(AppCleanColor.sunny.opacity(0.24))
                            .frame(width: 110, height: 110)
                            .offset(x: 130, y: 95)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                )
                .shadow(color: AppCleanColor.primaryAccent.opacity(0.32), radius: 16, y: 8)
                .overlay(
                    VStack(spacing: 8) {
                        HStack {
                            Text("TERM")
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .tracking(1.2)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(Color.white.opacity(0.22)))
                            Spacer()
                            Button {
                                speak(front)
                            } label: {
                                Image(systemName: "speaker.wave.2.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(.white)
                                    .padding(9)
                                    .background(Color.white.opacity(0.22))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(PopPressButtonStyle())
                        }

                        Spacer()
                        Text(front)
                            .font(.system(size: 32, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                        Spacer()
                        Text(L("study.tap_flip"))
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(Color.white.opacity(0.18)))
                    }
                    .padding(22)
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
