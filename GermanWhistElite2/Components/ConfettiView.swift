import SwiftUI

// MARK: - Particle data
struct ConfettiParticle: Identifiable {
    let id   = UUID()
    var x, y: Double
    var vx, vy: Double
    var rotation: Double
    var rotationSpeed: Double
    var scale: Double
    var color: Color
    var lifetime: Double
    var age: Double = 0
    var shape: Int   // 0=rect, 1=circle, 2=triangle
}

// MARK: - Confetti View
struct ConfettiView: View {
    @State private var particles: [ConfettiParticle] = []
    @State private var isRunning = false
    let trigger: Bool

    private let colors: [Color] = [
        .goldAccent, .white, Color(red: 0.9, green: 0.2, blue: 0.3),
        Color(red: 0.2, green: 0.7, blue: 1.0), Color(red: 0.5, green: 1.0, blue: 0.3),
        .goldDark, Color(red: 1.0, green: 0.8, blue: 0.2)
    ]

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !isRunning)) { tl in
                Canvas { ctx, size in
                    let now = tl.date.timeIntervalSinceReferenceDate
                    for p in particles {
                        let age  = min(p.age, p.lifetime)
                        let frac = age / p.lifetime
                        let opacity = frac < 0.8 ? 1.0 : (1.0 - frac) / 0.2
                        ctx.opacity = opacity
                        ctx.translateBy(x: p.x, y: p.y)
                        ctx.rotate(by: Angle(degrees: p.rotation))

                        switch p.shape {
                        case 0:
                            let r = CGRect(x: -5 * p.scale, y: -3 * p.scale,
                                           width: 10 * p.scale, height: 6 * p.scale)
                            ctx.fill(Path(r), with: .color(p.color))
                        case 1:
                            ctx.fill(Path(ellipseIn: CGRect(x: -4*p.scale, y: -4*p.scale,
                                                            width: 8*p.scale, height: 8*p.scale)),
                                     with: .color(p.color))
                        default:
                            var tri = Path()
                            let s = 7.0 * p.scale
                            tri.move(to: CGPoint(x: 0, y: -s))
                            tri.addLine(to: CGPoint(x: s * 0.866, y: s * 0.5))
                            tri.addLine(to: CGPoint(x: -s * 0.866, y: s * 0.5))
                            tri.closeSubpath()
                            ctx.fill(tri, with: .color(p.color))
                        }

                        ctx.translateBy(x: -p.x, y: -p.y)
                        ctx.rotate(by: Angle(degrees: -p.rotation))
                        ctx.opacity = 1
                    }
                }
                .onChange(of: tl.date) { _, _ in updateParticles() }
            }
            .onChange(of: trigger) { _, newVal in
                if newVal { spawnParticles(in: geo.size) }
            }
            .onAppear {
                if trigger { spawnParticles(in: geo.size) }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func spawnParticles(in size: CGSize) {
        guard size.width > 0 && size.height > 0 else { return }
        
        let maxWidth = max(size.width, 1)
        let minY = min(-20, -size.height * 0.3)
        let maxY = max(-20, -size.height * 0.3)
        
        particles = (0..<120).map { _ in
            ConfettiParticle(
                x:             Double.random(in: 0...maxWidth),
                y:             Double.random(in: minY...maxY),
                vx:            Double.random(in: -80...80),
                vy:            Double.random(in: 200...500),
                rotation:      Double.random(in: 0...360),
                rotationSpeed: Double.random(in: -180...180),
                scale:         Double.random(in: 0.6...1.4),
                color:         colors.randomElement()!,
                lifetime:      Double.random(in: 1.8...3.2),
                shape:         Int.random(in: 0...2)
            )
        }
        isRunning = true
    }

    private func updateParticles() {
        let dt = 1.0 / 60.0
        let gravity = 400.0
        particles = particles.compactMap { p in
            var q = p
            q.age      += dt
            q.x        += q.vx * dt
            q.y        += q.vy * dt
            q.vy       += gravity * dt
            q.rotation += q.rotationSpeed * dt
            return q.age < q.lifetime ? q : nil
        }
        if particles.isEmpty { isRunning = false }
    }
}
