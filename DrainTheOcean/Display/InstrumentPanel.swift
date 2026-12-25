import SwiftUI

@MainActor @Observable
final class Readout {
    var coins = 0.0
    var tank = 0.0
    var progress = 0.0
    var pumping = false
    var pulses = 0
    var completions = 0

    func show(_ game: OceanGame) {
        coins = game.coins
        tank = game.tank
        progress = game.progress
        pumping = game.source != nil
    }

    var full: Bool { tank >= Balance.tankLiters }
    var guidance: String {
        if full { return "Tank voll! Zurück zur Basis." }
        if progress == 1 && tank > 0 { return "Verkaufe das letzte Wasser an der Basis." }
        if progress == 1 { return "Strand trockengelegt. Auftrag erfüllt." }
        if pumping { return "Der Eimer schöpft automatisch." }
        if tank > 0 { return "An der Basis gibt’s 1 Coin pro Liter." }
        return "Zieh das Boot auf ein Wasserfeld."
    }
}

private let foam = Color(red: 0.27, green: 1, blue: 0.89)
private let gold = Color(red: 1, green: 0.81, blue: 0.34)
private let ice = Color(red: 0.44, green: 0.82, blue: 1)

struct InstrumentPanel: View {
    let display: Readout

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "water.waves")
                    .foregroundStyle(foam)
                    .font(.title2.bold())
                    .accessibilityHidden(true)
                Text("Ozean geleert:")
                    .font(.headline)
                Spacer(minLength: 0)
                Text(display.progress, format: .percent.precision(.fractionLength(2)).rounded(rule: .down))
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .foregroundStyle(foam)
            }
            .accessibilityElement(children: .combine)
            ProgressView(value: display.progress)
                .tint(foam)
                .accessibilityHidden(true)
            HStack(spacing: 6) {
                Meter(title: "Coins", symbol: "circle.inset.filled", color: gold) {
                    Text(display.coins, format: .number.precision(.fractionLength(0...1)))
                }
                Divider().frame(height: 34)
                Meter(title: "Tank", symbol: "drop.fill", color: display.full ? gold : ice) {
                    Text("\(Int(display.tank)) / \(Int(Balance.tankLiters)) l")
                }
                .frame(minWidth: 96)
                Divider().frame(height: 34)
                Meter(title: "Eimer", symbol: "arrow.down.to.line", color: foam) {
                    Text("\(display.pumping ? Int(Balance.bucketPerSecond) : 0) l/s")
                }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.62)
        .monospacedDigit()
        .padding(.horizontal, 17)
        .padding(.vertical, 13)
        .instrumentGlass()
        .sensoryFeedback(.impact(weight: .light, intensity: 0.36), trigger: display.pulses)
        .sensoryFeedback(.success, trigger: display.completions)
    }
}

private struct Meter<Value: View>: View {
    let title: String
    let symbol: String
    let color: Color
    @ViewBuilder let value: () -> Value

    var body: some View {
        VStack(spacing: 3) {
            Label {
                Text(title)
            } icon: {
                Image(systemName: symbol).foregroundStyle(color)
            }
            .font(.subheadline.weight(.medium))
            .foregroundStyle(.white.opacity(0.82))
            value()
                .foregroundStyle(color)
                .font(.system(.title3, design: .rounded, weight: .bold))
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

struct NavigationHint: View {
    let display: Readout

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: display.full ? "arrow.uturn.backward.circle.fill" : (display.pumping ? "drop.fill" : "hand.draw.fill"))
                .font(.title3)
                .foregroundStyle(display.full ? gold : foam)
                .accessibilityHidden(true)
            Text(display.guidance)
                .font(.subheadline.weight(.semibold))
                .minimumScaleFactor(0.8)
                .lineLimit(2)
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 13)
        .instrumentGlass()
    }
}

private extension View {
    func instrumentGlass() -> some View {
        let form = RoundedRectangle(cornerRadius: 24, style: .continuous)
        return background(Color(red: 0.02, green: 0.09, blue: 0.18).opacity(0.66), in: form)
            .background(.thinMaterial, in: form)
            .overlay { form.strokeBorder(ice.opacity(0.22), lineWidth: 1) }
            .shadow(color: .black.opacity(0.28), radius: 12, y: 6)
    }
}
