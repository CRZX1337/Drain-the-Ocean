import SwiftUI
import SpriteKit

struct OceanView: View {
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var sea = OceanScene()

    var body: some View {
        VStack(spacing: 0) {
            InstrumentPanel(display: sea.display)
                .padding(.horizontal, 14)
                .padding(.top, 6)
            SpriteView(scene: sea, preferredFramesPerSecond: 60)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel("Strand, Basis in der Mitte")
                .accessibilityHint("Ziehe das Boot zum Wasser und zum Verkaufen zurück zur Insel.")
                .accessibilityAddTraits(.allowsDirectInteraction)
            NavigationHint(display: sea.display)
                .padding(.horizontal, 12)
                .padding(.bottom, 10)
        }
        .background { Color(uiColor: SeaArt.abyss).ignoresSafeArea() }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .onChange(of: phase, initial: true) {
            sea.setActive(phase != .background)
        }
        .onChange(of: reduceMotion, initial: true) {
            sea.reduceMotion = reduceMotion
        }
        .onDisappear { sea.save() }
    }
}
