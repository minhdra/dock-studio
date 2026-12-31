import SwiftUI

// Cảnh nhập vai của từng theme, ghép từ các mảnh trong Art và phần chuyển động vẽ sống.

/// Cầu Rồng Đà Nẵng: đường cong thân rồng, dựng theo tỉ lệ ảnh chụp thật. Mặt cầu ở y = 0, đơn vị 0...1000.
enum Dragon {
    static let spine: [(P, Double)] = {
        var o: [(P, Double)] = []
        func arch(_ a: Double, _ b: Double, _ h: Double, _ r: Double) { let n = Int((b - a) / 7); for j in 0...n { let u = Double(j) / Double(n); o.append((pt(a + (b - a) * u, 3 - (h + 3) * 4 * u * (1 - u)), r)) } }
        func dip(_ a: Double, _ b: Double, _ d: Double, _ r: Double) { let n = max(2, Int((b - a) / 9)); for j in 1..<n { let u = Double(j) / Double(n); o.append((pt(a + (b - a) * u, 3 + d * sin(u * .pi)), r)) } }
        for q in [(118.0, -25.0), (130, -25.5), (142, -21), (152, -13), (162, -5)] { o.append((pt(q.0, q.1), 4.6)) }
        dip(166, 235, 7, 4.6); arch(235, 437, 33, 4.6); dip(437, 529, 8, 4.8); arch(529, 760, 48, 5); dip(760, 815, 6, 4.2); arch(815, 918, 20, 3.7); dip(918, 944, 3, 3)
        for q in [(950.0, 0.0, 2.7), (960, -6, 2.3), (970, -11, 1.7), (980, -13.6, 1.1), (990, -14, 0.5)] { o.append((pt(q.0, q.1), q.2)) }
        return o
    }()
    static func normal(_ i: Int) -> P { let t = spine[min(spine.count - 1, i + 1)].0 - spine[max(0, i - 1)].0, m = max(0.01, len(t)); return pt(t.y / m, -t.x / m) }
    static let tubes: [Path] = [-0.84, -0.42, 0, 0.42, 0.84].map { o in smooth(spine.indices.map { spine[$0].0 + normal($0) * (spine[$0].1 * o) }, closed: false) }
    static let body = ribbon(spine.map { ($0.0, $0.1 + 0.7) }, cap: 0.2)
    static let ribs = Path { p in for i in spine.indices { let q = spine[i], n = normal(i); p.move(to: q.0 + n * q.1); p.addLine(to: q.0 - n * q.1) } }
    static let fins = Path { p in for i in 0..<spine.count - 1 { let q = spine[i], e = spine[i + 1], n = normal(i), h = q.1 * 0.95; p.move(to: q.0 + n * q.1); p.addQuadCurve(to: q.0 + n * (q.1 + h) + (e.0 - q.0) * 0.95, control: q.0 + n * (q.1 + h * 0.9)); p.addQuadCurve(to: e.0 + n * e.1, control: e.0 + n * (e.1 + h * 0.3)); p.closeSubpath() } }
    static let cables = Path { p in for q in spine where q.0.y < -7 && q.0.x > 235 && q.0.x < 918 { p.move(to: q.0); p.addLine(to: pt(q.0.x, 0)) } }
}

extension Pen {
    func put(_ key: String, _ f: CGRect, _ x: Double, _ y: Double, _ z: Double = 1, flip: Bool = false, pixel: Double? = nil, alpha: Double = 1, rot: Double = 0, _ p: (Ink) -> Void) {
        guard x + f.width * z * k > 0, x - f.width * z * k < w else { return }
        Art.put(g, key, f, x, y, z * k, flip: flip, pixel: pixel, alpha: alpha, rot: rot, p)
    }
    var small: Bool { w < 480 * k }
    func frac(_ x: Double) -> Double { x - x.rounded(.down) }
    /// Đi qua đi lại hết chiều dài dock. Trả về vị trí, hướng và độ rõ ở hai đầu.
    func stroll(_ sec: Double, _ off: Double, _ m: Double = 30) -> (x: Double, flip: Bool, a: Double) {
        let u = (t / sec + off).truncatingRemainder(dividingBy: 2), back = u >= 1, v = back ? 2 - u : u, a = shape.radius + m * k
        return (a + v * (w - a * 2), back, min(1, min(frac(u), 1 - frac(u)) * sec * 0.9))
    }
    func gait(_ off: Double = 0, _ sp: Double = 1.1) -> (Int, Double) { let f = Int(frac(t * sp + off) * 12); return (f, sin(Double(f) / 12 * 2 * .pi)) }

    // MARK: Đường tàu

    func tau() {
        rim(0x1B4226, 0.7)
        let a = shape.radius * 0.8, base = top - 3 * k, spots: [(Double, Double, Int)] = small ? [(0.62, 0.8, 1)] : [(0.13, 1, 1), (0.34, 0.8, 2), (0.56, 1.05, 3), (0.86, 0.95, 4)]
        for s in spots { put("hill\(s.2)", Art.hillFrame, s.0 * w, base, s.1) { Art.hill($0, s.2) } }
        if !small {
            put("farm", Art.farmFrame, w * 0.24, base, 0.92, Art.farm); put("farm", Art.farmFrame, w * 0.93, base, 0.8, flip: true, Art.farm); put("station", Art.stationFrame, w * 0.685, base, 1, Art.station)
            for (x, h, l) in [(0.05, 34.0, 3.0), (0.062, 26, -2), (0.43, 36, -3), (0.442, 28, 3), (0.78, 33, 2)] { put("palm\(h)", CGRect(x: -20, y: -52, width: 40, height: 54), x * w, base, 0.95) { Art.palm($0, h, l) } }
            put("tree1", CGRect(x: -20, y: -36, width: 40, height: 38), w * 0.615, base, 0.9) { Art.tree($0, 0, 32, 5) }; put("tree2", CGRect(x: -20, y: -36, width: 40, height: 38), w * 0.33, base, 0.75) { Art.tree($0, 0, 32, 9) }
            for (n, x) in [0.40, 0.408, 0.835].enumerated() { put("plant\(n)", CGRect(x: -8, y: -18, width: 20, height: 20), x * w, base + 1, 0.8, flip: n == 1) { Art.planter($0, [0x7A4E9C, 0x3E6E9C, 0xC2474E][n]) } }
            let b = gait(0, 0.35); put("buf\(b.0)", Art.buffaloFrame, w * 0.485 + 30 * k * sin(t * 0.05), base + 1, 0.72, flip: cos(t * 0.05) < 0) { Art.buffalo($0, Double(b.0) / 12 * 2 * .pi, boy: true) }
        }
        // Cột và dây điện
        let n = max(1, Int((w - a * 2) / (230 * k))), gap = (w - a * 2) / Double(n)
        for i in 0..<n { let x = a + Double(i) * gap; for d in [-5.0, 0, 5] { var p = Path(); p.move(to: pt(x + d * k, top - 47 * k)); p.addQuadCurve(to: pt(x + gap + d * k, top - 47 * k), control: pt(x + gap / 2, top - 36 * k)); g.stroke(p, with: c(0x2B2A2E, 0.5), lineWidth: 0.6) } }
        for i in 0...n { put("telepole", CGRect(x: -9, y: -52, width: 18, height: 54), a + Double(i) * gap, top - 2 * k) { i in i.v(i.r(-0.9, -48, 1.8, 48), [0x8A6A4C, 0x4F3A28]); i.v(i.r(-7, -45.4, 14, 1.4), [0x8A6A4C, 0x4F3A28]); i.l(-5, -44, 0, -39, 0x4F3A28, 0.7); i.l(5, -44, 0, -39, 0x4F3A28, 0.7); for x in [-5.0, 0, 5] { i.f(i.r(x - 0.7, -47.4, 1.4, 2, 0.5), 0xDDE6EA) } } }
        // Nền đá và ray
        g.scoped { l in l.clip(to: Path(roundedRect: CGRect(x: a - 6 * k, y: top - 8 * k, width: w - a * 2 + 12 * k, height: 10 * k), cornerRadius: 2 * k)); var x = a - 8 * k; while x < w - a + 8 * k { Art.put(l, "ballast", CGRect(x: 0, y: -8, width: 160, height: 10), x, top, k, Art.ballast); x += 160 * k } }
        guard let u = Pen.trainProgress(t) else { return }
        let z = 0.96, m = min(max(cars, 2), 8), pitch = 73.4 * z * k, full = Double(m) * pitch + 80 * k, head = -10 * k + u * (w + full + 40 * k), y = top - 7 * k + 0.25 * k * sin(t * 17)
        g.scoped { l in l.clip(to: box(a - 5 * k, 0, w - a * 2 + 10 * k, bot))
            glow(head - 2 * k, y - 11 * k, 26 * k, 0xFFF3B0, 0.75, l); l.fill(poly([(head - 5 * k, y - 11 * k), (head + 80 * k, y - 20 * k), (head + 80 * k, y), (head - 5 * k, y - 10 * k)]), with: .linearGradient(Gradient(colors: [Color(hex: 0xFFF3B0, 0.45), Color(hex: 0xFFF3B0, 0)]), startPoint: pt(head, 0), endPoint: pt(head + 80 * k, 0)))
            for j in 0..<9 { let v = frac(t * 0.7 + Double(j) / 9), r = (2 + 7 * v) * k; l.fill(oval(head - 44 * k - v * 60 * k, y - (30 + 13 * v) * k, r * 1.3, r), with: c(0x55585E, 0.32 * (1 - v))) }
            for i in (0..<m).reversed() { let X = head - 78 * z * k - Double(i + 1) * pitch; if X > -pitch && X < w { Art.put(l, "coach\(i % 4)", Art.coachFrame, X, y, z * k) { Art.coach($0, i % 4) } } }
            Art.put(l, "loco", Art.locoFrame, head - 78 * z * k, y, z * k, Art.loco) }
    }

