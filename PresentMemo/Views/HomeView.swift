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
                                    .font(.title2.bold())
                                    .foregroundStyle(Color.primary)
                                Text("プレゼン原稿・重要単語の暗記")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            // Gamification Badges Button
                            Button {
                                activeSheet = .profile
                            } label: {
                                HStack(spacing: 6) {
                                    StreakFlameBadge(streakCount: stats.streakCount, isActiveToday: stats.isStreakActiveToday)
                                    XpPillBadge(level: stats.level, totalXP: stats.totalXP)
                                }
                            }
                            .buttonStyle(.plain)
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
                                StatPill(value: "\(deckVM.decks.count)",  label: L("stats.decks"),   icon: "books.vertical.fill",  color: .blue)
                                StatPill(value: "\(totalCards)",          label: L("stats.cards"),   icon: "rectangle.stack.fill", color: .orange)
                                StatPill(value: "\(totalMastered)",       label: L("stats.mastered"),icon: "checkmark.seal.fill",  color: .green)
                            }.padding(.horizontal)
                        }

                        // Learning chart
                        if totalCards > 0 {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(L("home.stats_chart_title"))
                                        .font(.headline)
                                    Spacer()
                                    Text("習得率 \(Int(overallProgressRatio * 100))%")
                                        .font(.caption.bold())
                                        .foregroundStyle(Color.accentColor)
                                }

                                Chart(masteryData) { item in
                                    BarMark(
                                        x: .value(L("home.stats_chart_x"), item.label),
                                        y: .value(L("home.stats_chart_y"), item.count)
                                    )
                                    .foregroundStyle(item.color)
                                    .cornerRadius(4)
                                    .annotation(position: .top) {
                                        Text("\(item.count)")
                                            .font(.caption2.bold())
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
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "checklist")
                            .foregroundStyle(Color.accentColor)
                        Text("デイリーミッション")
                            .font(.subheadline.bold())
                    }
                    Spacer()
                    let completed = stats.dailyQuests.filter(\.isCompleted).count
                    Text("\(completed) / \(stats.dailyQuests.count) 完了")
                        .font(.caption.bold())
                        .foregroundStyle(completed == stats.dailyQuests.count ? Color.green : Color.secondary)
                }

                // Quests miniature list
                ForEach(stats.dailyQuests.prefix(2)) { quest in
                    HStack(spacing: 8) {
                        Image(systemName: quest.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.caption)
                            .foregroundStyle(quest.isCompleted ? Color.green : Color.secondary)

                        Text(quest.title)
                            .font(.caption)
                            .foregroundStyle(quest.isCompleted ? .secondary : .primary)
                            .strikethrough(quest.isCompleted, color: .secondary)

                        Spacer()

                        Text("+\(quest.rewardXP) XP")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(quest.isCompleted ? Color.secondary : Color.accentColor)
                    }
                }
            }
            .padding(14)
            .glassCard()
            .padding(.horizontal)
        }
        .buttonStyle(.plain)
    }

    private func quickStartCard(deck: Deck) -> some View {
        NavigationLink {
            CardStudyView(deck: deck)
        } label: {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.orange.opacity(0.12))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "bolt.fill")
                            .font(.headline)
                            .foregroundStyle(Color.orange)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text("クイック復習")
                        .font(.subheadline.bold())
                        .foregroundStyle(.primary)

                    Text("「\(deck.name)」ですぐに暗記をスタート")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(12)
            .glassCard()
            .padding(.horizontal)
        }
        .buttonStyle(.plain)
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
        case .new: return .gray
        case .learning: return .orange
        case .reviewing: return .yellow
        case .mastered: return .green
        }
    }
}

struct StatPill: View {
    let value: String; let label: String; let icon: String; let color: Color
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon).font(.title3).foregroundStyle(color)
            Text(value).font(.title2).bold()
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 12)
        .glassCard(cornerRadius: 11)
    }
}

struct ModeCard: View {
    let mode: AppMode
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 10)
                    .fill(colorForMode.opacity(0.12))
                    .frame(width: 42, height: 42)
                    .overlay(
                        Image(systemName: mode.iconName)
                            .font(.headline)
                            .foregroundStyle(colorForMode)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    Text(mode.localizedName).font(.subheadline.bold())
                    Text(modeDescription).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
            }
            .padding(12)
            .glassCard()
        }
        .buttonStyle(.plain)
        .transformAnchorPreference(key: CoachTargetKey.self, value: .bounds) { dict, anchor in
            if mode == .manualInput {
                dict[.selectManual] = anchor
            }
        }
    }

    var colorForMode: Color {
        switch mode {
        case .default: return .blue
        case .manualInput: return .teal
        case .csvImport: return .indigo
        case .pdfAnalysis: return .orange
        case .powerPoint: return .red
        case .scriptPaste: return Color.accentColor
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
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(deck.name).font(.headline)
                HStack(spacing: 8) {
                    Text(deck.mode.localizedName)
                        .font(.caption).bold()
                        .foregroundStyle(modeColor)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(modeColor.opacity(0.12)).cornerRadius(6)

                    Text("\(deck.cards.count) \(L("stats.cards"))")
                        .font(.caption).foregroundStyle(.secondary)

                    if let countdown = deck.presentationCountdownText {
                        Text(countdown)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(daysRemainingColor)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(daysRemainingColor.opacity(0.12))
                            .cornerRadius(6)
                    }
                }
            }
            Spacer()
            ProgressRing(progress: deck.progressRatio, size: 36)
        }
        .padding(14)
        .glassCard()
    }

    var daysRemainingColor: Color {
        guard let days = deck.daysUntilPresentation else { return .secondary }
        if days <= 1 { return .red }
        if days <= 3 { return .orange }
        return .blue
    }

    var modeColor: Color {
        switch deck.mode {
        case .default: return .blue
        case .manualInput: return .teal
        case .csvImport: return .indigo
        case .pdfAnalysis: return .red
        case .powerPoint: return .orange
        case .scriptPaste: return .purple
        }
    }
}

struct ProgressRing: View {
    let progress: Double; let size: CGFloat
    var body: some View {
        ZStack {
            Circle().stroke(Color.gray.opacity(0.18), lineWidth: 3.5)
            Circle().trim(from: 0, to: progress)
                .stroke(
                    Color.accentColor,
                    style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            Text("\(Int(progress * 100))%").font(.system(size: size * 0.28, weight: .bold))
        }
        .frame(width: size, height: size)
        .animation(.easeInOut, value: progress)
    }
}
