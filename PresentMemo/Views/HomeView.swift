import SwiftUI
import Charts

private enum HomeActiveSheet: Identifiable {
    case createDeck(AppMode)
    case scriptPaste
    case powerPoint
    case pdfAnalysis
    case profile

    var id: String {
        switch self {
        case .createDeck(let m): return "create_\(m.rawValue)"
        case .scriptPaste: return "script"
        case .powerPoint: return "pptx"
        case .pdfAnalysis: return "pdf"
        case .profile: return "profile"
        }
    }
}

struct HomeView: View {
    @EnvironmentObject var deckVM: DeckViewModel
    @EnvironmentObject var coachMark: CoachMarkManager
    @ObservedObject var stats = UserStatsManager.shared
    @State private var activeSheet: HomeActiveSheet?

    var body: some View {
        NavigationStack {
            ZStack {
                AuroraBackground()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Top Header
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("PresentMemo")
                                    .font(.system(size: 24, weight: .heavy, design: .rounded))
                                    .foregroundStyle(Color.primary)
                                Text("プレゼン原稿・重要単語の暗記")
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Button {
                                activeSheet = .profile
                            } label: {
                                HStack(spacing: 6) {
                                    StreakFlameBadge(streakCount: stats.streakCount, isActiveToday: stats.isStreakActiveToday)
                                    XpPillBadge(level: stats.level, totalXP: stats.totalXP)
                                }
                            }
                            .buttonStyle(PopPressButtonStyle())
                        }
                        .padding(.horizontal)
                        .padding(.top, 4)

                        // Daily Quests Widget
                        dailyQuestsWidget

                        // Quick Start Hero Card (If decks exist)
                        if let firstDeck = deckVM.decks.first, !firstDeck.cards.isEmpty {
                            quickStartCard(deck: firstDeck)
                        }

                        // Stats pills
                        if !deckVM.decks.isEmpty {
                            HStack(spacing: 12) {
                                StatPill(value: "\(deckVM.decks.count)",  label: L("stats.decks"),   icon: "books.vertical.fill",  color: AppCleanColor.sky)
                                StatPill(value: "\(totalCards)",          label: L("stats.cards"),   icon: "rectangle.stack.fill", color: AppCleanColor.coral)
                                StatPill(value: "\(totalMastered)",       label: L("stats.mastered"),icon: "checkmark.seal.fill",  color: AppCleanColor.mint)
                            }.padding(.horizontal)
                        }

                        // Learning chart
                        if totalCards > 0 {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(L("home.stats_chart_title"))
                                        .font(.system(size: 17, weight: .bold, design: .rounded))
                                    Spacer()
                                    Text("習得率 \(Int(overallProgressRatio * 100))%")
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundStyle(AppCleanColor.primaryAccent)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(Capsule().fill(AppCleanColor.primaryAccent.opacity(0.12)))
                                }

                                Chart(masteryData) { item in
                                    BarMark(
                                        x: .value(L("home.stats_chart_x"), item.label),
                                        y: .value(L("home.stats_chart_y"), item.count)
                                    )
                                    .foregroundStyle(item.color)
                                    .cornerRadius(8)
                                    .annotation(position: .top) {
                                        Text("\(item.count)")
                                            .font(.system(size: 11, weight: .bold, design: .rounded))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .frame(height: 160)
                                .chartYAxis { AxisMarks(position: .leading) }
                            }
                            .padding()
                            .glassCard()
                            .padding(.horizontal)
                        }

                        // Recent decks
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(L("home.recent")).font(.headline)
                                Spacer()
                                NavigationLink {
                                    DeckListView()
                                } label: {
                                    Text("すべて見る")
                                        .font(.caption.bold())
                                        .foregroundStyle(Color.accentColor)
                                }
                            }
                            .padding(.horizontal)

                            if deckVM.decks.isEmpty {
                                Text(L("home.empty"))
                                    .font(.subheadline).foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity).padding(40)
                            } else {
                                ForEach(deckVM.decks.prefix(3)) { deck in
                                    NavigationLink { DeckDetailView(deck: deck) } label: {
                                        DeckRowCard(deck: deck)
                                    }
                                    .buttonStyle(.plain)
                                    .padding(.horizontal)
                                    .transformAnchorPreference(key: CoachTargetKey.self, value: .bounds) { dict, anchor in
                                        if deck.id == deckVM.decks.first?.id {
                                            dict[.tapDeck] = anchor
                                        }
                                    }
                                }
                            }
                        }

                        // Mode cards with direct import flow
                        VStack(alignment: .leading, spacing: 10) {
                            Text("新しいデッキを作成").font(.headline).padding(.horizontal)
                            ForEach(AppMode.allCases, id: \.self) { mode in
                                ModeCard(mode: mode) {
                                    handleModeTap(mode)
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                    .padding(.vertical)
                }

                // Confetti celebration overlay
                if stats.showConfetti {
                    ConfettiView()
                        .transition(.opacity)
                        .zIndex(98)
                }

                // Level Up celebration modal overlay
                if stats.showLevelUpEffect {
                    LevelUpModalView(
                        level: stats.level,
                        levelTitle: stats.levelTitle,
                        onDismiss: { stats.showLevelUpEffect = false }
                    )
                    .transition(.scale.combined(with: .opacity))
                    .zIndex(99)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        activeSheet = .createDeck(.default)
                    } label: {
                        Image(systemName: "plus.circle.fill").font(.title3)
                    }
                    .coachMarkTarget(.tapCreate)
                }
            }
            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .createDeck(let mode):
                    CreateDeckView(initialMode: mode)
                case .scriptPaste:
                    ScriptImportView()
                case .powerPoint:
                    PPTXImportView()
                case .pdfAnalysis:
                    PDFImportView(purpose: .paperAnalysis)
                case .profile:
                    ProfileAchievementSheet()
                }
            }
            .onChange(of: activeSheet?.id) { _, newID in
                if newID != nil {
                    coachMark.advance(from: .tapCreate)
                }
            }
            .onChange(of: deckVM.decks.count) { oldCount, newCount in
                if newCount > oldCount {
                    stats.recordStudy(cardCount: 1)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        coachMark.advance(from: .tapSave)
                    }
                }
            }
        }
    }

    // MARK: - Subviews

    private var dailyQuestsWidget: some View {
        Button {
            activeSheet = .profile
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    HStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(AppCleanColor.mint.opacity(0.18))
                                .frame(width: 28, height: 28)
                            Image(systemName: "checklist")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(AppCleanColor.mint)
                        }
                        Text("デイリーミッション")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    Spacer()
                    let completed = stats.dailyQuests.filter(\.isCompleted).count
                    Text("\(completed) / \(stats.dailyQuests.count) 完了")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(completed == stats.dailyQuests.count ? AppCleanColor.mint : AppCleanColor.primaryAccent)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill((completed == stats.dailyQuests.count ? AppCleanColor.mint : AppCleanColor.primaryAccent).opacity(0.14))
                        )
                }

                ForEach(stats.dailyQuests.prefix(2)) { quest in
                    HStack(spacing: 10) {
                        Image(systemName: quest.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(quest.isCompleted ? AppCleanColor.mint : Color.secondary.opacity(0.6))

                        Text(quest.title)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(quest.isCompleted ? .secondary : .primary)
                            .strikethrough(quest.isCompleted, color: .secondary)

                        Spacer()

                        Text("+\(quest.rewardXP) XP")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(quest.isCompleted ? .secondary : AppCleanColor.coral)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                Capsule()
                                    .fill(quest.isCompleted ? Color(uiColor: .tertiarySystemFill) : AppCleanColor.coral.opacity(0.14))
                            )
                    }
                }
            }
            .padding(16)
            .glassCard()
            .padding(.horizontal)
        }
        .buttonStyle(PopPressButtonStyle())
    }

    private func quickStartCard(deck: Deck) -> some View {
        NavigationLink {
            CardStudyView(deck: deck)
        } label: {
            HStack(spacing: 14) {
                Circle()
                    .fill(Color.white.opacity(0.24))
                    .frame(width: 48, height: 48)
                    .overlay(
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text("クイック復習")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)

                    Text("「\(deck.name)」ですぐにスタート")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.9))
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "play.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.white)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AppCleanColor.coral)
                    .shadow(color: AppCleanColor.coral.opacity(0.32), radius: 12, x: 0, y: 6)
            )
            .padding(.horizontal)
        }
        .buttonStyle(PopPressButtonStyle())
    }

    private func handleModeTap(_ mode: AppMode) {
        switch mode {
        case .scriptPaste:
            activeSheet = .scriptPaste
        case .powerPoint:
            activeSheet = .powerPoint
        case .pdfAnalysis:
            activeSheet = .pdfAnalysis
        default:
            activeSheet = .createDeck(mode)
        }
    }

    var totalCards:   Int { deckVM.decks.reduce(0) { $0 + $1.cards.count } }
    var totalMastered: Int { deckVM.decks.reduce(0) { $0 + $1.masteredCount } }
    var allCards: [Flashcard] { deckVM.decks.flatMap(\.cards) }

    var overallProgressRatio: Double {
        guard totalCards > 0 else { return 0 }
        let total = allCards.reduce(0) { $0 + $1.mastery }
        return Double(total) / Double(totalCards * 5)
    }

    var masteryData: [MasteryChartItem] {
        let grouped = Dictionary(grouping: allCards, by: \.masteryLevel)
        return MasteryLevel.allCases.map { level in
            MasteryChartItem(level: level, count: grouped[level, default: []].count)
        }
    }
}

