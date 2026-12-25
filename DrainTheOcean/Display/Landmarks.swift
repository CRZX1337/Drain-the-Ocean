import SpriteKit

extension SeaArt {
    static let island = texture(132, 132) { c in
        oval(c, 0, 1, 124, 109, 0x16fbe2, 0.12)
        oval(c, 0, 0, 109, 96, 0x0eb1ae, 0.7)
        oval(c, 1, 1, 98, 83, 0x83fff1)
        oval(c, -1, 1, 94, 80, 0xfff3b8)
        oval(c, -3, -1, 88, 75, 0xf8c977)
        oval(c, -6, -5, 78, 61, 0xffe3a2)
        for (x,y) in [(-42.0,5.0),(-29.0,27.0),(-23.0,30.0),(30.0,-21.0),(35.0,-15.0)] {
            oval(c, x, y, 10, 8, 0x496177)
            oval(c, x-1, y-2, 9, 5, 0x939899)
        }
        // A short southeast jetty, ending at the boat's home position.
        c.saveGState()
        c.rotate(by: 0.58)
        for i in 0..<7 {
            let x = CGFloat(21 + i * 5)
            line(c, CGPoint(x: x, y: -8), CGPoint(x: x, y: 8), 5, UIColor(rgb: 0x854933))
            line(c, CGPoint(x: x, y: -8), CGPoint(x: x, y: 6), 3.7, UIColor(rgb: 0xe09552))
        }
        c.restoreGState()
        oval(c, 9, 10, 43, 14, 0x805330, 0.4)
        polygon(c, [(-13,11),(-8,-29),(8,-29),(13,11)], 0xfff9ea)
        polygon(c, [(-11,0),(-10,-12),(10,-12),(11,0)], 0xf05129)
        polygon(c, [(4,11),(2,-29),(8,-29),(13,11)], 0x31435c, alpha: 0.32)
        polygon(c, [(-4,11),(-4,4),(3,4),(3,11)], 0x16385a)
        polygon(c, [(-14,-25),(-14,-30),(14,-30),(14,-25)], 0x192f4b)
        polygon(c, [(-9,-30),(-9,-43),(9,-43),(9,-30)], 0x201f3a)
        c.saveGState()
        c.setShadow(offset: .zero, blur: 13, color: UIColor.yellow.cgColor)
        oval(c, 0,-36,14,12,0xfff490)
        c.restoreGState()
        polygon(c, [(-14,-42),(0,-55),(14,-42)], 0xff6d35)
        line(c, CGPoint(x: 0, y: -55), CGPoint(x: 0, y: -60), 2, amber)
        for (x,y) in [(-26.0,-10.0),(24.0,-9.0),(-21.0,15.0)] {
            c.saveGState()
            c.translateBy(x: x, y: y)
            oval(c, 2, 3, 25, 21, 0x744e30, 0.36)
            for i in 0..<7 {
                c.rotate(by: .pi * 2 / 7)
                polygon(c, [(0,0),(5,-9),(16,-4),(9,-4),(8,-2)], i % 2 == 0 ? 0x039672 : 0x2cd881)
            }
            c.restoreGState()
        }
    }

    static let boat = texture(70, 94) { c in
        c.setShadow(offset: CGSize(width: 1, height: 5), blur: 5, color: UIColor.black.cgColor)
        polygon(c, [(0,-43),(16,-27),(23,-10),(21,33),(13,39),(-13,39),(-21,33),(-23,-10),(-16,-27)], 0x122842)
        c.setShadow(offset: .zero, blur: 0, color: nil)
        polygon(c, [(0,-40),(15,-24),(21,-8),(18,31),(12,35),(-12,35),(-18,31),(-21,-8),(-15,-24)], 0xf5ffff)
        polygon(c, [(0,-32),(15,-11),(14,28),(-14,28),(-15,-11)], 0xf89a36)
        polygon(c, [(-16,-13),(0,-20),(16,-13),(16,10),(-16,10)], 0x114665)
        polygon(c, [(-13,-12),(-2,-16),(-2,-9),(-13,-5)], 0x76e2fa)
        polygon(c, [(13,-12),(2,-16),(2,-9),(13,-5)], 0x76e2fa)
        polygon(c, [(-14,-5),(14,-5),(14,11),(-14,11)], 0xfffbdb)
        polygon(c, [(-10,15),(10,15),(10,24),(-10,24)], 0xb3461c)
        oval(c, 0, 19, 15, 15, 0xe2f7ff)
        oval(c, 0, 19, 11, 11, 0x166699)
        oval(c, 0, 20, 9, 7, 0x36d6ea)
        oval(c, 0, 2, 9, 9, 0xff681c)
        oval(c, -19, -7, 5, 6, 0xff4733)
        oval(c, 19, -7, 5, 6, 0x00f9a3)
    }

    static let city = texture(210, 122) { c in
        c.setShadow(offset: .zero, blur: 8, color: aqua.cgColor)
        for i in 0..<3 {
            let width = CGFloat(184 - 22 * i)
            let height = CGFloat(38 - 7 * i)
            c.setStrokeColor(UIColor(rgb: 0x47ede5, alpha: 0.7).cgColor)
            c.setLineWidth(1.5)
            c.strokeEllipse(in: CGRect(x: -width/2, y: 31-height/2, width: width, height: height))
        }
        for x in stride(from: -72, through: 72, by: 12) {
            let left = CGFloat(x) - 6
            let right = CGFloat(x) + 6
            let top = CGFloat(abs(x) - 38) * 0.72 - (x % 36 == 0 ? 13 : 0)
            polygon(c, [(left,32),(left,top),(left+6,top-16),(right,top),(right,32)], 0x24b6c8)
            polygon(c, [(left,top),(left+6,top-16),(right,top)], 0xffd879)
            polygon(c, [(left+6,32),(left+6,top),(right,top),(right,32)], 0x086594)
            line(c, CGPoint(x: left+3, y: top+3), CGPoint(x: left+3, y: 28), 1.5, amber)
        }
        polygon(c, [(-24,32),(-24,12),(0,-2),(24,12),(24,32)], 0x054367)
        polygon(c, [(-28,13),(0,-6),(28,13)], 0xf8d37a)
        for x in [-18, -6, 6, 18] { line(c, CGPoint(x: x, y: 15), CGPoint(x: x, y: 32), 4, aqua) }
    }
}
