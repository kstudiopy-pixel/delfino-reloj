import SwiftUI

@main
struct DelfinoRelojApp: App {
    @StateObject private var reloj = RelojManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(reloj)
                .preferredColorScheme(.dark)
        }
    }
}
