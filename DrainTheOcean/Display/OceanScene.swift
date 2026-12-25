import SpriteKit

@MainActor
final class OceanScene: SKScene {
    let display = Readout()
    var reduceMotion = false
    private let store = OceanStore()
    private var game: OceanGame
    private var destination: CGPoint
    private var lastFrame: TimeInterval?
    private var active = true
    private var nextPulse = 0.0
    private var nextSave = 0.0
    private var nextReadout = 0.0
    private var nextSpark = 0.0
    private var dirty = false
    private var steeringTouch: UITouch?

    private let chart = SKNode()
    private var tiles = [SectorNode]()
    private let vessel = SKSpriteNode(texture: SeaArt.boat)
    private let range = SKShapeNode(circleOfRadius: Balance.intakeRadius * 100)
    private let highlight = SKShapeNode(path: SeaArt.hexagon(radius: 54.5))
    private let city = SKSpriteNode(texture: SeaArt.city)
    private let beacon = SeaArt.glow(SeaArt.amber, size: 48, opacity: 0.72)
    private let baseLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")

    override init() {
        let initial = store.restore()
        game = initial
        destination = initial.boat
        super.init(size: CGSize(width: 390, height: 540))
        scaleMode = .resizeFill
        backgroundColor = SeaArt.abyss
        display.show(initial)
        isUserInteractionEnabled = true
    }

    required init?(coder: NSCoder) { nil }

    override func didMove(to view: SKView) {
        guard chart.parent == nil else { return }
        // The view can arrive paused from a host that never reports itself active.
        view.isPaused = false
        isPaused = false
        addChild(chart)
        let patterns = (0..<5).map { SeaArt.glints($0) }
        for (index, sector) in Beach.sectors.enumerated() {
            let tile = SectorNode(sector: sector, pattern: patterns[index % patterns.count])
            tile.refresh(game)
            chart.addChild(tile)
            tiles.append(tile)
        }
        addLandmarks()
        highlight.strokeColor = SeaArt.aqua
        highlight.lineWidth = 2.6
        highlight.glowWidth = 3
        highlight.zPosition = 4
        chart.addChild(highlight)
        range.lineWidth = 1.6
        range.fillColor = SeaArt.aqua.withAlphaComponent(0.06)
        range.zPosition = 6
        chart.addChild(range)
        vessel.setScale(0.68)
        vessel.zPosition = 9
        vessel.zRotation = -2.18
        chart.addChild(vessel)
        layoutChart()
        render(at: 0)
    }

    private func addLandmarks() {
        let deepLight = SeaArt.glow(UIColor(rgb: 0x00babc), size: 300, opacity: 0.26)
        deepLight.zPosition = -1
        chart.addChild(deepLight)
        let island = SKSpriteNode(texture: SeaArt.island)
        island.zPosition = 5
        island.setScale(0.87)
        chart.addChild(island)
        beacon.position.y = 31
        beacon.zPosition = 6
        chart.addChild(beacon)
        baseLabel.text = "BASIS"
        baseLabel.fontSize = 15
        baseLabel.fontColor = .white
        baseLabel.verticalAlignmentMode = .center
        baseLabel.position.y = -54
        baseLabel.zPosition = 7
        let backing = SKShapeNode(rectOf: CGSize(width: 70, height: 24), cornerRadius: 12)
        backing.fillColor = SeaArt.abyss.withAlphaComponent(0.94)
        backing.strokeColor = SeaArt.aqua.withAlphaComponent(0.6)
        backing.position = baseLabel.position
        backing.zPosition = 6.5
        chart.addChild(backing)
        chart.addChild(baseLabel)

        city.position.y = 244
        city.zPosition = 2
        city.blendMode = .add
        chart.addChild(city)
        let name = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        name.text = "A T L A N T I S"
        name.fontSize = 15
        name.fontColor = UIColor(rgb: 0xffdf8c, alpha: 0.82)
        name.position.y = 316
        name.zPosition = 3
        chart.addChild(name)

        let beach = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        beach.text = "S T R A N D"
        beach.fontSize = 16
        beach.fontColor = UIColor(rgb: 0x90e9ff)
        beach.position.y = -338
        chart.addChild(beach)
        for side in [-1.0, 1.0] {
            let rule = SKSpriteNode(color: UIColor(rgb: 0x215771), size: CGSize(width: 86, height: 1.4))
            rule.position = CGPoint(x: side * 112, y: -332)
            chart.addChild(rule)
        }
    }

    override func didChangeSize(_ oldSize: CGSize) { layoutChart() }

    private func layoutChart() {
        chart.position = CGPoint(x: size.width / 2, y: size.height / 2)
        chart.setScale(max(0.01, min(size.width / 526, size.height / 702)))
    }

    func setActive(_ value: Bool) {
        active = value
        lastFrame = nil
        if !value {
            steeringTouch = nil
            destination = game.boat
            save()
        }
    }

