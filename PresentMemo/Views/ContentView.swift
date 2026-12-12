import SwiftUI

struct ContentView: View {
    @EnvironmentObject var deckVM: DeckViewModel
    @EnvironmentObject var coachMark: CoachMarkManager
    @State private var selectedTab = 0
    @AppStorage("onboarding.completed") private var onboardingCompleted = false
    @State private var showBrandSplash = true

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                HomeView()
                    .tabItem { Label(L("tab.home"), systemImage: "house.fill") }
                    .tag(0)
                DeckListView()
                    .tabItem { Label(L("tab.decks"), systemImage: "books.vertical.fill") }
                    .tag(1)
                SettingsView()
                    .tabItem { Label(L("tab.settings"), systemImage: "gearshape.fill") }
                    .tag(2)
            }

            if showBrandSplash {
                BrandSplashView()
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .coachMarkOverlay(for: [.tapCreate, .tapDeck, .addCard, .done])
        .onAppear {
            if onboardingCompleted {
                coachMark.startIfNeeded()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeOut(duration: 0.25)) {
                    showBrandSplash = false
                }
            }
        }
        .onChange(of: coachMark.requestedTab) { _, tab in
            if let tab {
                selectedTab = tab
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { !onboardingCompleted },
            set: { _ in }
        )) {
            StartView {
                onboardingCompleted = true
                coachMark.startIfNeeded()
            } onOpenTutorial: {
                onboardingCompleted = true
                coachMark.restart()
            }
        }
    }
}

func L(_ key: String) -> String { NSLocalizedString(key, comment: "") }

private struct BrandSplashView: View {
    @State private var isVisible = false

    var body: some View {
        ZStack {
            AuroraBackground()

            VStack(spacing: 10) {
                Text("MAIORAL")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundStyle(AppCleanColor.primaryAccent)
                Text(L("splash.tagline"))
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .padding(24)
            .scaleEffect(isVisible ? 1 : 0.94)
            .opacity(isVisible ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) {
                isVisible = true
            }
        }
    }
}

private struct StartView: View {
    let onStart: () -> Void
    let onOpenTutorial: () -> Void
    @State private var animateIn = false
    @State private var buttonPulse = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(L("start.eyebrow"))
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(AppCleanColor.coral)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(AppCleanColor.coral.opacity(0.14)))

                        Text(L("start.title"))
                            .font(.system(size: 30, weight: .heavy, design: .rounded))
                            .fixedSize(horizontal: false, vertical: true)

                        Text(L("start.subtitle"))
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                            .lineSpacing(3)
                    }
                    .padding(.top, 14)
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 18)
                    .animation(.spring(response: 0.55, dampingFraction: 0.86), value: animateIn)

                    StudyLoopGraphic()
                        .opacity(animateIn ? 1 : 0)
                        .scaleEffect(animateIn ? 1 : 0.94)
                        .offset(y: animateIn ? 0 : 18)
                        .animation(.spring(response: 0.6, dampingFraction: 0.82).delay(0.08), value: animateIn)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10)
                        ],
                        spacing: 10
                    ) {
                        FlowTile(title: L("tutorial.page1.title"), icon: "folder.badge.plus", tint: StudyTheme.accent)
                            .entryAnimation(animateIn, delay: 0.16)
                        FlowTile(title: L("tutorial.page2.title"), icon: "rectangle.stack", tint: .blue)
                            .entryAnimation(animateIn, delay: 0.22)
                        FlowTile(title: L("tutorial.page3.title"), icon: "speaker.wave.2", tint: .orange)
                            .entryAnimation(animateIn, delay: 0.28)
                        FlowTile(title: L("tutorial.page4.title"), icon: "bell", tint: .indigo)
                            .entryAnimation(animateIn, delay: 0.34)
                    }

                    VStack(spacing: 10) {
                        Button(action: onStart) {
                            Text(L("start.cta"))
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 4)
                        }
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.roundedRectangle(radius: 8))
                        .controlSize(.large)
                        .scaleEffect(buttonPulse ? 1.012 : 1)
                        .animation(
                            .easeInOut(duration: 1.35).repeatForever(autoreverses: true),
                            value: buttonPulse
                        )

                        Button(action: onOpenTutorial) {
                            Label(L("start.tutorial_cta"), systemImage: "hand.tap")
                                .font(.subheadline.weight(.medium))
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(StudyTheme.accent)
                        .controlSize(.large)
                    }
                    .opacity(animateIn ? 1 : 0)
                    .offset(y: animateIn ? 0 : 14)
                    .animation(.spring(response: 0.55, dampingFraction: 0.86).delay(0.42), value: animateIn)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(L("start.note.title"))
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.primary)
                    }
                    .padding(.horizontal, 2)
                    .opacity(animateIn ? 1 : 0)
                    .animation(.easeOut(duration: 0.35).delay(0.55), value: animateIn)
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 28)
            }
            .background(StudyTheme.background.ignoresSafeArea())
            .navigationTitle(L("app.name"))
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            animateIn = false
            buttonPulse = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                animateIn = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                buttonPulse = true
            }
        }
    }
}

