import Foundation
import Combine
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Models

struct Badge: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let description: String
    let iconName: String
    let colorName: String
    var isUnlocked: Bool
    var unlockedAt: Date?
}

struct DailyQuest: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let targetCount: Int
    var currentCount: Int
    let rewardXP: Int
    var isCompleted: Bool { currentCount >= targetCount }

    var progress: Double {
        guard targetCount > 0 else { return 0 }
        return min(1.0, Double(currentCount) / Double(targetCount))
    }
}

// MARK: - Manager

final class UserStatsManager: ObservableObject {
    static let shared = UserStatsManager()

    @Published var streakCount: Int = 1
    @Published var lastStudyDate: Date? = nil
    @Published var totalXP: Int = 50
    @Published var dailyQuests: [DailyQuest] = []
    @Published var badges: [Badge] = []

    // Celebration events
    @Published var recentlyUnlockedBadge: Badge? = nil
    @Published var showLevelUpEffect: Bool = false
    @Published var showConfetti: Bool = false

    private let userDefaultsKey = "presentmemo.user_stats.v1"

    init() {
        loadStats()
        checkDailyReset()
    }

    // MARK: - Computed Properties

    var level: Int {
        return max(1, 1 + totalXP / 100)
    }

    var currentLevelProgress: Double {
        let remainder = totalXP % 100
        return Double(remainder) / 100.0
    }

    var xpInCurrentLevel: Int {
        return totalXP % 100
    }

    var levelTitle: String {
        switch level {
        case 1: return "ビギナースピーカー 🌱"
        case 2: return "見習いトークマスター 🎤"
        case 3: return "表現力の冒険者 🚀"
        case 4: return "聴衆を惹きつける語り手 ✨"
        case 5: return "スピーチの達人 🏆"
        case 6...8: return "熱狂のプレゼンター 🔥"
        default: return "TED級レジェンド 👑"
        }
    }

    var isStreakActiveToday: Bool {
        guard let last = lastStudyDate else { return false }
        return Calendar.current.isDateInToday(last)
    }

    // MARK: - Actions

    func recordStudy(cardCount: Int = 1) {
        checkDailyReset()
        let oldLevel = level
        updateStreak()
        addXP(10 * cardCount)

        updateQuest(id: "quest_cards", count: cardCount)
        checkBadges()

        if level > oldLevel {
            triggerLevelUp()
        }
        saveStats()
    }

    func recordQuiz(score: Int, total: Int) {
        checkDailyReset()
        let oldLevel = level
        updateStreak()
        let earnedXP = 20 + (score * 5)
        addXP(earnedXP)

        updateQuest(id: "quest_quiz", count: 1)

        if score == total && total > 0 {
            unlockBadge(id: "badge_quiz_master")
            triggerConfetti()
        }

        checkBadges()

        if level > oldLevel {
            triggerLevelUp()
        }
        saveStats()
    }

    func recordRehearsal() {
        checkDailyReset()
        let oldLevel = level
        updateStreak()
        addXP(50)

        updateQuest(id: "quest_rehearsal", count: 1)
        unlockBadge(id: "badge_rehearsal_pro")
        checkBadges()

        if level > oldLevel {
            triggerLevelUp()
        }
        saveStats()
    }

