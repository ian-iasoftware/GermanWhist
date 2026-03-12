import SwiftUI
import SwiftData

@main
struct GermanWhistEliteApp: App {

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: GameSession.self)
    }
}
