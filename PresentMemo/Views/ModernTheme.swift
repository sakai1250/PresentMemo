import SwiftUI

// MARK: - App Clean Color Palette (No Gradients, Apple HIG Compliant)
enum AppCleanColor {
    static let primaryAccent = Color.accentColor
    static let blue = Color.blue
    static let teal = Color.teal
    static let indigo = Color.indigo
    static let orange = Color.orange
    static let yellow = Color.yellow
    static let green = Color.green
    static let secondaryBackground = Color(uiColor: .secondarySystemBackground)
    static let groupedBackground = Color(uiColor: .systemGroupedBackground)
    static let separator = Color(uiColor: .separator)
}

// MARK: - Standard Clean Card Modifier
struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 11

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color(uiColor: .secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color(uiColor: .separator).opacity(0.4), lineWidth: 0.5)
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 11) -> some View {
        self.modifier(GlassCardModifier(cornerRadius: cornerRadius))
    }
}

// MARK: - Standard Background (Clean Solid System Background)
struct AuroraBackground: View {
    var body: some View {
        Color(uiColor: .systemGroupedBackground)
            .ignoresSafeArea()
    }
}

// MARK: - Streak Badge (Subtle, Clean & Non-distracting)
struct StreakFlameBadge: View {
    let streakCount: Int
    let isActiveToday: Bool

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "flame.fill")
                .font(.subheadline)
                .foregroundStyle(isActiveToday ? Color.orange : Color.secondary)

            Text("\(streakCount)")
                .font(.subheadline.bold())
                .foregroundStyle(isActiveToday ? Color.primary : Color.secondary)

            Text("日")
                .font(.caption2.bold())
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isActiveToday ? Color.orange.opacity(0.12) : Color(uiColor: .tertiarySystemFill))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isActiveToday ? Color.orange.opacity(0.3) : Color.clear, lineWidth: 0.5)
        )
    }
}

// MARK: - XP Badge (Subtle, Clean)
struct XpPillBadge: View {
    let level: Int
    let totalXP: Int

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "bolt.fill")
                .font(.caption.bold())
                .foregroundStyle(Color.orange)

            Text("Lv.\(level)")
                .font(.caption.bold())
                .foregroundStyle(Color.primary)

            Text("(\(totalXP) XP)")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(uiColor: .tertiarySystemFill))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(uiColor: .separator).opacity(0.4), lineWidth: 0.5)
        )
    }
}

// MARK: - Level Up Celebration Modal Overlay (Clean & Refined Dialog)
struct LevelUpModalView: View {
    let level: Int
    let levelTitle: String
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.orange.opacity(0.15))
                        .frame(width: 72, height: 72)

                    Image(systemName: "crown.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(Color.orange)
                }

                VStack(spacing: 4) {
                    Text("レベルアップ")
                        .font(.title2.bold())
                        .foregroundStyle(Color.primary)

                    Text("レベル \(level) に到達！")
                        .font(.headline)
                        .foregroundStyle(Color.orange)

                    Text("称号: \(levelTitle)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.top, 2)
                }

                Button {
                    onDismiss()
                } label: {
                    Text("続ける")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.accentColor)
                        .cornerRadius(10)
                }
                .padding(.top, 8)
            }
            .padding(24)
            .background(Color(uiColor: .systemBackground))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color(uiColor: .separator).opacity(0.5), lineWidth: 0.5)
            )
            .shadow(color: .black.opacity(0.15), radius: 16, y: 8)
            .padding(.horizontal, 40)
        }
    }
}

// MARK: - App Study Theme
enum StudyTheme {
    static let background = Color(uiColor: .systemGroupedBackground)
    static let card = Color(uiColor: .secondarySystemBackground)
    static let accent = Color(red: 0.07, green: 0.54, blue: 0.52)
    static let accentSoft = Color(uiColor: .tertiarySystemBackground)
    static let navy = Color(red: 0.15, green: 0.22, blue: 0.34)
    static let border = Color(uiColor: .separator).opacity(0.35)
}