    // MARK: Cầu Rồng

    func caurong() {
        let z = small ? 0.62 * k : min(k * 0.92, w / 1060), X0 = small ? -30 * k : (w - 1000 * z) / 2, dy = top - 11 * z, a = shape.radius * 0.7
        let show = max(0, sin(t * 0.05) - 0.55) / 0.45 // đèn LED lâu lâu đổi màu
        func col(_ u: Double, _ b: Double = 1) -> Color { let h = 0.115 + show * (0.5 + 0.5 * sin(t * 0.5 + u * 5)) * 0.8; return Color(hue: h - h.rounded(.down), saturation: 0.72 + 0.1 * show, brightness: b) }
        func grad(_ b: Double) -> GraphicsContext.Shading { .linearGradient(Gradient(colors: (0...8).map { col(Double($0) / 8, b) }), startPoint: pt(60, 0), endPoint: pt(990, 0)) }
        rim(0x9D8CFF, 0.28)
        if small { put("city2", Art.cityFrame, w * 0.8, top, 0.6) { Art.city($0, 2) } } else {
            put("sontra", Art.sontraFrame, w * 0.13, top + 1, 1.05, Art.sontra); put("city5", Art.cityFrame, w * 0.48, top + 1, 0.62, alpha: 0.75) { Art.city($0, 5) }; put("city2", Art.cityFrame, w * 0.85, top + 1, 1) { Art.city($0, 2) } }
        // Bóng đèn đổ dài trên sông
        inside { l in
            for i in 0..<Int(w / (15 * k)) { let x = (Double(i) + hash(i, 3)) * 15 * k, u = (x - X0) / (1000 * z), on = u > 0.06 && u < 0.99, L = (0.35 + 0.55 * hash(i, 4)) * h * (0.86 + 0.14 * sin(t * 1.3 + Double(i))), q: Color = on && i % 3 != 0 ? col(u) : [Color(hex: 0xFFC24B), Color(hex: 0x6BA8FF), Color(hex: 0xFF5FA2), Color(hex: 0x6BE4F0)][i % 4]
                l.fill(box(x, top, (1.4 + 2.4 * hash(i, 5)) * k, L), with: .linearGradient(Gradient(colors: [q.opacity(on ? 0.62 : 0.4), .clear]), startPoint: pt(0, top), endPoint: pt(0, top + L))) }
            var rip = Path(); for i in 0..<90 { let x = hash(i, 6) * w + 4 * k * sin(t * 0.7 + Double(i)), y = top + hash(i, 7) * h; rip.addRect(CGRect(x: x, y: y, width: (8 + 26 * hash(i, 8)) * k, height: 0.9)) }; l.fill(rip, with: c(0x0B0B22, 0.55)); l.fill(rip.applying(.init(translationX: 0, y: 1.6)), with: c(0xB9C4FF, 0.09)) }
        // Trụ cầu chữ V
        for x in [205.0, 483, 788] { let X = X0 + x * z; if X > a, X < w - a { g.fill(poly([(X - 22 * z, dy + 4 * z), (X - 14 * z, dy + 4 * z), (X, dy + 15 * z), (X + 14 * z, dy + 4 * z), (X + 22 * z, dy + 4 * z), (X + 6 * z, dy + 19 * z), (X - 6 * z, dy + 19 * z)]), with: .linearGradient(Gradient(colors: [Color(hex: 0x8C98D8), Color(hex: 0x3A3F7A)]), startPoint: pt(0, dy), endPoint: pt(0, dy + 19 * z))); glow(X, dy + 9 * z, 26 * z, 0x5A7BFF, 0.55) } }
        var px = Path(), x = a + 30 * z; while x < w - a { let u = (x - X0) / z; if u < 60 || u > 990 { px.addRect(CGRect(x: x, y: dy + 3 * z, width: 3 * z, height: 12 * z)) }; x += 46 * z }; g.fill(px, with: c(0x5A64A8))
        g.scoped { l in l.translateBy(x: X0, y: dy); l.scaleBy(x: z, y: z)
            l.stroke(Dragon.cables, with: c(0xE9EEFF, 0.5), lineWidth: 0.55)
            l.scoped { m in m.opacity = 0.2; m.stroke(Dragon.tubes[2], with: grad(1), style: StrokeStyle(lineWidth: 20, lineCap: .round)) }
            l.fill(Dragon.fins, with: grad(0.98)); l.stroke(Dragon.fins, with: c(0x5A2A08, 0.75), lineWidth: 0.45)
            l.fill(Dragon.body, with: c(0x5A2A08)); for (i, p) in Dragon.tubes.enumerated() { l.stroke(p, with: grad([0.74, 0.86, 0.96, 1, 1][i]), lineWidth: 1.75) }
            l.stroke(Dragon.ribs, with: c(0x5A2A08, 0.55), lineWidth: 0.7); l.stroke(Dragon.tubes[4], with: c(0xFFFFFF, 0.6), lineWidth: 0.5); l.stroke(Dragon.tubes[3], with: c(0xFFFFFF, 0.3), lineWidth: 0.5) }
        // Mặt cầu, lan can, đèn, xe chạy
        let L = a - 6 * k, R = w - a + 6 * k
        g.fill(Path(roundedRect: CGRect(x: L, y: dy, width: R - L, height: 5 * z), cornerRadius: 1.4 * z), with: .linearGradient(Gradient(colors: [Color(hex: 0x7C86C8), Color(hex: 0x2A2C5E)]), startPoint: pt(0, dy), endPoint: pt(0, dy + 5 * z)))
        g.fill(box(L, dy + 3.6 * z, R - L, 1.1 * z), with: c(0x6FA0FF, 0.85))
        for i in 0..<12 { let r = i % 2 == 0, sp = (16 + 16 * hash(i, 1)) * k, X = L + 8 * k + (hash(i, 2) * (R - L) + t * sp).truncatingRemainder(dividingBy: R - L - 16 * k), xx = r ? X : R + L - X
            g.scoped { l in l.translateBy(x: xx, y: dy); l.scaleBy(x: r ? z : -z, y: z); l.fill(SVG.path("M-5.4 -0.6 L-5.4 -2.8 L-3.6 -3.2 L-2.2 -5 L2 -5 L3.6 -3 L5.4 -2.4 L5.4 -0.6 Z"), with: c([0xF2F4F7, 0xE5484D, 0x4FA3E0, 0xF2C94C][i % 4])); l.fill(SVG.path("M-2.6 -3.2 L-1.8 -4.5 L1.7 -4.5 L2.8 -3.2 Z"), with: c(0x1B2440)); for q in [-3.2, 3.2] { l.fill(oval(q, -0.6, 1.1, 1.1), with: c(0x0C0E1C)) }; glow(6.4, -2, 5, 0xFFF3C0, 0.9, l); glow(-5.6, -2.2, 3, 0xFF3A3A, 0.9, l) } }
        var rail = Path(), lamps = Path(); x = L + 4 * z; var i = 0; while x < R { rail.move(to: pt(x, dy)); rail.addLine(to: pt(x, dy - 2.4 * z)); if i % 7 == 3 { lamps.addPath(oval(x, dy - 9 * z, 1.1 * z, 0.9 * z)); rail.move(to: pt(x, dy)); rail.addLine(to: pt(x, dy - 9 * z)) }; x += 5 * z; i += 1 }
        rail.move(to: pt(L, dy - 2.4 * z)); rail.addLine(to: pt(R, dy - 2.4 * z)); g.stroke(rail, with: c(0xB9C4FF, 0.7), lineWidth: 0.6 * z); g.fill(lamps, with: c(0xFFF2C4))
        // Đầu rồng, phun lửa hoặc phun nước
        let hx = X0 + 110 * z, hy = dy - 28 * z; glow(hx, hy, 46 * z, 0xFFB03A, 0.35); Art.put(g, "dragon", Art.dragonFrame, hx, hy, 0.62 * z, Art.dragonHead)
        Puff.warm(); if let b = Breath.at(t) { var p = self; p.g = air ?? g; if b.kind == .fire { p.dragonFire(b, hx - 22 * z, hy + 1.5 * z, z) } else { p.dragonWater(b, hx - 22 * z, hy + 1.5 * z, z) } }
        if !small { let s = stroll(170, 0.3, 60); put("cruise", Art.cruiseFrame, s.x, top + 2.6 * k + 0.6 * k * sin(t * 0.9), 0.82, flip: s.flip, alpha: s.a, rot: 0.01 * sin(t * 0.7), Art.cruise) }
    }

