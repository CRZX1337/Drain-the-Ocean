import SpriteKit

extension UIColor {
    convenience init(rgb: Int, alpha: CGFloat = 1) {
        self.init(red: CGFloat((rgb >> 16) & 255) / 255,
                  green: CGFloat((rgb >> 8) & 255) / 255,
                  blue: CGFloat(rgb & 255) / 255, alpha: alpha)
    }
}

// Paint at high resolution once, then reuse the textures across the whole chart.
@MainActor
enum SeaArt {
    static let abyss = UIColor(rgb: 0x030e20)
    static let aqua = UIColor(rgb: 0x50ffed)
    static let amber = UIColor(rgb: 0xffd368)

    static func texture(_ width: CGFloat, _ height: CGFloat, draw: (CGContext) -> Void) -> SKTexture {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format)
        return SKTexture(image: renderer.image { canvas in
            let c = canvas.cgContext
            c.translateBy(x: width / 2, y: height / 2)
            c.setLineJoin(.round)
            c.setLineCap(.round)
            draw(c)
        })
    }

    static func polygon(_ c: CGContext, _ points: [(CGFloat, CGFloat)], _ rgb: Int, alpha: CGFloat = 1) {
        c.beginPath()
        for (i, point) in points.enumerated() {
            if i == 0 { c.move(to: CGPoint(x: point.0, y: point.1)) }
            else { c.addLine(to: CGPoint(x: point.0, y: point.1)) }
        }
        c.closePath()
        c.setFillColor(UIColor(rgb: rgb, alpha: alpha).cgColor)
        c.fillPath()
    }

    static func oval(_ c: CGContext, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ rgb: Int, _ alpha: CGFloat = 1) {
        c.setFillColor(UIColor(rgb: rgb, alpha: alpha).cgColor)
        c.fillEllipse(in: CGRect(x: x - w/2, y: y - h/2, width: w, height: h))
    }

    static func line(_ c: CGContext, _ start: CGPoint, _ end: CGPoint, _ width: CGFloat, _ color: UIColor) {
        c.setStrokeColor(color.cgColor)
        c.setLineWidth(width)
        c.move(to: start)
        c.addLine(to: end)
        c.strokePath()
    }

    static let halo = texture(128, 128) { c in
        let colors = [UIColor.white.cgColor, UIColor.white.withAlphaComponent(0.36).cgColor, UIColor.white.withAlphaComponent(0).cgColor]
        if let glow = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 0.44, 1]) {
            c.drawRadialGradient(glow, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: 64, options: [])
        }
    }

    static func glow(_ color: UIColor, size: CGFloat, opacity: CGFloat) -> SKSpriteNode {
        let sprite = SKSpriteNode(texture: halo, color: color, size: CGSize(width: size, height: size))
        sprite.colorBlendFactor = 1
        sprite.blendMode = .add
        sprite.alpha = opacity
        return sprite
    }

    static func hexagon(radius: CGFloat) -> CGPath {
        let path = CGMutablePath()
        for i in 0..<6 {
            let angle = CGFloat(i) * .pi / 3
            let p = CGPoint(x: sin(angle) * radius, y: cos(angle) * radius)
            if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }

    static let water = texture(100, 116) { c in
        let bounds = hexagon(radius: 56.6)
        c.addPath(bounds)
        c.clip()
        c.setFillColor(UIColor(white: 0.80, alpha: 1).cgColor)
        c.fill(CGRect(x: -50, y: -58, width: 100, height: 116))
        polygon(c, [(0,-58),(50,-29),(16,-12),(-50,9),(-50,-29)], 0xffffff, alpha: 0.36)
        polygon(c, [(-50,-29),(-11,-27),(50,18),(50,29),(0,58),(-50,29)], 0x000000, alpha: 0.10)
        polygon(c, [(-50,29),(16,23),(50,-10),(50,29),(0,58)], 0x000000, alpha: 0.13)
        c.addPath(bounds)
        c.setLineWidth(2.2)
        c.setStrokeColor(UIColor.white.cgColor)
        c.strokePath()
    }

    static func glints(_ seed: Int) -> SKTexture {
        func shimmerPoint(_ index: Int) -> CGPoint {
            let rawX = (index * 37 + seed * 13) % 101
            let rawY = (index * index * 7 + seed * 31 + index * 13) % 103
            return CGPoint(x: CGFloat(rawX - 50), y: CGFloat(rawY - 51))
        }
        func shimmerLength(_ index: Int) -> CGFloat {
            return CGFloat((index + seed) % 7 + 2)
        }
        func shimmerColor(_ index: Int) -> UIColor {
            return index % 5 == 0 ? UIColor(rgb: 0x8aefff, alpha: 0.48) : UIColor(rgb: 0x8aefff, alpha: 0.16)
        }
        func shimmerWidth(_ index: Int) -> CGFloat {
            return index % 4 == 0 ? 1.6 : 0.8
        }
        return texture(100, 116) { c in
            c.addPath(hexagon(radius: 55))
            c.clip()
            for index in 0..<28 {
                let start = shimmerPoint(index)
                let length = shimmerLength(index)
                let end = CGPoint(x: start.x + length, y: start.y - length * 0.2)
                line(c, start, end, shimmerWidth(index), shimmerColor(index))
            }
            c.addPath(hexagon(radius: 55.5))
            c.setLineWidth(1.15)
            c.setStrokeColor(UIColor(rgb: 0x52edff, alpha: 0.46).cgColor)
            c.strokePath()
        }
    }

    static func tint(fraction f: Double, depth: CGFloat) -> UIColor {
        let stops: [(Double, CGFloat, CGFloat, CGFloat)] = [
            (0, 0.93, 0.83, 0.60), (0.18, 0.73, 0.69, 0.51),
            (0.38, 0.04, 0.94, 0.82), (0.72, 0.02, 0.58, 0.94),
            (1, 0.028, 0.41 - depth * 0.22, 0.69 - depth * 0.29)
        ]
        for (a, b) in zip(stops, stops.dropFirst()) where f <= b.0 {
            let t = CGFloat((f - a.0) / (b.0 - a.0))
            return UIColor(red: a.1 + (b.1 - a.1) * t, green: a.2 + (b.2 - a.2) * t,
                           blue: a.3 + (b.3 - a.3) * t, alpha: 1)
        }
        return abyss
    }

    static let seabed = texture(100, 116) { c in
        for i in 0..<38 {
            let x = CGFloat(i * 13 % 77 - 38), y = CGFloat(i * 31 % 61 - 30)
            oval(c, x, y, CGFloat(i % 4 + 1), 1.6, 0x775438, 0.4)
        }
        // Broken marble steps and two weathered pillars.
        polygon(c, [(-32,1),(-3,-9),(24,5),(-10,17)], 0x927e65)
        polygon(c, [(-32,-3),(-3,-13),(24,1),(-10,13)], 0xffe8c0)
        for (x, y, h) in [(-19.0, 1.0, 23.0), (-3.0, -4.0, 13.0)] {
            oval(c, x + 4, y, 20, 7, 0x765342, 0.48)
            polygon(c, [(x-5,y),(x-5,y-h),(x+5,y-h),(x+5,y)], 0xd1af88)
            polygon(c, [(x-5,y),(x-5,y-h),(x,y-h),(x,y)], 0xffefc8)
            oval(c, x, y-h, 13, 5, 0xfff8d8)
        }
        c.setShadow(offset: .zero, blur: 9, color: UIColor.cyan.cgColor)
        for (x,y,h) in [(11.0,21.0,20.0),(20.0,16.0,32.0),(29.0,20.0,15.0)] {
            polygon(c, [(x,y),(x-6,y-h*0.6),(x,y-h),(x+6,y-h*0.7)], 0x008a99)
            polygon(c, [(x,y),(x-6,y-h*0.6),(x,y-h)], 0x6afff4)
            polygon(c, [(x-6,y-h*0.6),(x,y-h),(x+6,y-h*0.7)], 0xe5ffff)
        }
    }
}
