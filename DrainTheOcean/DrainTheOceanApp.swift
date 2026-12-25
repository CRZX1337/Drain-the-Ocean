import SwiftUI

@main
struct DrainTheOceanApp: App {
    var body: some Scene {
        WindowGroup {
            OceanView()
                .preferredColorScheme(.dark)
                .environment(\.locale, Locale(identifier: "de_DE"))
        }
    }
}