private struct StudyLoopGraphic: View {
    @State private var floatCards = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(StudyTheme.card)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(StudyTheme.border, lineWidth: 1)
                )

            HStack(spacing: 18) {
                ZStack {
                    CardPreview(offset: CGSize(width: -14, height: floatCards ? 9 : 14), rotation: floatCards ? -9 : -6, opacity: 0.55)
                    CardPreview(offset: CGSize(width: 0, height: floatCards ? -3 : 3), rotation: floatCards ? 1.5 : -1.5, opacity: 1)
                    CardPreview(offset: CGSize(width: 14, height: floatCards ? -15 : -9), rotation: floatCards ? 9 : 5, opacity: 0.8)
                }
                .frame(width: 112, height: 120)
                .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: floatCards)

                VStack(alignment: .leading, spacing: 12) {
                    MiniMetric(value: "3", label: L("start.metric.words"))
                    MiniMetric(value: "10m", label: L("start.metric.recall"))
                }
                Spacer(minLength: 0)
            }
            .padding(18)
        }
        .frame(height: 156)
        .onAppear {
            floatCards = true
        }
    }
}

private struct CardPreview: View {
    let offset: CGSize
    let rotation: Double
    let opacity: Double

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color(uiColor: .systemBackground))
            .overlay(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 8) {
                    Capsule()
                        .fill(StudyTheme.accent.opacity(0.85))
                        .frame(width: 42, height: 6)
                    Capsule()
                        .fill(Color.secondary.opacity(0.28))
                        .frame(width: 74, height: 6)
                    Capsule()
                        .fill(Color.secondary.opacity(0.18))
                        .frame(width: 56, height: 6)
                    Spacer()
                    Image(systemName: "text.bubble")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(StudyTheme.accent)
                }
                .padding(12)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(StudyTheme.border, lineWidth: 1)
            )
            .frame(width: 84, height: 108)
            .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
            .rotationEffect(.degrees(rotation))
            .offset(offset)
            .opacity(opacity)
    }
}

private struct MiniMetric: View {
    let value: String
    let label: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(value)
                .font(.system(.title2, design: .rounded, weight: .bold))
                .foregroundStyle(.primary)
                .frame(minWidth: 44, alignment: .leading)
            Text(label)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }
}

private struct FlowTile: View {
    let title: String
    let icon: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 30, height: 28, alignment: .leading)
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            Spacer()
        }
        .frame(maxWidth: .infinity, minHeight: 86, alignment: .topLeading)
        .padding(14)
        .background(StudyTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(StudyTheme.border, lineWidth: 1)
        )
    }
}

private extension View {
    func entryAnimation(_ isVisible: Bool, delay: Double) -> some View {
        self
            .opacity(isVisible ? 1 : 0)
            .scaleEffect(isVisible ? 1 : 0.9)
            .offset(y: isVisible ? 0 : 14)
            .animation(.spring(response: 0.5, dampingFraction: 0.78).delay(delay), value: isVisible)
    }
}