    // MARK: Sài Gòn mưa

    func mua() {
        rim(0x8FB6E8, 0.3)
        inside { l in for i in 0..<Int(w / (34 * k)) { let u = frac(t * 0.7 + hash(i, 4)), n = Int(t * 0.7 + hash(i, 4)), x = hash(i, n) * w, y = top + (0.1 + 0.85 * hash(i, n + 50)) * h; l.stroke(oval(x, y, 9 * k * u, 3 * k * u), with: c(0xDCEBFF, 0.6 * (1 - u)), lineWidth: 1) } }
        let blocks: [(Double, [Int])] = small ? [(0.56, [0, 4, 3])] : [(0.06, [0, 1, 2, 3]), (0.33, [4, 5, 0]), (0.51, [2, 1, 4, 5, 3]), (0.78, [1, 0, 3, 4])]
        var poles: [Double] = [shape.radius + 6 * k]
        for b in blocks { let x0 = b.0 * w; poles.append(x0 - 9 * k); for (j, n) in b.1.enumerated() { put("shop\(n)", Art.shopFrame, x0 + Double(j) * 28.6 * k, top, 0.98) { Art.shop($0, n) } } }
        if !small { poles.append(w - shape.radius - 6 * k)
            for i in 0..<poles.count - 1 { for d in 0..<4 { let y = top - (47 - Double(d) * 1.7) * k; var p = Path(); p.move(to: pt(poles[i], y)); p.addQuadCurve(to: pt(poles[i + 1], y), control: pt((poles[i] + poles[i + 1]) / 2, y + (13 + Double(d) * 2) * k)); g.stroke(p, with: c(0x14161C, 0.75), lineWidth: 0.7) } }
            for x in poles { put("epole", CGRect(x: -10, y: -56, width: 34, height: 58), x, top, 0.95) { i in i.c.saveGState(); Art.poleBody(i); i.c.restoreGState() } }
            for x in [0.215, 0.47, 0.745] { put("lamp", Art.lampFrame, x * w, top, 1, Art.lamp) }; put("cart", Art.cartFrame, w * 0.265, top, 0.92, Art.cart)
            for (n, q) in [(210.0, 0.2), (260, 1.3), (190, 0.75)].enumerated() { let s = stroll(q.0, q.1), f = gait(Double(n) * 0.3, 0.9); put("um\(n)-\(f.0)", Art.umbrellaFrame, s.x, top, 0.86, flip: s.flip, alpha: s.a) { Art.umbrella($0, [0xE5484D, 0x3FA7D6, 0xF2C94C][n], [0xF7F3EE, 0x7E5BB8, 0x2F8F83][n], 1.5 * f.1) } }
            let v = stroll(240, 0.5), f = gait(0.2, 1); put("ven\(f.0)", Art.vendorFrame, v.x, top + 0.5 * k * abs(f.1), 0.86, flip: v.flip, alpha: v.a) { Art.vendor($0, 1.5 * f.1) }
            let y = stroll(95, 1.1); put("cyclo", Art.cycloFrame, y.x + (y.flip ? 20 : -20) * k, top, 0.92, flip: y.flip, alpha: y.a, Art.cyclo) }
        for n in 0..<(small ? 1 : 3) { let q = [(21.0, 0.0), (27, 0.9), (18, 1.4)][n], s = small ? (x: w * 0.24, flip: false, a: 1.0) : stroll(q.0, q.1), d = s.flip ? -1.0 : 1
            g.scoped { l in l.opacity = s.a; l.translateBy(x: s.x, y: top); l.scaleBy(x: d * k * 0.92, y: k * 0.92); l.translateBy(x: -20, y: -0.35 * abs(sin(t * 9 + Double(n))))
                l.fill(poly([(33, -21), (98, -30), (98, 1), (33, -18)]), with: .linearGradient(Gradient(colors: [Color(hex: 0xFFF2B8, 0.62), Color(hex: 0xFFF2B8, 0)]), startPoint: pt(33, 0), endPoint: pt(98, 0)))
                Art.put(l, "bike\(n)", Art.bikeFrame, 0, 0, 1) { Art.bike($0, n) }
                var sp = Path(); for x in [7.5, 33.5] { for j in 0..<6 { let a = Double(j) * .pi / 6 + s.x / (5.4 * k) * d; sp.move(to: pt(x - cos(a) * 4, -5.4 - sin(a) * 4)); sp.addLine(to: pt(x + cos(a) * 4, -5.4 + sin(a) * 4)) } }; l.stroke(sp, with: c(0xDCE4EE, 0.75), lineWidth: 0.3)
                glow(33, -20.6, 9, 0xFFF6CF, 0.9, l); glow(1.6, -11.6, 6, 0xFF3030, 0.85, l)
                for j in 0..<5 { let v = frac(t * 3 + Double(j) / 5); l.fill(oval(2 - 9 * v, -1 - 5 * v * (1 - v) * 3, 0.7, 0.5), with: c(0xDCEBFF, 0.8 * (1 - v))) } } }
        var near = Path(), far = Path(); for i in 0..<Int(w / (8 * k)) { let v = frac(t * (1.7 + hash(i, 1)) + hash(i)), x = (Double(i) + hash(i, 2)) * 8 * k, y = v * (top + h * 0.5), L = (8 + 8 * hash(i, 3)) * k; guard y < top || edge(x) > 0 else { continue }; let d = pt(x - L * 0.18, y + L); if i % 3 == 0 { near.move(to: pt(x, y)); near.addLine(to: d) } else { far.move(to: pt(x, y)); far.addLine(to: d) } }
        g.stroke(far, with: c(0xBCD4F5, 0.32), lineWidth: 0.7); g.stroke(near, with: c(0xDCEBFF, 0.55), style: StrokeStyle(lineWidth: 1.1, lineCap: .round))
        for i in 0..<Int(w / (30 * k)) { let v = frac(t * 2.2 + hash(i, 7)), x = hash(i, Int(t * 2.2 + hash(i, 7))) * w; guard edge(x) > 0.4 else { continue }; for d in [-1.0, 1] { g.fill(oval(x + d * 4 * k * v, top - 6 * k * v * (1.3 - v), 0.8 * k, 0.8 * k), with: c(0xE6F1FF, 0.8 * (1 - v))) } }
    }

