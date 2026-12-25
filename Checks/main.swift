import CoreGraphics

import Foundation

let suite = "ocean-check-\(UUID())"
let defaults = UserDefaults(suiteName: suite)!
defer { defaults.removePersistentDomain(forName: suite) }
let store = OceanStore(defaults: defaults)
var game = store.restore()
let start = game
let first = Beach.sectors.first { $0.center == CGPoint(x: 1, y: 0) }!
let base = Beach.destination(for: .zero)
assert(game.source == nil && game.progress == 0)
let frame = 1.0 / 60
func sail(to destination: CGPoint) {
    for _ in 0..<180 where game.boat != destination {
        game.advance(seconds: frame, towards: destination)
    }
    assert(game.boat == destination)
}

sail(to: first.center)
let initial = game.tank
for _ in 0..<600 { game.advance(seconds: frame, towards: first.center) }
assert(abs(game.tank - initial - 50) < 1e-7)
store.save(game)
assert(game == store.restore())
var finished = 0
for _ in 0..<1200 {
    if game.advance(seconds: frame, towards: first.center) == .drained(first.id) { finished += 1 }
}
assert(finished == 1 && game.full && game.tank == 100 && game.water(in: first) == 0)
assert(game.coins == Double(Balance.sectorBonus))
sail(to: CGPoint(x: 2, y: 0))
assert(game.remaining.count == 1 && game.source == nil)
sail(to: base)
assert(game.tank == 0 && game.coins == 100 + Double(Balance.sectorBonus))
store.save(game)
assert(store.restore() == game)
print("5 l/s, tank stop, sale, bonus and save/restore OK")

game = start
for sector in Beach.sectors {
    let target = Beach.destination(for: sector.center)
    var trips = 0
    while game.water(in: sector) > 0 {
        sail(to: target)
        for _ in 0..<1300 { game.advance(seconds: frame, towards: target) }
        sail(to: base)
        trips += 1
        assert(trips < 4)
    }
}
assert(game.progress == 1 && game.tank == 0)
assert(abs(game.coins - Double(Beach.sectors.count * (100 + Balance.sectorBonus))) < 0.00001)
print("All \(Beach.sectors.count) sectors reachable and dry, \(game.coins) coins, 100%")


for sector in Beach.sectors where sector.center.distance(to: .zero) < 1.01 {
    game = start
    sail(to: sector.center)
    for _ in 0..<1250 { game.advance(seconds: frame, towards: sector.center) }
    if game.water(in: sector) > 0 { print("Residual water at \(sector.id): \(game.water(in: sector))") }
}