    func triggerConfetti() {
        showConfetti = true
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.showConfetti = false
        }
    }

    private func triggerLevelUp() {
        showLevelUpEffect = true
        triggerConfetti()
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        #endif
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            self.showLevelUpEffect = false
        }
    }

    private func addXP(_ amount: Int) {
        totalXP += amount
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }

    private func updateStreak() {
        let now = Date()
        guard let last = lastStudyDate else {
            streakCount = 1
            lastStudyDate = now
            return
        }

        let calendar = Calendar.current
        if calendar.isDateInToday(last) {
            return
        }

        if calendar.isDateInYesterday(last) {
            streakCount += 1
        } else {
            streakCount = 1
        }
        lastStudyDate = now

        if streakCount >= 3 {
            unlockBadge(id: "badge_streak_3")
        }
        if streakCount >= 7 {
            unlockBadge(id: "badge_streak_7")
        }
    }

    private func updateQuest(id: String, count: Int) {
        if let idx = dailyQuests.firstIndex(where: { $0.id == id }) {
            let wasComplete = dailyQuests[idx].isCompleted
            dailyQuests[idx].currentCount += count
            if !wasComplete && dailyQuests[idx].isCompleted {
                addXP(dailyQuests[idx].rewardXP)
                triggerConfetti()
            }
        }
    }

    private func checkBadges() {
        unlockBadge(id: "badge_first_step")
        if totalXP >= 300 {
            unlockBadge(id: "badge_xp_300")
        }
    }

    private func unlockBadge(id: String) {
        if let idx = badges.firstIndex(where: { $0.id == id && !$0.isUnlocked }) {
            badges[idx].isUnlocked = true
            badges[idx].unlockedAt = Date()
            recentlyUnlockedBadge = badges[idx]
            triggerConfetti()
        }
    }

    // MARK: - Daily Reset

    func checkDailyReset() {
        let calendar = Calendar.current
        let today = Date()

        let lastDate = lastStudyDate ?? Date.distantPast
        let shouldResetQuests = !calendar.isDate(lastDate, inSameDayAs: today) && dailyQuests.isEmpty

        if shouldResetQuests || dailyQuests.isEmpty {
            dailyQuests = [
                DailyQuest(id: "quest_cards", title: "カードを3枚学習する", targetCount: 3, currentCount: 0, rewardXP: 20),
                DailyQuest(id: "quest_quiz", title: "クイズに1回挑戦する", targetCount: 1, currentCount: 0, rewardXP: 30),
                DailyQuest(id: "quest_rehearsal", title: "リハーサルを行う", targetCount: 1, currentCount: 0, rewardXP: 50)
            ]
        }

        if badges.isEmpty {
            badges = [
                Badge(id: "badge_first_step", title: "はじめの一歩", description: "最初の学習を完了した証", iconName: "shoeprints.fill", colorName: "blue", isUnlocked: false),
                Badge(id: "badge_streak_3", title: "3日連続ストリーク", description: "3日連続で学習を継続！", iconName: "flame.fill", colorName: "orange", isUnlocked: false),
                Badge(id: "badge_streak_7", title: "1週間ストリーク", description: "7日間連続で学び続けた猛者", iconName: "bolt.heart.fill", colorName: "red", isUnlocked: false),
                Badge(id: "badge_quiz_master", title: "パーフェクトマスター", description: "クイズで満点を獲得！", iconName: "star.fill", colorName: "yellow", isUnlocked: false),
                Badge(id: "badge_rehearsal_pro", title: "ステージの覇者", description: "スライドリハーサルを完走", iconName: "mic.fill", colorName: "purple", isUnlocked: false),
                Badge(id: "badge_xp_300", title: "情熱のプレゼンター", description: "累計300 XPを獲得", iconName: "crown.fill", colorName: "indigo", isUnlocked: false)
            ]
        }
    }

    // MARK: - Persistence

    private struct StatsData: Codable {
        let streakCount: Int
        let lastStudyDate: Date?
        let totalXP: Int
        let dailyQuests: [DailyQuest]
        let badges: [Badge]
    }

    private func saveStats() {
        let data = StatsData(
            streakCount: streakCount,
            lastStudyDate: lastStudyDate,
            totalXP: totalXP,
            dailyQuests: dailyQuests,
            badges: badges
        )
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }

    private func loadStats() {
        guard let saved = UserDefaults.standard.data(forKey: userDefaultsKey),
              let decoded = try? JSONDecoder().decode(StatsData.self, from: saved) else {
            return
        }
        self.streakCount = decoded.streakCount
        self.lastStudyDate = decoded.lastStudyDate
        self.totalXP = decoded.totalXP
        self.dailyQuests = decoded.dailyQuests
        self.badges = decoded.badges
    }
}