    // MARK: Bến sông

    /// Bảng màu núi đá vôi theo giờ.
    static func karstColors(_ h: Double) -> (key: Int, far: [UInt32], near: [UInt32], leaf: [UInt32]) {
        if h < 5.2 || h > 18.7 { return (0, [0x34477A, 0x26325E], [0x2C3C66, 0x141C3A], [0x1E3A4A, 0x27485A, 0x35606A]) }
        if h < 7.4 || h > 16.8 { return (1, [0xC98A92, 0xE5B49A], [0x7C5A72, 0x4A3A5C], [0x5A5560, 0x7A6A62, 0xA88A6A]) }
        return (2, [0x8FB4C4, 0xB9D4DA], [0x8FA6A0, 0x4E6E6A], [0x2F6B4A, 0x43885A, 0x6BAF6F])
    }

    // MARK: Cà phê

    func caphe() {
        rim(0x2A150A, 0.8, 1.4); let x = small ? w * 0.72 : w * 0.64, y = top + 0.5 * k
        func steam(_ d: Double) { var p = Path(); p.move(to: pt(x + d * k, y - 37 * k)); for i in 1...10 { let v = Double(i); p.addLine(to: pt(x + d * k + (1 + v * 0.22) * k * sin(t * 1.6 + v * 0.8 + d), y - (37 + v * 2.5) * k)) }; g.stroke(p, with: .linearGradient(Gradient(colors: [.white.opacity(0.7), .white.opacity(0)]), startPoint: pt(0, y - 37 * k), endPoint: pt(0, y - 62 * k)), style: StrokeStyle(lineWidth: 1.8 * k, lineCap: .round, lineJoin: .round)) }
        steam(-3.6); steam(0.4); steam(4)
        put("phin", Art.phinFrame, x, y, 1, Art.phin); if !small { put("paper", Art.paperFrame, x - 78 * k, y, 1, Art.paper); put("phin", Art.phinFrame, w * 0.12, y, 0.86, flip: true, Art.phin) }
        let d = frac(t * 0.8); g.fill(oval(x, y - (21.4 - 6.4 * d * d) * k, 0.8 * k, 1.3 * k), with: c(0x3B1D0E))
        g.scoped { l in l.translateBy(x: w * (small ? 0.3 : 0.31), y: y); l.scaleBy(x: -0.86 * k, y: 0.86 * k); Critter(kind: .calico, pose: .make(.sleep, .calico), t: t, wag: 0.25, res: 0.86 * k * Critter.unit * 2).draw(l) }
    }

    // MARK: Bể cá