struct MasteryChartItem: Identifiable {
    let level: MasteryLevel
    let count: Int

    var id: String { level.rawValue }
    var label: String { level.label }
    var color: Color {
        switch level {
        case .new: return Color.gray.opacity(0.45)
        case .learning: return AppCleanColor.coral
        case .reviewing: return AppCleanColor.sunny
        case .mastered: return AppCleanColor.mint
        }
    }
}

struct StatPill: View {
    let value: String; let label: String; let icon: String; let color: Color
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.16))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(color)
            }
            Text(value)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
            Text(label)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .glassCard(cornerRadius: 18)
    }
}

struct ModeCard: View {
    let mode: AppMode
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(colorForMode.opacity(0.16))
                    .frame(width: 46, height: 46)
                    .overlay(
                        Image(systemName: mode.iconName)
                            .font(.system(size: 19, weight: .bold))
                            .foregroundStyle(colorForMode)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(mode.localizedName)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                    Text(modeDescription)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(colorForMode.opacity(0.75))
            }
            .padding(14)
            .glassCard(cornerRadius: 18)
        }
        .buttonStyle(PopPressButtonStyle())
        .transformAnchorPreference(key: CoachTargetKey.self, value: .bounds) { dict, anchor in
            if mode == .manualInput {
                dict[.selectManual] = anchor
            }
        }
    }

    var colorForMode: Color {
        switch mode {
        case .default: return AppCleanColor.sky
        case .manualInput: return AppCleanColor.mint
        case .csvImport: return AppCleanColor.violet
        case .pdfAnalysis: return AppCleanColor.coral
        case .powerPoint: return AppCleanColor.berry
        case .scriptPaste: return AppCleanColor.primaryAccent
        }
    }

    var modeDescription: String {
        switch mode {
        case .default: return L("mode.default.desc")
        case .manualInput: return L("mode.manual.desc")
        case .csvImport: return L("mode.csv.desc")
        case .pdfAnalysis: return L("mode.pdf.desc")
        case .powerPoint: return L("mode.pptx.desc")
        case .scriptPaste: return "原稿コピペから重要単語・セリフを自動生成"
        }
    }
}

