import SwiftUI

struct ConfettiPiece: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var color: Color
    var rotation: Double
    var xSpeed: CGFloat
    var ySpeed: CGFloat
    var rotationSpeed: Double
    var shapeType: Int // 0: rect, 1: circle, 2: star
}

struct ConfettiView: View {
    @State private var pieces: [ConfettiPiece] = []
    @State private var timer: Timer?

    let colors: [Color] = [.red, .orange, .yellow, .green, .mint, .cyan, .blue, .purple, .pink]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(pieces) { p in
                    Group {
                        if p.shapeType == 0 {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(p.color)
                                .frame(width: p.size, height: p.size * 0.6)
                        } else if p.shapeType == 1 {
                            Circle()
                                .fill(p.color)
                                .frame(width: p.size * 0.8, height: p.size * 0.8)
                        } else {
                            Image(systemName: "star.fill")
                                .resizable()
                                .foregroundStyle(p.color)
                                .frame(width: p.size * 0.9, height: p.size * 0.9)
                        }
                    }
                    .rotationEffect(.degrees(p.rotation))
                    .position(x: p.x, y: p.y)
                }
            }
            .onAppear {
                spawnPieces(in: proxy.size)
                startAnimation(in: proxy.size)
            }
            .onDisappear {
                timer?.invalidate()
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }

    private func spawnPieces(in size: CGSize) {
        var created: [ConfettiPiece] = []
        for _ in 0..<60 {
            let piece = ConfettiPiece(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: -size.height * 0.5...0),
                size: CGFloat.random(in: 10...18),
                color: colors.randomElement() ?? .yellow,
                rotation: Double.random(in: 0...360),
                xSpeed: CGFloat.random(in: -1.5...1.5),
                ySpeed: CGFloat.random(in: 4...9),
                rotationSpeed: Double.random(in: -10...10),
                shapeType: Int.random(in: 0...2)
            )
            created.append(piece)
        }
        self.pieces = created
    }

    private func startAnimation(in size: CGSize) {
        timer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { _ in
            for i in pieces.indices {
                pieces[i].y += pieces[i].ySpeed
                pieces[i].x += pieces[i].xSpeed
                pieces[i].rotation += pieces[i].rotationSpeed
            }
        }
    }
}