    func save() {
        guard dirty else { return }
        store.save(game)
        dirty = false
    }

    override func update(_ currentTime: TimeInterval) {
        guard active else { return }
        let delta = min(max(0, currentTime - (lastFrame ?? currentTime)), 0.1)
        lastFrame = currentTime
        let previous = game.boat
        let amount = game.tank
        let event = game.advance(seconds: delta, towards: destination)
        if game.boat != previous {
            let dx = game.boat.x - previous.x
            let dy = game.boat.y - previous.y
            vessel.zRotation = atan2(-dx, dy)
        }
        dirty = dirty || previous != game.boat || amount != game.tank || event != nil
        if amount != game.tank || event != nil {
            for tile in tiles { tile.refresh(game) }
        }
        render(at: currentTime)
        if let event {
            switch event {
            case .sold(let coins):
                let value = coins.formatted(.number.precision(.fractionLength(0...2)).locale(Locale(identifier: "de_DE")))
                floatGain("+\(value) Coins", at: .zero)
            case .drained(let id):
                display.completions += 1
                let point = tiles.first(where: { $0.sector.id == id })?.position ?? vessel.position
                floatGain("+\(Balance.sectorBonus) Coins", at: point)
            }
        }
        if currentTime >= nextReadout || event != nil || game.full != display.full {
            display.show(game)
            nextReadout = currentTime + 0.1
        }
        if currentTime >= nextSave || event != nil || (game.full && amount != game.tank) {
            save()
            nextSave = currentTime + Balance.saveInterval
        }
    }

    private func render(at time: Double) {
        let p = CGPoint(x: game.boat.x * 100, y: game.boat.y * 100)
        vessel.position = p
        range.position = p
        city.alpha = reduceMotion ? 0.42 : 0.42 + 0.06 * sin(time * 1.3)
        beacon.alpha = reduceMotion ? 0.65 : 0.62 + 0.22 * sin(time * 2.4)
        baseLabel.fontColor = game.full ? SeaArt.amber : .white
        range.strokeColor = (game.full ? SeaArt.amber : SeaArt.aqua).withAlphaComponent(0.82)
        guard let source = game.source else {
            highlight.isHidden = true
            nextPulse = 0
            return
        }
        highlight.position = CGPoint(x: source.center.x * 100, y: source.center.y * 100)
        highlight.isHidden = false
        if time >= nextPulse {
            display.pulses += 1
            nextPulse = time + 0.85
        }
        if time >= nextSpark && !reduceMotion {
            addParticle(near: highlight.position)
            nextSpark = time + 0.065
        }
    }

    private func addParticle(near point: CGPoint) {
        let angle = CGFloat.random(in: 0...(2 * .pi))
        let radius = CGFloat.random(in: 26...44)
        let spark = SeaArt.glow(SeaArt.aqua, size: 13, opacity: 1)
        spark.zPosition = 8
        spark.position = CGPoint(x: point.x + cos(angle) * radius, y: point.y + sin(angle) * radius)
        chart.addChild(spark)
        let motion = SKAction.move(to: vessel.position, duration: 0.38)
        motion.timingMode = .easeIn
        spark.run(.sequence([.group([motion, .scale(to: 0.35, duration: 0.38)]), .removeFromParent()]))
    }

    private func floatGain(_ text: String, at point: CGPoint) {
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = text
        label.fontColor = SeaArt.amber
        label.fontSize = 22
        label.verticalAlignmentMode = .center
        let plate = SKShapeNode(rectOf: CGSize(width: label.frame.width + 26, height: 40), cornerRadius: 20)
        plate.fillColor = SeaArt.abyss
        plate.strokeColor = SeaArt.amber.withAlphaComponent(0.74)
        plate.addChild(label)
        label.zPosition = 1
        let edge = 248 - plate.frame.width / 2
        plate.position = CGPoint(x: min(edge, max(-edge, point.x)), y: min(point.y + 55, 260))
        plate.zPosition = 12
        chart.addChild(plate)
        let lift = SKAction.moveBy(x: 0, y: reduceMotion ? 0 : 43, duration: 1.1)
        plate.run(.sequence([lift, .fadeOut(withDuration: 0.25), .removeFromParent()]))
    }

    private func steer(_ touch: UITouch) {
        let p = touch.location(in: chart)
        if abs(p.x) <= 36 && (-69 ... -39).contains(p.y) {
            destination = Beach.dock
        } else {
            destination = Beach.destination(for: CGPoint(x: p.x / 100, y: p.y / 100))
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard steeringTouch == nil, let touch = touches.first else { return }
        steeringTouch = touch
        steer(touch)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = steeringTouch, touches.contains(touch) { steer(touch) }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = steeringTouch, touches.contains(touch) { steeringTouch = nil }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        steeringTouch = nil
        destination = game.boat
    }
}
