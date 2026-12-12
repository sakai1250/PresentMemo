import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Color Palette
enum AppCleanColor {
    static let primaryAccent = Color(red: 0.16, green: 0.52, blue: 0.98)
    static let coral = Color(red: 1.00, green: 0.44, blue: 0.36)
    static let sunny = Color(red: 1.00, green: 0.76, blue: 0.14)
    static let mint = Color(red: 0.14, green: 0.78, blue: 0.56)
    static let sky = Color(red: 0.22, green: 0.68, blue: 0.99)
    static let berry = Color(red: 0.95, green: 0.34, blue: 0.58)
    static let violet = Color(red: 0.49, green: 0.42, blue: 0.96)

    static let blue = sky
    static let teal = mint
    static let indigo = violet
    static let orange = coral
    static let yellow = sunny
    static let green = mint

    static let secondaryBackground = StudyTheme.card
    static let groupedBackground = StudyTheme.background
    static let separator = StudyTheme.border
}

// MARK: - Pop Card Style
struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(StudyTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(StudyTheme.border, lineWidth: 1)
            )
            .shadow(color: StudyTheme.cardShadow, radius: 10, x: 0, y: 4)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 18) -> some View {
        self.modifier(GlassCardModifier(cornerRadius: cornerRadius))
    }
}

// MARK: - Pop Press Button Style
struct PopPressButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.24, dampingFraction: 0.65), value: configuration.isPressed)
    }
}

// MARK: - Background Canvas
struct AuroraBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            StudyTheme.background

            GeometryReader { proxy in
                let w = proxy.size.width
                let h = proxy.size.height
                let circleOpacity: Double = colorScheme == .dark ? 0.10 : 0.14

                Circle()
                    .fill(AppCleanColor.sky.opacity(circleOpacity))
                    .frame(width: w * 0.72, height: w * 0.72)
                    .blur(radius: 36)
                    .offset(x: -w * 0.22, y: -h * 0.12)

                Circle()
                    .fill(AppCleanColor.sunny.opacity(circleOpacity * 0.9))
                    .frame(width: w * 0.56, height: w * 0.56)
                    .blur(radius: 40)
                    .offset(x: w * 0.62, y: h * 0.08)

                Circle()
                    .fill(AppCleanColor.mint.opacity(circleOpacity * 0.75))
                    .frame(width: w * 0.60, height: w * 0.60)
                    .blur(radius: 44)
                    .offset(x: w * 0.45, y: h * 0.68)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Streak Badge
struct StreakFlameBadge: View {
    let streakCount: Int
    let isActiveToday: Bool

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "flame.fill")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(isActiveToday ? AppCleanColor.coral : Color.secondary)

            Text("\(streakCount)")
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundStyle(isActiveToday ? AppCleanColor.coral : Color.secondary)

            Text("日")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(isActiveToday ? AppCleanColor.coral.opacity(0.85) : .secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(isActiveToday ? AppCleanColor.coral.opacity(0.15) : Color(uiColor: .tertiarySystemFill))
        )
        .overlay(
            Capsule()
                .stroke(isActiveToday ? AppCleanColor.coral.opacity(0.35) : Color.clear, lineWidth: 1.2)
        )
    }
}

// MARK: - XP Badge
struct XpPillBadge: View {
    let level: Int
    let totalXP: Int

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "bolt.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(AppCleanColor.sunny)

            Text("Lv.\(level)")
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.primary)

            Text("\(totalXP)")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(AppCleanColor.sunny.opacity(0.18))
        )
        .overlay(
            Capsule()
                .stroke(AppCleanColor.sunny.opacity(0.42), lineWidth: 1.2)
        )
    }
}

// MARK: - Level Up Modal
struct LevelUpModalView: View {
    let level: Int
    let levelTitle: String
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(AppCleanColor.sunny.opacity(0.22))
                        .frame(width: 92, height: 92)

                    Circle()
                        .fill(AppCleanColor.sunny)
                        .frame(width: 68, height: 68)
                        .shadow(color: AppCleanColor.sunny.opacity(0.4), radius: 10, y: 4)

                    Image(systemName: "crown.fill")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                }

                VStack(spacing: 6) {
                    Text("LEVEL UP!")
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .tracking(1.5)
                        .foregroundStyle(AppCleanColor.coral)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(AppCleanColor.coral.opacity(0.14)))

                    Text("レベル \(level) に到達！")
                        .font(.system(size: 24, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.primary)

                    Text("称号: \(levelTitle)")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Button {
                    onDismiss()
                } label: {
                    Text("つづける")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(AppCleanColor.coral)
                                .shadow(color: AppCleanColor.coral.opacity(0.35), radius: 8, y: 4)
                        )
                }
                .buttonStyle(PopPressButtonStyle())
                .padding(.top, 4)
            }
            .padding(26)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(StudyTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(AppCleanColor.sunny.opacity(0.45), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.18), radius: 24, y: 12)
            .padding(.horizontal, 36)
        }
    }
}

// MARK: - Study Theme
enum StudyTheme {
    #if canImport(UIKit)
    static let background = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.09, green: 0.10, blue: 0.14, alpha: 1)
            : UIColor(red: 0.96, green: 0.97, blue: 0.99, alpha: 1)
    })

    static let card = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.14, green: 0.16, blue: 0.21, alpha: 1)
            : UIColor.white
    })

    static let border = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor.white.withAlphaComponent(0.10)
            : UIColor(red: 0.85, green: 0.88, blue: 0.94, alpha: 0.9)
    })

    static let cardShadow = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor.black.withAlphaComponent(0.32)
            : UIColor(red: 0.16, green: 0.24, blue: 0.42, alpha: 0.08)
    })
    #else
    static let background = Color(red: 0.96, green: 0.97, blue: 0.99)
    static let card = Color.white
    static let border = Color.gray.opacity(0.2)
    static let cardShadow = Color.black.opacity(0.08)
    #endif

    static let accent = AppCleanColor.primaryAccent
    static let accentSoft = Color(uiColor: .tertiarySystemBackground)
    static let navy = Color(red: 0.15, green: 0.22, blue: 0.34)
}