    func beca() {
        let R = CGRect(x: 0, y: top - 28 * k, width: w, height: h + 28 * k), glass = shape.path(in: R)
        g.scoped { l in l.clip(to: glass)
            for i in 0..<(small ? 1 : 6) { let x = small ? w * 0.8 : (Double(i) + 0.2 + 0.6 * hash(i, 77)) * w / 6; Art.put(l, "reef\(i % 3)", Art.reefFrame, x, bot - 4 * k, (0.8 + 0.5 * hash(i, 78)) * k, flip: i % 2 == 1) { Art.reef($0, i % 3 * 7 + 4) } }
            for i in 0..<Int(w / (58 * k)) { let x = (Double(i) + hash(i, 9)) * 58 * k, H = (26 + 42 * hash(i, 8)) * k, C: [(UInt32, UInt32)] = [(0x2F9E6B, 0x8FD98A), (0x5DBB63, 0xC2EE9A), (0x1F7F6B, 0x63C7A4), (0xB8485C, 0xF2A0A0)], q = C[i % 4]
                for j in 0..<3 { let o = Double(j - 1) * 4 * k, L = H * (0.72 + 0.14 * Double(j)); func Q(_ u: Double) -> P { pt(x + o * (1 + u) + 5.5 * k * u * sin(t * 0.9 + Double(i) + Double(j) - u * 2.4), bot - 4 * k - L * u) }
                    if i % 3 == 0 { l.fill(ribbon((0...6).map { let u = Double($0) / 6; return (Q(u), (1.1 + 3.4 * sin(u * 2.7 + 0.2)) * 0.7 * k) }, cap: 0.6), with: c(q.0)); l.stroke(smooth((0...6).map { Q(Double($0) / 6) }, closed: false), with: c(q.1, 0.8), lineWidth: 0.6 * k) }
                    else { l.stroke(smooth((0...5).map { Q(Double($0) / 5) }, closed: false), with: c(q.0), lineWidth: 1 * k); var lf = Path(); for n in 1...7 { let u = Double(n) / 7, a = Q(u), z = (5.4 - 3 * u) * k; for d in [-1.0, 1] { lf.move(to: a); lf.addQuadCurve(to: pt(a.x + d * z, a.y - z * 0.7), control: pt(a.x + d * z * 0.4, a.y - z * 0.95)); lf.addQuadCurve(to: a, control: pt(a.x + d * z * 0.75, a.y + z * 0.1)) } }; l.fill(lf, with: c(n(i) ? q.1 : q.0, 0.95)) } } }
            let tails: [(UInt32, UInt32)] = [(0xF0641E, 0xFFD9A0), (0xF0562A, 0xFFF4E4), (0xF09A24, 0xFFF0C0), (0x232B5C, 0x7FA0F0), (0xB8322A, 0xFFC2A8), (0xC9CDC4, 0xFFFFFF)]
            for i in 0..<9 { let f = Double(i), sp = 0.05 + 0.05 * hash(i, 1), ph = hash(i) * 6.28, n = i % 6
                func X(_ t: Double) -> Double { let b = w * (0.5 + 0.46 * sin(t * sp + ph) * cos(t * sp * 0.37 + f)); return b + (cursor + (f - 4) * 18 * k - b) * 0.55 * pull * (abs(b - cursor) < 420 * k ? 1 : 0.15) }
                let x = X(t), dx = X(t + 0.1) - x + (cursor - x) * 0.002 * pull, y = top - (i % 3 == 2 ? -18 : 13) * k + 7 * k * sin(t * 0.5 + ph), z = k * (0.95 + 0.35 * hash(i, 4)), sw = 3 * sin(t * 6 + ph)
                l.scoped { m in m.translateBy(x: x, y: y); m.scaleBy(x: dx >= 0 ? z : -z, y: z); m.rotate(by: .radians(0.05 * sin(t * 0.8 + ph)))
                    let long = n == 3 ? 1.7 : n == 5 ? 0.8 : 1.15; var tl = Path(); tl.move(to: pt(-9, -1)); tl.addCurve(to: pt(-10 - 11 * long, -8 * long + sw), control1: pt(-13, -3), control2: pt(-14, -9 + sw * 0.6)); tl.addQuadCurve(to: pt(-11 - 6 * long, sw * 0.7), control: pt(-10 - 9 * long, -2 + sw)); tl.addQuadCurve(to: pt(-10 - 11 * long, 8 * long + sw), control: pt(-10 - 9 * long, 3 + sw)); tl.addCurve(to: pt(-9, 1), control1: pt(-14, 9 + sw * 0.6), control2: pt(-13, 3)); tl.closeSubpath()
                    m.fill(tl, with: .linearGradient(Gradient(colors: [Color(hex: tails[n].0), Color(hex: tails[n].1, 0.8)]), startPoint: pt(-9, 0), endPoint: pt(-10 - 11 * long, 0))); var ry = Path(); for q in -3...3 { ry.move(to: pt(-10, 0)); ry.addQuadCurve(to: pt(-9 - 9 * long, Double(q) * 2.1 * long + sw), control: pt(-14, Double(q) * 0.8 + sw * 0.4)) }; m.stroke(ry, with: c(tails[n].0, 0.55), lineWidth: 0.3)
                    Art.put(m, "fish\(n)", Art.fishFrame, 0, 0, 1) { Art.fish($0, n) }
                    m.scoped { q in q.translateBy(x: 3.4, y: 1.6); q.rotate(by: .radians(0.5 + 0.35 * sin(t * 5 + ph))); q.fill(SVG.path("M0 0 C-2 -2.4 -6 -2 -6.6 1 C-5 2.4 -2 2 0 0 Z"), with: c(tails[n].1, 0.85)); q.stroke(SVG.path("M-0.6 0 L-6 0.8 M-0.6 0 L-5.4 -0.8"), with: c(tails[n].0, 0.6), lineWidth: 0.3) } } }
            // Đàn cá neon
            let cx = w * (0.5 + 0.42 * sin(t * 0.06)), dr = cos(t * 0.06) >= 0 ? 1.0 : -1; for i in 0..<14 { let x = cx + (hash(i, 21) - 0.5) * 120 * k + 5 * k * sin(t * 0.9 + Double(i)), y = top + (2 + 20 * (hash(i, 22) - 0.5)) * k + 2 * k * sin(t * 1.3 + Double(i) * 2); l.scoped { m in m.translateBy(x: x, y: y); m.scaleBy(x: dr * k * 0.8, y: k * 0.8); let s = sin(t * 11 + Double(i)); m.fill(SVG.path("M7 0 C4 -2.6 -2 -2.6 -5 -0.3 L-5 0.3 C-2 2.4 4 2.4 7 0 Z"), with: c(0xDDE7E4)); m.fill(poly([(-4.6, 0), (-8.4, -2.4 + s), (-7.4, s * 0.6), (-8.4, 2.4 + s)]), with: c(0xF26A5A, 0.9)); m.stroke(SVG.path("M5.4 -0.7 C2 -1.5 -2 -1.3 -4.4 -0.3"), with: c(0x35D0F2), lineWidth: 1); m.stroke(SVG.path("M1 0.9 C-1 1.2 -3 0.9 -4.6 0.3"), with: c(0xF0453A), lineWidth: 1); m.fill(oval(5, -0.4, 0.6, 0.6), with: c(0x101418)) } }
            for i in 0..<30 { let u = frac(t * (0.10 + 0.08 * hash(i, 1)) + hash(i)), x = hash(i / 5, 3) * w + 4 * k * sin(t * 2 + Double(i)), z = (0.8 + 1.8 * hash(i, 5)) * k * (0.7 + 0.5 * u), y = bot - u * (h + 22 * k); l.stroke(oval(x, y, z, z), with: c(0xFFFFFF, 0.75), lineWidth: 0.7); l.fill(oval(x - z * 0.35, y - z * 0.35, z * 0.25, z * 0.25), with: c(0xFFFFFF, 0.9)) }
            var s = Path(), x = 0.0; while x <= w { let q = pt(x, top - 23 * k + 1.2 * k * sin(x * 0.03 / k + t * 1.4)); if x == 0 { s.move(to: q) } else { s.addLine(to: q) }; x += 6 }
            l.stroke(s, with: c(0xFFFFFF, 0.8), lineWidth: 1.4) }
        g.stroke(shape.inset(by: 1).path(in: R), with: c(0xE9FBFF, 0.75), lineWidth: 2 * k); g.stroke(shape.inset(by: 3 * k).path(in: R), with: c(0xFFFFFF, 0.16), lineWidth: 1)
    }
    private func n(_ i: Int) -> Bool { i % 2 == 0 }

    // MARK: Phố cổ, đồng lúa (điểm ảnh)