struct DeckRowCard: View {
    let deck: Deck

    var body: some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(modeColor.opacity(0.16))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: deck.mode.iconName)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(modeColor)
                )

            VStack(alignment: .leading, spacing: 6) {
                Text(deck.name)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(deck.mode.localizedName)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(modeColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(modeColor.opacity(0.14)))

                    Text("\(deck.cards.count) \(L("stats.cards"))")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)

                    if let countdown = deck.presentationCountdownText {
                        Text(countdown)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundStyle(daysRemainingColor)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(daysRemainingColor.opacity(0.14)))
                    }
                }
            }
            Spacer()
            ProgressRing(progress: deck.progressRatio, size: 42)
        }
        .padding(14)
        .glassCard(cornerRadius: 18)
    }

    var daysRemainingColor: Color {
        guard let days = deck.daysUntilPresentation else { return .secondary }
        if days <= 1 { return AppCleanColor.berry }
        if days <= 3 { return AppCleanColor.coral }
        return AppCleanColor.sky
    }

    var modeColor: Color {
        switch deck.mode {
        case .default: return AppCleanColor.sky
        case .manualInput: return AppCleanColor.mint
        case .csvImport: return AppCleanColor.violet
        case .pdfAnalysis: return AppCleanColor.berry
        case .powerPoint: return AppCleanColor.coral
        case .scriptPaste: return AppCleanColor.primaryAccent
        }
    }
}

struct ProgressRing: View {
    let progress: Double; let size: CGFloat
    var body: some View {
        ZStack {
            Circle().stroke(AppCleanColor.primaryAccent.opacity(0.14), lineWidth: max(4, size * 0.11))
            Circle().trim(from: 0, to: progress)
                .stroke(
                    progress >= 0.8 ? AppCleanColor.mint : AppCleanColor.primaryAccent,
                    style: StrokeStyle(lineWidth: max(4, size * 0.11), lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            Text("\(Int(progress * 100))%")
                .font(.system(size: size * 0.27, weight: .heavy, design: .rounded))
        }
        .frame(width: size, height: size)
        .animation(.spring(response: 0.45, dampingFraction: 0.78), value: progress)
    }
}
