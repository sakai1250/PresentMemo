import SwiftUI

struct ProfileAchievementSheet: View {
    @ObservedObject var stats = UserStatsManager.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Profile Card
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(AppCleanColor.sky.opacity(0.18))
                                .frame(width: 86, height: 86)

                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 62))
                                .foregroundStyle(AppCleanColor.primaryAccent)
                        }

                        Text(stats.levelTitle)
                            .font(.system(size: 20, weight: .heavy, design: .rounded))

                        HStack(spacing: 12) {
                            StreakFlameBadge(streakCount: stats.streakCount, isActiveToday: stats.isStreakActiveToday)
                            XpPillBadge(level: stats.level, totalXP: stats.totalXP)
                        }

                        // Level Progress Bar
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("次のレベルまで")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text("\(stats.xpInCurrentLevel) / 100 XP")
                                    .font(.caption.bold())
                                    .foregroundStyle(Color.accentColor)
                            }

                            ProgressView(value: stats.currentLevelProgress)
                                .tint(Color.accentColor)
                        }
                        .padding(.top, 8)
                    }
                    .padding(20)
                    .glassCard()
                    .padding(.horizontal)

                    // Daily Quests Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("デイリーミッション")
                                .font(.headline)
                            Spacer()
                            Text("毎日更新")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal)

                        ForEach(stats.dailyQuests) { quest in
                            HStack(spacing: 14) {
                                Image(systemName: quest.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundStyle(quest.isCompleted ? Color.green : Color.secondary)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(quest.title)
                                        .font(.subheadline.bold())
                                        .strikethrough(quest.isCompleted, color: .secondary)

                                    ProgressView(value: quest.progress)
                                        .tint(quest.isCompleted ? .green : .orange)
                                }

                                Spacer()

                                Text("+\(quest.rewardXP) XP")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Capsule().fill(quest.isCompleted ? Color.gray : AppCleanColor.coral))
                            }
                            .padding()
                            .glassCard()
                            .padding(.horizontal)
                        }
                    }

                    // Badges Collection Grid
                    VStack(alignment: .leading, spacing: 12) {
                        Text("獲得バッジ")
                            .font(.headline)
                            .padding(.horizontal)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(stats.badges) { badge in
                                VStack(spacing: 8) {
                                    ZStack {
                                        Circle()
                                            .fill(badge.isUnlocked ? badgeColor(badge.colorName) : Color(uiColor: .tertiarySystemFill))
                                            .frame(width: 48, height: 48)

                                        Image(systemName: badge.iconName)
                                            .font(.title3)
                                            .foregroundStyle(badge.isUnlocked ? .white : .secondary)
                                    }

                                    Text(badge.title)
                                        .font(.caption.bold())
                                        .multilineTextAlignment(.center)

                                    Text(badge.description)
                                        .font(.system(size: 10))
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.center)
                                        .lineLimit(2)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, minHeight: 120)
                                .glassCard()
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(StudyTheme.background.ignoresSafeArea())
            .navigationTitle("マイプロフィール")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private func badgeColor(_ name: String) -> Color {
        switch name {
        case "blue": return AppCleanColor.sky
        case "orange": return AppCleanColor.coral
        case "red": return AppCleanColor.berry
        case "yellow": return AppCleanColor.sunny
        case "purple": return AppCleanColor.violet
        case "indigo": return AppCleanColor.violet
        default: return AppCleanColor.mint
        }
    }
}