    func phoco() {
        let px = 1.2; rim(0x4B3F8A, 1, 2 * k); let ls: [UInt32] = [0xFF5A4A, 0xFFB347, 0xF07FC0, 0x6FD3E8, 0xB6E05A], Ws = [46.0, 38, 50, 42, 40]
        var x = shape.radius * 1.1, i = 0
        while true { let n = (i * 3 + 2) % 5, W = Ws[n] * k; if x + W > w - shape.radius { break }
            put("old\(n)", Art.oldFrame, x, top, pixel: px) { Art.oldHouse($0, n) }; let gap = 21 * k; if x + W + gap + 30 * k > w - shape.radius { break }
            // Dây đèn lồng giữa hai nhà
            let a = pt(x + W + 1 * k, top - 24 * k), b = pt(x + W + gap - 1 * k, top - 24 * k); g.stroke(Path { $0.move(to: a); $0.addQuadCurve(to: b, control: pt(Double(a.x + b.x) / 2, Double(a.y) + 6 * k)) }, with: c(0x2A1C14), lineWidth: 1.2 * k)
            for j in 0..<2 { let u = 0.27 + 0.46 * Double(j), q = (i + j * 2) % 5, X = a.x + (b.x - a.x) * u, Y = a.y + (j == 0 ? 3 : 3.4) * k; glow(X, Y + 7 * k, 17 * k, ls[q], 0.42 + 0.14 * sin(t * 1.5 + Double(i + j))); put("lan\(q)", Art.lanternFrame, X, Y, 0.86, pixel: px, rot: 0.07 * sin(t * 1.1 + Double(i) + Double(j))) { Art.lantern($0, ls[q]) } }
            x += W + gap; i += 1 }
        for n in 0..<(small ? 1 : 5) { let s = stroll(150 + 30 * Double(n), 0.37 * Double(n) + 0.2), f = gait(Double(n) * 0.2, 1); put("folk\(n % 4)-\(f.0)", Art.folkFrame, s.x, top, 0.92, flip: s.flip, pixel: px, alpha: s.a) { Art.folk($0, n % 4, 1.4 * f.1) } }
    }
    func donglua() {
        let px = 1.25; rim(0x3F6B27, 1, 2.2 * k); let a = shape.radius * 1.2, base = top - 1 * k
        for s in small ? [(0.6, 0.7, 2)] : [(0.17, 0.9, 1), (0.5, 0.8, 2), (0.82, 0.95, 3)] { put("phill\(s.2)", Art.hillFrame, s.0 * w, base, s.1, pixel: px) { Art.hill($0, s.2) } }
        if !small { put("farm", Art.farmFrame, w * 0.29, base, 0.9, pixel: px, Art.farm); put("farm", Art.farmFrame, w * 0.71, base, 0.85, flip: true, pixel: px, Art.farm)
            for (n, x) in [0.405, 0.418, 0.60, 0.873].enumerated() { let f = Int(frac(t * 0.12 + Double(n) * 0.3) * 4) == 0; put("pl\(n % 3)", CGRect(x: -8, y: -18, width: 20, height: 20), x * w, base + (f ? 1 : 0) * k, 1, flip: n == 1, pixel: px) { Art.planter($0, [0x7A4E9C, 0x3E6E9C, 0xC2474E][n % 3]) } }
            for x in [0.36, 0.555, 0.91] { put("egret", Art.egretFrame, x * w, base, 0.8, pixel: px) { Art.egret($0) } }
            for n in 0..<2 { let s = stroll(38 + 9 * Double(n), 0.6 * Double(n)), f = Int(frac(t * 1.5 + Double(n) * 0.4) * 8); put("fly\(f)", Art.egretFrame, s.x, top - (30 + 6 * sin(t * 0.4 + Double(n) * 2)) * k, 0.72, flip: s.flip, pixel: px, alpha: s.a) { Art.egret($0, fly: Double(f) / 8 * 2 * .pi) } } }
        let s = small ? (x: w * 0.66, flip: false, a: 1.0) : stroll(130, 0.4), f = gait(0, 0.55); put("buf\(f.0)", Art.buffaloFrame, s.x, base, 1.02, flip: s.flip, pixel: px, alpha: s.a) { Art.buffalo($0, Double(f.0) / 12 * 2 * .pi, boy: true) }
        // Lúa: thân mảnh, bông trĩu
        let q = 1.25 * k, cs: [UInt32] = [0x6E9E38, 0x8DBB45, 0xA9CC52, 0x557F2E]; var blade = [Path(), Path(), Path(), Path()], ear = Path(), x = a - 6 * q, i = 0
        while x < w - a + 6 * q { let H = 3 + Int(hash(i, 1) * 5), sw = (1.4 * sin(t * 1.4 + x * 0.012 / k)).rounded(); for j in 0..<H { let dx = j > H / 2 ? sw * q * (Double(j) / Double(H)) : 0; blade[Int(hash(i, 2) * 3.99)].addRect(CGRect(x: x + (dx / q).rounded() * q, y: top - Double(j + 1) * q + 1, width: q, height: q + 0.3)) }
            if H > 5 { let d = sw >= 0 ? 1.0 : -1; for n in 0..<3 { ear.addRect(CGRect(x: x + (sw + d * Double(n)) * q, y: top - (Double(H) + (n == 1 ? 1 : n == 0 ? 0.6 : 0)) * q, width: q, height: q)) } }; x += q * (hash(i, 3) < 0.6 ? 1 : 2); i += 1 }
        for (j, p) in blade.enumerated() { g.fill(p, with: c(cs[j])) }; g.fill(ear, with: c(0xF0CB4A))
    }

    // MARK: Giáng sinh

    func giangsinh() {
        let base = top - 1.5 * k, P: [(Double, Double, Int)] = small ? [(0.8, 0.86, 1), (0.62, 0.56, 2)] : [(0.05, 0.75, 1), (0.085, 0.52, 2), (0.225, 0.62, 3), (0.345, 0.9, 1), (0.37, 0.55, 2), (0.47, 0.7, 3), (0.555, 0.5, 1), (0.64, 1.02, 2), (0.675, 0.6, 3), (0.77, 0.72, 1), (0.9, 0.86, 3), (0.93, 0.56, 2)]
        func smoke(_ x: Double) { for j in 0..<8 { let v = frac(t * 0.16 + Double(j) / 8), r = (1.6 + 5 * v) * k; g.fill(oval(x + (6 * v + 2 * sin(t * 0.8 + v * 6)) * k, base - (39 + 20 * v) * k, r * 1.1, r), with: c(0xFFFFFF, 0.6 * (1 - v))) } }
        if small { put("snowman", Art.snowmanFrame, w * 0.3, base, 0.9, Art.snowman) } else { for x in [0.285, 0.835] { smoke(x * w + 14 * k); put("cabin", Art.cabinFrame, x * w, base, 0.94, Art.cabin) }; for x in [0.165, 0.42, 0.72] { put("snowman", Art.snowmanFrame, x * w, base, 0.95, rot: 0.02 * sin(t * 0.9 + x * 9), Art.snowman) }; for x in [0.625, 0.36, 0.915] { put("gift", Art.giftFrame, x * w, base, 0.85, Art.gifts) } }
        for p in P { put("pine\(p.2)", Art.pineFrame, p.0 * w, base, p.1) { Art.pine($0, p.2) }; for j in 0..<4 where frac(t * 0.8 + hash(j, p.2)) < 0.4 { glow(p.0 * w + (hash(j, p.2 + 3) - 0.5) * 18 * p.1 * k, base - (10 + 26 * hash(j, p.2 + 5)) * p.1 * k, 4 * k, [0xFFD15C, 0xFF6A5A, 0x6BC4FF][j % 3], 0.8) } }
        // Lớp tuyết đọng trên mép, dây đèn nhấp nháy bên dưới
        let a = shape.radius * 0.35; var p = Path(); p.move(to: pt(a, top + 7 * k)); var x = a
        while x <= w - a { let e = min(1, min(x - a, w - a - x) / (26 * k)); p.addLine(to: pt(x, top + 5 * k * (1 - e) - (3.4 + 1.6 * sin(x * 0.03 / k) + 0.8 * sin(x * 0.083 / k)) * k * e)); x += 4 }
        func under(_ x: Double) -> Double { let e = min(1, min(x - a, w - a - x) / (26 * k)); return top + (5 + 2.6 * pow(max(0, sin(x * 0.055 / k)), 3) + 1.6 * sin(x * 0.12 / k)) * k * e + 6 * k * (1 - e) }
        x = w - a; while x >= a { p.addLine(to: pt(x, under(x))); x -= 3 }
        p.closeSubpath()
        let sp = 25 * k, n = Int((w - a * 2 - 20 * k) / sp), cs: [UInt32] = [0xFF5A4A, 0xFFD15C, 0x5AD07A, 0x5AB4FF, 0xFF8AD0]; var wire = Path(); for i in 0..<n { let X = a + 10 * k + Double(i) * sp; wire.move(to: pt(X, under(X) - 1 * k)); wire.addQuadCurve(to: pt(X + sp, under(X + sp) - 1 * k), control: pt(X + sp / 2, top + 14 * k)) }; g.stroke(wire, with: c(0x1C4A33), lineWidth: 1 * k)
        for i in 0..<n { let X = a + 10 * k + (Double(i) + 0.5) * sp, Y = top + 10.6 * k, on = 0.45 + 0.55 * pow(max(0, sin(t * 1.7 + Double(i % 5) * 1.257)), 2); glow(X, Y + 2 * k, 8 * k, cs[i % 5], 0.75 * on); g.fill(box(X - 0.9 * k, Y - 1.8 * k, 1.8 * k, 1.8 * k), with: c(0x1C4A33)); g.fill(oval(X, Y + 1.9 * k, 1.6 * k, 2.3 * k), with: c(cs[i % 5])); g.fill(oval(X, Y + 1.9 * k, 1.6 * k, 2.3 * k), with: c(0xFFFFFF, 0.55 * on)) }
        g.fill(p, with: .linearGradient(Gradient(colors: [.white, Color(hex: 0xDCE8F2)]), startPoint: pt(0, top - 5 * k), endPoint: pt(0, top + 9 * k)))
        for i in 0..<Int(w / (20 * k)) { let u = frac(t * (0.09 + 0.08 * hash(i, 1)) + hash(i)), xx = hash(i, 2) * w + 8 * k * sin(t * 0.8 + Double(i)), z = (0.8 + 1.6 * hash(i, 3)) * k, y = u * (top - 2 * k), al = min(1, u * 5)
            if z > 1.8 * k { g.scoped { l in l.translateBy(x: xx, y: y); l.rotate(by: .radians(t * 0.5 + Double(i))); l.opacity = al; var f = Path(); for j in 0..<6 { let q = Double(j) * .pi / 3, d = pt(cos(q), sin(q)) * (z * 1.7); f.move(to: .zero); f.addLine(to: d); for s in [-0.6, 0.6] { let m = d * 0.6; f.move(to: m); f.addLine(to: m + pt(cos(q + s), sin(q + s)) * (z * 0.7)) } }; l.stroke(f, with: c(0x7F9AB0, 0.5), lineWidth: 1.5); l.stroke(f, with: c(0xFFFFFF), lineWidth: 0.8) } }
            else { g.fill(oval(xx, y, z, z), with: c(0xFFFFFF, al * 0.95)); g.stroke(oval(xx, y, z, z), with: c(0x8FA6B8, 0.35 * al), lineWidth: 0.5) } }
    }

