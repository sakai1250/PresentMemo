import SwiftUI

struct TrainingOverlayView: View {
    let progress: Float
    let sessionCount: Int

    @State private var isBouncing = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(AppCleanColor.sky.opacity(0.16))
                        .frame(width: 84, height: 84)
                        .scaleEffect(isBouncing ? 1.08 : 0.96)

                    Circle()
                        .fill(AppCleanColor.primaryAccent)
                        .frame(width: 60, height: 60)

                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                        .rotationEffect(.degrees(isBouncing ? 180 : 0))
                }

                VStack(spacing: 6) {
                    Text("データを更新中...")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)

                    if sessionCount > 0 {
                        Text("\(sessionCount)件の履歴を反映しています")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }

                VStack(spacing: 6) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(AppCleanColor.primaryAccent.opacity(0.16))

                            Capsule()
                                .fill(AppCleanColor.primaryAccent)
                                .frame(width: max(0, geo.size.width * CGFloat(progress)))
                                .animation(.easeInOut(duration: 0.15), value: progress)
                        }
                    }
                    .frame(height: 8)
                    .frame(width: 210)

                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(AppCleanColor.primaryAccent)
                }
            }
            .padding(26)
            .glassCard(cornerRadius: 24)
            .padding(.horizontal, 40)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                isBouncing = true
            }
        }
    }
}
