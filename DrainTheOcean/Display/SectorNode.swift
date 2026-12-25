import SpriteKit

@MainActor
final class SectorNode: SKNode {
    let sector: Beach.Sector
    private let surface = SKSpriteNode(texture: SeaArt.water)
    private let detail: SKSpriteNode
    private var fraction: Double = -1
    private let depth: CGFloat

    init(sector: Beach.Sector, pattern: SKTexture) {
        self.sector = sector
        depth = min(1, sector.center.distance(to: .zero) / 3)
        detail = SKSpriteNode(texture: pattern)
        super.init()
        position = CGPoint(x: sector.center.x * 100, y: sector.center.y * 100)
        surface.colorBlendFactor = 1
        addChild(surface)
        detail.zPosition = 1
        addChild(detail)
    }

    required init?(coder: NSCoder) { nil }

    func refresh(_ game: OceanGame) {
        let next = game.water(in: sector) / Balance.sectorLiters
        guard next != fraction else { return }
        fraction = next
        surface.color = SeaArt.tint(fraction: next, depth: depth)
        if next == 0 {
            detail.texture = SeaArt.seabed
            detail.alpha = 1
        } else {
            detail.alpha = min(1, 0.36 + next)
        }
    }
}