    // MARK: Tết

    func tet() {
        rim(0xC8241F, 0.55, 1.2); let z = small ? 0.62 : 0.86
        for side in small ? [false] : [false, true] { put("branch", Art.branchFrame, side ? w : 0, top, z, flip: side, rot: (side ? -1 : 1) * 0.005 * sin(t * 0.8), Art.branch) }
        for i in 0..<Int(w / (50 * k)) { let u = frac(t * (0.055 + 0.04 * hash(i, 1)) + hash(i)), x = (hash(i, 2) * w + u * 70 * k + 9 * k * sin(t * 0.9 + Double(i))).truncatingRemainder(dividingBy: w), y = 8 * k + u * (top + h - 12 * k), a = t * 1.1 + Double(i); guard y < top || edge(x) > 0.2 else { continue }
            g.scoped { l in l.opacity = min(1, u * 6) * min(1, (1 - u) * 6); l.translateBy(x: x, y: y); l.rotate(by: .radians(a)); l.scaleBy(x: k * 0.55, y: k * 0.55 * (0.4 + 0.6 * abs(cos(a * 0.8)))); let p = SVG.path("M0 6 C-5 3.4 -6.2 -2 -3 -4.4 C-1.8 -5.2 -0.8 -4.8 0 -3.8 C0.8 -4.8 1.8 -5.2 3 -4.4 C6.2 -2 5 3.4 0 6 Z"); l.fill(p, with: .linearGradient(Gradient(colors: [Color(hex: 0xFFD3DE), Color(hex: 0xEE6E95)]), startPoint: pt(0, -5), endPoint: pt(0, 6))); l.stroke(p, with: c(0xD94A78, 0.5), lineWidth: 0.6) } }
    }

    // MARK: Sa Pa

    func sapa() {
        let run = min(120, w / k / 5)
        @discardableResult func hill(_ s: Double, _ amp: Double, _ y: Double, _ col: [UInt32], _ l: GraphicsContext, taper: Bool = false, lit: UInt32? = nil) -> Path { var p = Path(), r = Path(); p.move(to: pt(0, taper ? top + 1 : bot)); var x = 0.0
            while x <= w { let yy = ridge(s, amp, y, x), q = pt(x, taper ? top + 1 - (top + 1 - yy) * edge(x, run) : yy); p.addLine(to: q); if x == 0 || taper && q.y > top - 0.5 { r.move(to: q) } else { r.addLine(to: q) }; x += 5 }; p.addLine(to: pt(w, taper ? top + 1 : bot)); p.closeSubpath()
            l.fill(p, with: .linearGradient(Gradient(colors: col.map { Color(hex: $0) }), startPoint: pt(0, y - amp), endPoint: pt(0, y + 10 * k))); if let q = lit { l.stroke(r, with: c(q, 0.55), lineWidth: 1 * k) }; return p }
        func mist(_ i: Int, _ y: Double, _ a: Double, _ l: GraphicsContext) { let W = (190 + 120 * hash(i, 2)) * k, sp = (3 + 4 * hash(i, 1)) * k, x = (hash(i) * w + t * sp).truncatingRemainder(dividingBy: w + W * 2) - W
            l.scoped { m in m.translateBy(x: x, y: y); m.scaleBy(x: 1, y: 0.07 + 0.03 * hash(i, 3)); m.fill(oval(0, 0, W, W), with: .radialGradient(Gradient(colors: [.white.opacity(a), .white.opacity(0)]), center: .zero, startRadius: 0, endRadius: W)) } }
        let far = hill(1, 52 * k, top + 6 * k, [0x9FBFC6, 0xCFE0DE], g, taper: true, lit: 0xFFFFFF); hill(1.7, 30 * k, top + 6 * k, [0x6E9C9C, 0x9CBFB6], g, taper: true, lit: 0xE4F2EA)
        g.scoped { l in l.clip(to: far); for i in 0..<3 { mist(i, top - 10 * k, 0.75, l) } }
        let base = top + 0.5 * k
        for (x, z, n) in small ? [(0.7, 0.8, 1)] : [(0.12, 0.8, 1), (0.135, 0.6, 2), (0.335, 0.85, 3), (0.47, 0.65, 1), (0.61, 0.85, 2), (0.78, 0.7, 3), (0.9, 0.85, 1)] { put("fir\(n)", CGRect(x: -14, y: -42, width: 28, height: 44), x * w, base, z) { i in // cây sa mộc
            i.v(i.r(-0.9, -40, 1.8, 41), [0x7A5A3C, 0x4A3322]); for r in 0..<9 { let y = -4 - Double(r) * 4.1, W = 11.6 - Double(r) * 1.15 + 1.4 * hash(r, n); for d in [-1.0, 1] { i.v(ribbon([(pt(0, y - 3), 0.7), (pt(d * W * 0.5, y - 2.4), 1.7), (pt(d * W, y + 0.6), 0.4)]), r % 2 == 0 ? [0x4F8A6A, 0x24503E] : [0x3F7A5E, 0x1E4636]) } } } }
        if small { put("stilt", Art.stiltFrame, w * 0.42, base - 1 * k, 0.8, Art.stilt) } else {
            for (x, f) in [(0.215, false), (0.255, true), (0.555, false), (0.835, true)] { put("stilt", Art.stiltFrame, x * w, base - 2 * k, 0.88, flip: f, Art.stilt); let X = x * w + (f ? 4 : -4) * k; for j in 0..<6 { let v = frac(t * 0.13 + Double(j) / 6), r = (1.4 + 5 * v) * k; g.fill(oval(X + (7 * v + 1.6 * sin(t * 0.7 + v * 6)) * k, base - (28 + 22 * v) * k, r * 1.2, r), with: c(0xFFFFFF, 0.42 * (1 - v))) } }
            for n in 0..<3 { let s = stroll(230 + 30 * Double(n), 0.24 + 0.05 * Double(n)), f = gait(Double(n) * 0.33, 0.9); put("hm\(n % 2)", Art.hmongFrame, s.x + Double(n) * 13 * k, base - 0.8 * k * abs(f.1), 0.9, flip: s.flip, alpha: s.a) { Art.hmong($0, n % 2) } } }
        inside { l in
            hill(1.3, 30 * k, top + 32 * k, [0x7FAAA6, 0x5E8E88], l); for i in 3..<6 { mist(i, top + 20 * k, 0.5, l) }
            // Ruộng bậc thang: từng dải lúa có bờ sáng và mép nước
            let cs: [UInt32] = [0x5A8E5E, 0x8DB95A, 0x6FA45A, 0xB5CC62, 0x5E9658, 0x93BC58, 0x4C8054]
            for j in 0..<7 { let y = top + (44 + 5.4 * Double(j)) * k; hill(2.1, 28 * k, y, [cs[j], cs[j]], l, lit: j % 2 == 0 ? 0xF2F6C4 : 0xCFEAF0) }
            hill(2.9, 14 * k, bot + 1 * k, [0x3A6A58, 0x24483E], l, lit: 0x7FB08A); for i in 6..<9 { mist(i, bot - 13 * k, 0.32, l) }
        }
        rim(0xFFFFFF, 0.2)
    }

