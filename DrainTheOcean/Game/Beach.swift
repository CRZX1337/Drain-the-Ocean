import CoreGraphics

import Foundation

struct Beach {
    struct Sector: Identifiable {
        let id: String
        let center: CGPoint
    }

    static let dock = CGPoint(x: 0.33, y: -0.23)
    static let rowHeight = sqrt(3.0) / 2
    static let sectors: [Sector] = (-3...3).flatMap { row -> [Sector] in
        let staggered = !row.isMultiple(of: 2)
        return (-2...(staggered ? 1 : 2)).compactMap { column in
            guard row != 0 || column != 0 else { return nil }
            let center = CGPoint(x: Double(column) + (staggered ? 0.5 : 0), y: Double(row) * rowHeight)
            return Sector(id: "strand.\(row).\(column)", center: center)
        }
    }

    static func destination(for touch: CGPoint) -> CGPoint {
        if touch.distance(to: .zero) <= Balance.dockRadius { return dock }
        guard let nearest = sectors.min(by: {
            touch.distance(to: $0.center) < touch.distance(to: $1.center)
        }) else { return dock }
        // Clamp the outer coast and snap slightly imprecise taps to the jetty.
        let distance = touch.distance(to: nearest.center)
        if distance > 0.5 && touch.distance(to: .zero) < distance { return dock }
        if distance > 0.5 { return nearest.center }
        return touch
    }
}

extension CGPoint {
    func distance(to other: CGPoint) -> CGFloat {
        hypot(x - other.x, y - other.y)
    }
}
