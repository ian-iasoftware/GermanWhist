import SwiftUI

// MARK: - Falling particle data
struct FallingParticle: Identifiable {
    let id = UUID()
    var x, y: Double
    var vy: Double
    var rotation: Double
    var rotationSpeed: Double
    var scale: Double
    var opacity: Double
    var lifetime: Double
    var age: Double = 0
}

// MARK: - Losing Animation View
struct LosingAnimationView: View {
    @State private var particles: [FallingParticle] = []
    @State private var isRunning = false
    let trigger: Bool
    
    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !isRunning)) { tl in
                Canvas { ctx, size in
                    for p in particles {
                        let age = min(p.age, p.lifetime)
                        let frac = age / p.lifetime
                        let fadeOut = frac < 0.7 ? p.opacity : p.opacity * (1.0 - (frac - 0.7) / 0.3)
                        ctx.opacity = fadeOut
                        ctx.translateBy(x: p.x, y: p.y)
                        ctx.rotate(by: Angle(degrees: p.rotation))
                        
                        // Draw a sad card symbol
                        let cardRect = CGRect(x: -8 * p.scale, y: -12 * p.scale,
                                            width: 16 * p.scale, height: 24 * p.scale)
                        
                        // Card background
                        ctx.fill(Path(roundedRect: cardRect, cornerRadius: 2 * p.scale), 
                                with: .color(.white.opacity(0.3)))
                        ctx.stroke(Path(roundedRect: cardRect, cornerRadius: 2 * p.scale),
                                  with: .color(.white.opacity(0.5)), lineWidth: 1)
                        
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
        let minY = min(-20, -size.height * 0.2)
        let maxY = max(-20, -size.height * 0.2)
        
        particles = (0..<60).map { _ in
            FallingParticle(
                x: Double.random(in: 0...maxWidth),
                y: Double.random(in: minY...maxY),
                vy: Double.random(in: 150...300),
                rotation: Double.random(in: -30...30),
                rotationSpeed: Double.random(in: -60...60),
                scale: Double.random(in: 0.5...1.2),
                opacity: Double.random(in: 0.4...0.8),
                lifetime: Double.random(in: 2.0...3.5)
            )
        }
        isRunning = true
    }
    
    private func updateParticles() {
        let dt = 1.0 / 60.0
        let gravity = 300.0
        particles = particles.compactMap { p in
            var q = p
            q.age += dt
            q.x += sin(q.age * 2.0) * 30 * dt  // Slight side-to-side drift
            q.y += q.vy * dt
            q.vy += gravity * dt
            q.rotation += q.rotationSpeed * dt
            return q.age < q.lifetime ? q : nil
        }
        if particles.isEmpty { isRunning = false }
    }
}