    // MARK: Dây tóc

    func daytoc() {
        rim(0xFFB56B, 0.16)
        let flick = 0.86 + 0.07 * sin(t * 3.1) + 0.05 * sin(t * 7.7), span = 150 * k, n = max(1, Int((w - 40 * k) / span)), sp = (w - 40 * k) / Double(n)
        var back = Path(), front = Path(), lead = Path()
        for i in 0..<n { let a = 20 * k + Double(i) * sp, L = 0.3 * sp, r = 3.6 * k; func sag(_ x: Double) -> Double { let u = x / sp; return top - 10 * k + 4 * u * (1 - u) * 8 * k }
            lead.move(to: pt(a, sag(0))); var x = 0.0; while x <= L { lead.addLine(to: pt(a + x, sag(x))); x += 6 * k }; lead.addLine(to: pt(a + L, sag(L))); lead.move(to: pt(a + sp - L, sag(sp - L))); x = sp - L; while x <= sp { lead.addLine(to: pt(a + x, sag(x))); x += 6 * k }; lead.addLine(to: pt(a + sp, sag(sp)))
            // Lò xo thật: nửa vòng trước sáng, nửa vòng sau tối
            let loops = max(0, Int((sp - 2 * L) / (2.7 * k))), st = 12; for j in 0..<loops * st { func q(_ m: Int) -> P { let th = Double(m) / Double(st) * 2 * .pi, x = L + (sp - 2 * L) * Double(m) / Double(loops * st); return pt(a + x + 1.3 * k * cos(th), sag(x) - r * sin(th)) }; let hot = j % st >= st / 4 && j % st < st * 3 / 4; if hot { front.move(to: q(j)); front.addLine(to: q(j + 1)) } else { back.move(to: q(j)); back.addLine(to: q(j + 1)) } } }
        for (lw, al) in [(15.0, 0.09), (8, 0.16)] { g.stroke(lead, with: c(0xFF7A1F, al * flick), lineWidth: lw * k); }
        for i in 0..<n { let x = 20 * k + (Double(i) + 0.5) * sp; g.scoped { l in l.translateBy(x: x, y: top - 2.6 * k); l.scaleBy(x: 1, y: 0.3); glow(0, 0, sp * 0.34, 0xFF7A1F, 0.75 * flick, l) } }
        g.stroke(back, with: c(0xC9541A, flick), lineWidth: 0.9 * k); g.stroke(lead, with: c(0xFFB066, flick), style: StrokeStyle(lineWidth: 1.2 * k, lineCap: .round)); g.stroke(front, with: c(0xFFC98A, flick), style: StrokeStyle(lineWidth: 1.15 * k, lineCap: .round))
        let hot = pt(cursor, top); g.stroke(front, with: .radialGradient(Gradient(colors: [Color(hex: 0xFFFBEE, pull), Color(hex: 0xFFF8E6, 0)]), center: hot, startRadius: 0, endRadius: 150 * k), lineWidth: 1.6 * k); g.stroke(lead, with: .radialGradient(Gradient(colors: [Color(hex: 0xFFFBEE, pull), Color(hex: 0xFFF8E6, 0)]), center: hot, startRadius: 0, endRadius: 150 * k), lineWidth: 1.8 * k)
        inside { l in l.fill(box(0, top, w, 26 * k), with: .linearGradient(Gradient(colors: [Color(hex: 0xFF8A2B, 0.34 * flick), .clear]), startPoint: pt(0, top), endPoint: pt(0, top + 26 * k))) }
        for i in 0...n { put("sứ", CGRect(x: -6, y: -20, width: 12, height: 22), 20 * k + Double(i) * sp, top, Art.insulator) }
    }
    private func put(_ key: String, _ f: CGRect, _ x: Double, _ y: Double, _ p: (Ink) -> Void) { put(key, f, x, y, 1, p) }
}

extension Art {
    static func insulator(_ i: Ink) { i.v(i.r(-1.4, -5, 2.8, 6), [0xC79A5A, 0x6E4A22], across: true); for (y, r) in [(-5.6, 4.2), (-8.4, 3.7), (-11.2, 3.1)] { i.v(oval(0, y, r, 1.7), [0xFFF8E8, 0xB9A684]); i.s(oval(0, y, r, 1.7), 0x7A6646, 0.3) }; i.v(i.r(-1.6, -15, 3.2, 3.4, 1), [0xE8C98A, 0x8A6230], across: true); i.f(oval(-1.4, -6, 0.7, 0.4), 0xFFFFFF) }
    static func poleBody(_ i: Ink) { pole(i) }
}

/// Núi đá vôi phía sau mặt sông.
struct Shore: Seen, Equatable {
    var w: Double; var k: Double; var hour: Double
    static func == (a: Shore, b: Shore) -> Bool { abs(a.w - b.w) < 0.5 && a.k == b.k && Pen.karstColors(a.hour).key == Pen.karstColors(b.hour).key }
    static func spots(_ w: Double, _ k: Double) -> [(Double, Double, Int)] { w < 480 * k ? [(0.68, 0.62, 3)] : [(0.13, 0.95, 3), (0.4, 0.78, 8), (0.63, 0.9, 5), (0.88, 1, 11)] }
    static func draw(_ g: GraphicsContext, _ w: Double, _ y: Double, _ k: Double, _ hour: Double, mirror: Bool) {
        let q = Pen.karstColors(hour); g.scoped { l in l.translateBy(x: 0, y: y); if mirror { l.scaleBy(x: 1, y: -0.62) }
            for s in spots(w, k) { Art.put(l, "karst\(s.2)-\(q.key)", Art.karstFrame, s.0 * w, -1 * k, s.1 * k) { Art.karst($0, s.2, far: q.far, near: q.near, leaf: q.leaf, lit: q.key != 2) } } }
    }
    var seen: some View { Canvas { g, s in Shore.draw(g, w, s.height, k, hour, mirror: false) } }
}
