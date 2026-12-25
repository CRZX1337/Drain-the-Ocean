import CoreGraphics

import Foundation

struct OceanGame: Codable, Equatable {
    enum Event: Equatable {
        case sold(Double)
        case drained(Beach.Sector.ID)
    }

    private(set) var boat = Beach.dock
    private(set) var tank = 0.0
    private(set) var coins = 0.0
    private(set) var remaining: [Beach.Sector.ID: Double] = [:]

    var full: Bool { tank >= Balance.tankLiters }
    var progress: Double {
        let total = Double(Beach.sectors.count) * Balance.sectorLiters
        return 1 - Beach.sectors.reduce(0) { $0 + water(in: $1) } / total
    }

    func water(in sector: Beach.Sector) -> Double {
        remaining[sector.id, default: Balance.sectorLiters]
    }

    var source: Beach.Sector? {
        guard !full, boat.distance(to: .zero) > Balance.dockRadius else { return nil }
        var nearest: Beach.Sector?
        var distance = Balance.intakeRadius
        for sector in Beach.sectors where water(in: sector) > 0 {
            let gap = sector.center.distance(to: boat)
            if gap <= distance {
                distance = gap
                nearest = sector
            }
        }
        return nearest
    }

    @discardableResult
    mutating func advance(seconds: Double, towards destination: CGPoint) -> Event? {
        let distance = boat.distance(to: destination)
        let step = seconds * Balance.boatSpeed
        if distance <= step {
            boat = destination
        } else {
            boat.x += (destination.x - boat.x) * step / distance
            boat.y += (destination.y - boat.y) * step / distance
        }

        if boat.distance(to: .zero) <= Balance.dockRadius {
            guard tank > 0 else { return nil }
            let payout = tank * Balance.coinsPerLiter
            coins += payout
            tank = 0
            return .sold(payout)
        }
        guard let sector = source else { return nil }
        let liters = water(in: sector)
        let volume = min(seconds * Balance.bucketPerSecond, Balance.tankLiters - tank, liters)
        tank += volume
        // Avoid fractional frame residues stranding an otherwise finished sector.
        if Balance.tankLiters - tank < 1e-8 { tank = Balance.tankLiters }
        if liters - volume < 1e-8 {
            remaining[sector.id] = 0
            coins += Double(Balance.sectorBonus)
            return .drained(sector.id)
        }
        remaining[sector.id] = liters - volume
        return nil
    }
}
