import SwiftUI

struct ContentView: View {
    @State private var route: AppRoute = .menu

    var body: some View {
        ZStack {
            Theme.tableGreen
                .ignoresSafeArea()

            switch route {
            case .menu:
                MenuView(route: $route)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.95)),
                        removal: .opacity.combined(with: .scale(scale: 1.05))
                    ))
            case .game(let difficulty):
                GameView(difficulty: difficulty, route: $route)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .bottom)),
                        removal: .opacity
                    ))
            case .stats:
                StatsView(route: $route)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .trailing)),
                        removal: .opacity.combined(with: .move(edge: .trailing))
                    ))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.82), value: route)
    }
}

enum AppRoute: Equatable {
    case menu
    case game(Difficulty)
    case stats
}
