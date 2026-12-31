import SwiftUI

/// Nền dock của mọi theme trừ Bến sông. Khung vẽ cao hơn dock một đoạn `head` để cảnh có chỗ đứng trên mép.
struct Scene: Seen {
    static let head = 64.0, small = 320.0       // khung xem trước chỉ cần một đoạn nền
    var theme: Theme
    var w: Double; var h: Double; var k: Double
    var x0 = 0.0
    var t = 60.0, cursor = 0.5, pull = 0.0
    var playing = false, cars = 5
    var groups: [ClosedRange<Double>] = []
    var still = false           // chỉ vẽ nền đứng yên, phần động do DockLive vẽ
    static func moves(_ id: ThemeID) -> Bool { ![.kinh, .kinhtrong, .suong, .muc].contains(id) }

    var seen: some View {
        let shape = DockShape(radius: theme.radius * k, pixel: theme.pixel)
        let up = theme.id == .beca ? 28 * k : 0
        ZStack(alignment: .topLeading) {
            Group {
                switch theme.id {
                case .kinh: Color.clear.glass(shape.radius)
                case .kinhtrong: Color.clear.glass(shape.radius, clear: true).overlay(shape.strokeBorder(.white.opacity(0.35), lineWidth: 1))
                case .suong: Color.clear.glass(shape.radius).overlay(shape.fill(LinearGradient(colors: [Color(hex: 0xF7FAFB, 0.86), Color(hex: 0xDCE7EB, 0.78)], startPoint: .top, endPoint: .bottom))).overlay(shape.strokeBorder(.white, lineWidth: 1.2))
                case .muc: shape.fill(Color(hex: 0x0D0E10)).overlay(shape.strokeBorder(.white.opacity(0.09)))
                default:
                    // Hoạ tiết đứng yên theo màn hình, chỉ khuôn dock nở ra nên không phải vẽ lại khi phóng to.
                    let tw = w > Self.small || x0 != 0 ? 3400.0 : Self.small
                    Backdrop.image(theme.id, k, h + up, wide: tw == 3400)
                        .frame(width: tw, height: h + up).scaleEffect(x: max(1, w / tw), anchor: .leading).offset(x: -x0.rounded(.down).clamped(0, max(0, tw - w))).frame(width: w, alignment: .topLeading).clipShape(shape)
                }
            }
            .frame(width: w, height: h + up).offset(y: Self.head * k - up)
            if !still, Self.moves(theme.id) {
                // Khung vẽ rộng hơn cảnh `out` điểm, để lửa và nước của rồng bay ra ngoài mép mà không bị cắt.
                let out = theme.id == .caurong && w > Self.small ? 60.0 : 0
                Canvas { g, _ in g.scoped { l in l.translateBy(x: out, y: out); Pen.framed(l, w, h, k) { Pen(g: $0, w: w, h: h, k: k, t: t, cursor: cursor * w, pull: pull, playing: playing, cars: cars, groups: groups, shape: shape, air: out > 0 ? $1 : nil).draw(theme) } } }
                    .frame(width: w + out * 2, height: h + Self.head * k + out * 2).offset(x: -out, y: -out)
            }
        }
        .frame(width: w, height: h + Self.head * k, alignment: .topLeading)
    }
}

func poly(_ p: [(Double, Double)]) -> Path { var q = Path(); for (i, a) in p.enumerated() { let c = CGPoint(x: a.0, y: a.1); if i == 0 { q.move(to: c) } else { q.addLine(to: c) } }; q.closeSubpath(); return q }
func box(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> Path { Path(CGRect(x: x, y: y, width: w, height: h)) }
func oval(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double) -> Path { Path(ellipseIn: CGRect(x: cx - rx, y: cy - ry, width: rx * 2, height: ry * 2)) }
func hash(_ i: Int, _ s: Int = 0) -> Double { var z = UInt64(bitPattern: Int64(i)) &* 0x9E3779B97F4A7C15 &+ UInt64(bitPattern: Int64(s)) &* 0xD1B54A32D192ED03 &+ 0x2545F491; z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9; z = (z ^ (z >> 27)) &* 0x94D049BB133111EB; z ^= z >> 31; return Double(z >> 12) / Double(UInt64(1) << 52) }

// MARK: - Hoạ tiết tĩnh

struct Backdrop: Seen {
    var id: ThemeID; var k: Double
    private static var cache: [(key: String, img: Image)] = []
    static func purge() { cache = [] }
    /// Vẽ một lần thành ảnh. Nền có hàng nghìn nét (mũi len, vảy sóng), để GPU vẽ lại mỗi khung hình thì cảnh bị chậm.
    @MainActor static func image(_ id: ThemeID, _ k: Double, _ h: Double, wide: Bool = true) -> Image {
        let key = "\(id.rawValue) \((k * 200).rounded()) \((h * 2).rounded()) \(wide)"
        if let c = cache.first(where: { $0.key == key }) { return c.img }
        guard var c = shot(id, k, h, wide ? 3400 : Scene.small) else { return Image(systemName: "square") }
        if !wide { // chép riêng đoạn đầu, không giữ lại ảnh lớn
            let W = Int(Scene.small * 2), x = CGContext(data: nil, width: W, height: c.height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            if let p = c.cropping(to: CGRect(x: 0, y: 0, width: W, height: c.height)), let x { x.draw(p, in: CGRect(x: 0, y: 0, width: W, height: c.height)); c = x.makeImage() ?? c }
        }
        let i = Image(decorative: c, scale: 2); cache.append((key, i)); let big = cache.indices.filter { cache[$0].key.hasSuffix("true") }; if big.count > 2 { cache.remove(at: big[0]) }
        if cache.count > 40 { cache.removeFirst(10) }; return i
    }
    @MainActor static func shot(_ id: ThemeID, _ k: Double, _ h: Double, _ w: Double, tiled: Bool = true) -> CGImage? {
        let full = Backdrop(id: id, k: k).frame(width: 3400, height: h)
        if #available(macOS 13, *), !Machine.old { return Snap(full, 2).cgImage }
        guard tiled else { return Snap(full, 2).cgImage }
        // macOS 12 tô bằng CPU: một nét có hàng nghìn mảnh trải dài cả nền mất vài giây, nên chia nền thành từng đoạn ngắn.
        let step = 100.0
        guard let x = CGContext(data: nil, width: Int(w * 2), height: Int(h * 2), bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        for a in stride(from: 0, to: w, by: step) {
            guard let p = Snap(full.offset(x: -a).frame(width: step, height: h, alignment: .topLeading).clipped(), 2).cgImage else { return nil }
            x.draw(p, in: CGRect(x: a * 2, y: Double(x.height - p.height), width: Double(p.width), height: Double(p.height)))
        }
        return x.makeImage()
    }
    func v(_ c: [UInt32], _ s: CGSize) -> GraphicsContext.Shading { .linearGradient(Gradient(colors: c.map { Color(hex: $0) }), startPoint: .zero, endPoint: CGPoint(x: 0, y: s.height)) }

    /// Vẽ hoạ tiết nền ngay trong khung vẽ động (DockLive), cùng một lần với viền (`rim`) và cảnh, để hai thứ luôn khớp nhau tuyệt đối — không còn vẽ riêng ở lớp tĩnh (DockBack) rồi lệch pha với viền.
    @MainActor static func paint(_ g: inout GraphicsContext, id: ThemeID, k: Double, h: Double, w: Double, x0: Double, top: Double, shape: DockShape) {
        switch id {
        case .kinh, .kinhtrong, .suong, .muc: return     // các bản kính không có hoạ tiết nền, Scene/DockBack tự lo
        default:
            let up = id == .beca ? 28 * k : 0
            let tw = w > Scene.small || x0 != 0 ? 3400.0 : Scene.small
            let img = Backdrop.image(id, k, h + up, wide: tw == 3400)
            let ox = x0.rounded(.down).clamped(0, max(0, tw - w)), s = max(1, w / tw)
            g.scoped { l in
                l.clip(to: shape.path(in: CGRect(x: 0, y: top - up, width: w, height: h + up)))
                l.draw(img, in: CGRect(x: -ox * s, y: top - up, width: tw * s, height: h + up))
            }
        }
    }

    var seen: some View {
        Canvas { g, s in paint(&g, s) }
    }
    // Tách khỏi `seen` vì closure quá dài khiến trình biên dịch không type-check nổi trong thời gian hợp lý.
    private func paint(_ g: inout GraphicsContext, _ s: CGSize) {
        let all = box(0, 0, s.width, s.height), H = s.height; var r = RNG(s: 91)
        switch id {
        case .quang: g.fill(all, with: v([0x1C1A15, 0x100F0C], s))
            case .phienda:
                g.fill(all, with: v([0xDAD6CE, 0xC6C1B7], s))
                for _ in 0..<3600 { let z = 0.5 + r.next() * r.next() * 2.4, a = r.next(); g.fill(oval(r.next() * s.width, r.next() * H, z, z * 0.7), with: .color(a < 0.45 ? Color(hex: 0x4B4742, 0.55) : a < 0.75 ? Color(hex: 0xFFFFFF, 0.7) : Color(hex: 0xA5705A, 0.5))) }
                g.fill(box(0, H - 9 * k, s.width, 9 * k), with: .color(Color(hex: 0x7D776D, 0.62)))
                g.fill(box(0, H - 9.8 * k, s.width, 1), with: .color(.white.opacity(0.7)))
            case .khay:
                g.fill(all, with: v([0x4A3022, 0x2E1D14], s))
                for i in 0..<14 { var p = Path(); let y = (Double(i) + r.next()) * H / 14; p.move(to: CGPoint(x: 0, y: y)); var x = 0.0; while x < s.width { x += 40; p.addLine(to: CGPoint(x: x, y: y + 1.6 * sin(x * 0.006 + Double(i)))) }; g.stroke(p, with: .color(.black.opacity(0.2)), lineWidth: 0.8) }
            case .gachbong: tiles(g, s)
            case .sonmai: g.fill(all, with: v([0xA82A1B, 0x7C1A14, 0x4A0E0D], s)); gold(g, s, &r)
            case .suongmai:
                g.fill(all, with: v([0x3E9158, 0x1D6340, 0x124230], s))
                g.stroke(Path { p in p.move(to: CGPoint(x: 0, y: H * 0.52)); p.addLine(to: CGPoint(x: s.width, y: H * 0.52)) }, with: .color(Color(hex: 0xBFE6A8, 0.5)), lineWidth: 2 * k)
                var x = 0.0; while x < s.width { for d in [-1.0, 1] { var p = Path(); p.move(to: CGPoint(x: x, y: H * 0.52)); p.addQuadCurve(to: CGPoint(x: x + 46 * k, y: H * 0.52 + d * H * 0.6), control: CGPoint(x: x + 30 * k, y: H * 0.52 + d * H * 0.18)); g.stroke(p, with: .color(Color(hex: 0xBFE6A8, 0.26)), lineWidth: 1.1 * k) }; x += 30 * k }
            case .daytoc: g.fill(all, with: v([0x2B1C12, 0x17100B], s))
            case .thanchi:
                g.fill(all, with: .color(Color(hex: 0xF3EFE6)))
                for _ in 0..<900 { let x = r.next() * s.width, y = r.next() * H; g.stroke(Path { p in p.move(to: CGPoint(x: x, y: y)); p.addLine(to: CGPoint(x: x + 3 + r.next() * 5, y: y + r.next() * 2 - 1)) }, with: .color(Color(hex: 0x9A8F7C, 0.22)), lineWidth: 0.6) }
                var x = 0.0; while x < s.width { let y = H * (0.66 + 0.22 * sin(x * 0.011) * cos(x * 0.0037)); g.stroke(Path { p in p.move(to: CGPoint(x: x, y: H)); p.addLine(to: CGPoint(x: x + (H - y) * 0.55, y: y)) }, with: .color(Color(hex: 0x33312E, 0.16 + r.next() * 0.16)), lineWidth: 0.9); x += 3.2 * k }
            case .dan:
                g.fill(all, with: v([0xE9EAEB, 0xC5C7C9, 0xAFB1B4], s))
                for _ in 0..<520 { let y = r.next() * H, x = r.next() * s.width; g.fill(box(x, y, 60 + r.next() * 420, 0.6), with: .color(r.next() < 0.5 ? .white.opacity(0.4) : .black.opacity(0.1))) }
            case .sapa: g.fill(all, with: v([0x8DB2B4, 0x4B757B], s))
            case .beca:
                g.fill(all, with: v([0x6CCAD0, 0x2A93A8, 0x0E5870], s))
                for i in 0..<30 { let x = Double(i) * 118 * k; g.fill(poly([(x, 0), (x + 26 * k, 0), (x - 30 * k, H), (x - 90 * k, H)]), with: .color(.white.opacity(0.055))) }
                var p = Path(); p.move(to: CGPoint(x: 0, y: H)); var x = 0.0; while x <= s.width { p.addLine(to: CGPoint(x: x, y: H - 9 * k - 2.5 * k * sin(x * 0.02))); x += 10 }; p.addLine(to: CGPoint(x: s.width, y: H)); p.closeSubpath()
                g.fill(p, with: .color(Color(hex: 0xE3C893)))
                for _ in 0..<420 { let z = (0.8 + r.next() * 1.8) * k; g.fill(oval(r.next() * s.width, H - r.next() * 8 * k, z * 1.3, z), with: .color([Color(hex: 0xB98F5B), Color(hex: 0xF7E9C8), Color(hex: 0x8C7A6B)][Int(r.next() * 2.99)])) }
            case .tau:
                g.fill(all, with: v([0x6FA354, 0x2F6B39], s))
                var x = -80.0; var i = 0
                while x < s.width { let b = (70 + r.next() * 90) * k, cs: [UInt32] = [0x86B95A, 0x5C9A48, 0xB9C45A, 0x3F8143, 0x9CCB6A], c = cs[i % 5]
                    let q = poly([(x, 0), (x + b, 0), (x + b - 26 * k, H), (x - 26 * k, H)]); g.fill(q, with: .color(Color(hex: c, 0.75)))
                    g.scoped { l in l.clip(to: q); var y = x - 30 * k; while y < x + b { l.stroke(Path { p in p.move(to: CGPoint(x: y + 26 * k, y: 0)); p.addLine(to: CGPoint(x: y, y: H)) }, with: .color(Color(hex: 0x1F4D2A, 0.25)), lineWidth: 1.2 * k); y += 6 * k } }
                    g.stroke(Path { p in p.move(to: CGPoint(x: x + b, y: 0)); p.addLine(to: CGPoint(x: x + b - 26 * k, y: H)) }, with: .color(Color(hex: 0xD9C48A)), lineWidth: 2.2 * k)
                    x += b; i += 1 }
                g.fill(box(0, H * 0.7, s.width, H * 0.3), with: .linearGradient(Gradient(colors: [.clear, Color(hex: 0x123A20, 0.7)]), startPoint: CGPoint(x: 0, y: H * 0.7), endPoint: CGPoint(x: 0, y: H)))
            case .caphe:
                let n = 3; for i in 0..<n { let y = Double(i) * H / 3, c: [UInt32] = [0x8A5631, 0x7A4828, 0x643A20]
                    g.fill(box(0, y, s.width, H / 3), with: .color(Color(hex: c[i])))
                    for j in 0..<5 { var p = Path(); let b = y + (Double(j) + 0.3 + r.next() * 0.5) * H / 15, ph = r.next() * 9; p.move(to: CGPoint(x: 0, y: b)); var x = 0.0; while x < s.width { x += 26; p.addLine(to: CGPoint(x: x, y: b + 1.5 * sin(x * 0.008 + ph) + 0.8 * sin(x * 0.021 + ph))) }; g.stroke(p, with: .color(Color(hex: 0x3A1F10, 0.3)), lineWidth: 0.9) }
                    var x = r.next() * 300; while x < s.width { g.fill(box(x, y, 1.4, H / 3), with: .color(Color(hex: 0x2A150A, 0.7))); for q in [-5.0, 5] { g.fill(oval(x + q * k, y + H / 6, 1.1 * k, 1.1 * k), with: .color(Color(hex: 0x2A150A, 0.6))) }; x += (260 + r.next() * 260) * k }
                    g.fill(box(0, y, s.width, 1.2), with: .color(Color(hex: 0x2A150A, 0.65))); g.fill(box(0, y + 1.2, s.width, 0.8), with: .color(.white.opacity(0.12))) }
            case .caurong: g.fill(all, with: v([0x2B2560, 0x17153C, 0x0B0B22], s))
            case .phoco:
                g.fill(all, with: v([0x2A2358, 0x1A163D], s)); let c = 2.0 * k
                for _ in 0..<520 { let x = (r.next() * s.width / c).rounded(.down) * c, y = (r.next() * H * 0.72 / c).rounded(.down) * c; g.fill(box(x, y, c, c), with: .color([Color(hex: 0xFFE9A8), Color(hex: 0xB7A8F0), Color(hex: 0xFFB7C5)][Int(r.next() * 2.99)].opacity(0.25 + r.next() * 0.6))) }
                var y = H - 14 * k, row = 0; while y < H { var x = row % 2 == 0 ? 0 : -6 * c; while x < s.width { g.fill(box(x, y, 11 * c, 3 * c - 1), with: .color(Color(hex: hash(Int(x), row) < 0.5 ? 0x4A3E78 : 0x3C3266))); x += 12 * c }; y += 3 * c; row += 1 }
            case .donglua:
                let c = 3.0 * k, cs: [UInt32] = [0xCFE07A, 0xB6D35F, 0x9AC24D, 0x7FB043, 0x669C3B]
                var y = 0.0, row = 0
                while y < H { var x = 0.0, col = 0; while x < s.width { let b = Int(y / H * 4.2), d = hash(col / 2, row) < 0.28 ? 1 : 0; g.fill(box(x, y, c + 0.5, c + 0.5), with: .color(Color(hex: cs[min(4, b + d)]))); if (col + row * 3) % 9 == 0 { g.fill(box(x, y, c, c), with: .color(Color(hex: 0x4F8430, 0.55))) }; x += c; col += 1 }; y += c; row += 1 }
            case .giangsinh: knit(g, s)
            case .saigonmua:
                g.fill(all, with: v([0x1E2536, 0x0D111C], s)); let cs: [UInt32] = [0xFF5FA2, 0x4FE3F0, 0xFFC24B, 0x9D8CFF, 0xFF7A59, 0x6BF0A8]
                g.drawLayer { g in g.addFilter(.blur(radius: 4 * k)); for i in 0..<90 { let x = r.next() * s.width, b = (5 + r.next() * 22) * k, c = Color(hex: cs[i % 6]); g.fill(box(x, 0, b, H), with: .linearGradient(Gradient(colors: [c.opacity(0.5), c.opacity(0.12), .clear]), startPoint: .zero, endPoint: CGPoint(x: 0, y: H * (0.6 + r.next() * 0.4)))) } }
                for _ in 0..<700 { g.fill(box(r.next() * s.width, r.next() * H, 4 + r.next() * 18, 1), with: .color(.black.opacity(0.28))) }
            case .tet:
                g.fill(all, with: v([0xFCEFE6, 0xF5D9CB], s)); let q = 15 * k
                var y = 0.0, row = 0; while y < H + q { var x = row % 2 == 0 ? 0 : q; while x < s.width + q { for j in 1...3 { let z = q * Double(j) / 3; g.stroke(Path { p in p.addArc(center: CGPoint(x: x, y: y + q * 0.6), radius: z, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false) }, with: .color(Color(hex: 0xD9A05A, 0.3)), lineWidth: 0.8) }; x += q * 2 }; y += q * 0.62; row += 1 }
        default: more(g, s, &r)
        }
    }

    private func gold(_ g: GraphicsContext, _ s: CGSize, _ r: inout RNG) {
        for _ in 0..<600 { let x = r.next() * s.width, y = r.next() * s.height, z = 0.5 + pow(r.next(), 4) * 4.5, a = r.next() * 3
            g.fill(poly([(x + cos(a) * z, y + sin(a) * z), (x + cos(a + 2) * z, y + sin(a + 2) * z), (x + cos(a + 4.4) * z * 0.7, y + sin(a + 4.4) * z * 0.7)]), with: .color(Color(hex: 0xE8B954, 0.35 + r.next() * 0.55))) }
    }
    /// Gạch bông: bốn viên xoay quanh một bông hoa, có đường chạy viền trên dưới.
    private func tiles(_ g: GraphicsContext, _ s: CGSize) {
        let q = (s.height - 14 * k) / 1.5, top = 5 * k, cream = Color(hex: 0xF1E4C8), teal = Color(hex: 0x1F6466), ochre = Color(hex: 0xDD9E35), brick = Color(hex: 0xB9482E)
        g.fill(box(0, 0, s.width, s.height), with: .color(teal))
        g.scoped { l in
            l.clip(to: box(0, top, s.width, s.height - 14 * k))
            var y = top, row = 0
            while y < s.height { var x = 0.0, col = 0
                while x < s.width {
                    let c = CGPoint(x: x + q / 2, y: y + q / 2)
                    l.fill(box(x, y, q, q), with: .color((row + col) % 2 == 0 ? cream : Color(hex: 0xE4D1AA)))
                    for (dx, dy) in [(0.0, 0.0), (q, 0), (0, q), (q, q)] { l.scoped { m in m.clip(to: box(x, y, q, q)); m.fill(oval(x + dx, y + dy, q * 0.36, q * 0.36), with: .color(teal)); m.fill(oval(x + dx, y + dy, q * 0.25, q * 0.25), with: .color(ochre)); m.fill(oval(x + dx, y + dy, q * 0.11, q * 0.11), with: .color(brick)) } }
                    for i in 0..<8 { let a = Double(i) * .pi / 4, L = i % 2 == 0 ? q * 0.4 : q * 0.27; var p = Path(); let e = CGPoint(x: c.x + cos(a) * L, y: c.y + sin(a) * L); p.move(to: c)
                        p.addQuadCurve(to: e, control: CGPoint(x: c.x + cos(a - 0.5) * L * 0.62, y: c.y + sin(a - 0.5) * L * 0.62)); p.addQuadCurve(to: c, control: CGPoint(x: c.x + cos(a + 0.5) * L * 0.62, y: c.y + sin(a + 0.5) * L * 0.62)); l.fill(p, with: .color(i % 2 == 0 ? brick : teal)) }
                    l.fill(oval(c.x, c.y, q * 0.07, q * 0.07), with: .color(ochre))
                    l.stroke(box(x, y, q, q), with: .color(Color(hex: 0x6E6048, 0.35)), lineWidth: 0.6)
                    x += q; col += 1 }
                y += q; row += 1 }
        }
        g.fill(box(0, top, s.width, 1), with: .color(cream)); g.fill(box(0, s.height - 9.5 * k, s.width, 1), with: .color(cream))
    }
    private func knit(_ g: GraphicsContext, _ s: CGSize) {
        let cw = 6.4 * k, ch = 5 * k, rows = Int(s.height / ch) + 2, cols = Int(s.width / cw) + 2
        let flake = ["....x....", ".x..x..x.", "..x.x.x..", "...xxx...", "xxxxxxxxx", "...xxx...", "..x.x.x..", ".x..x..x.", "....x...."].map { Array($0) }
        var a = Path(), b = Path(), c = Path()
        for y in 0..<rows { for x in 0..<cols {
            let fx = x % 13, fy = y - 2
            let white = y == 0 ? x % 2 == 0 : (fy >= 0 && fy < 9 && fx < 9 && flake[fy][fx] == "x")
            let green = y == 1 || (fx > 9 && fx < 12 && (fy == 3 || fy == 5)) || fx == 11 && fy == 4
            let X = Double(x) * cw, Y = Double(y) * ch - ch * 0.4; var q = Path()
            for d in [0.0, 1] { let x1 = X + d * cw, m = X + cw / 2; q.move(to: CGPoint(x: x1, y: Y)); q.addQuadCurve(to: CGPoint(x: m, y: Y + ch * 1.35), control: CGPoint(x: x1, y: Y + ch * 0.85)); q.addLine(to: CGPoint(x: m, y: Y + ch * 0.5)); q.addQuadCurve(to: CGPoint(x: x1, y: Y), control: CGPoint(x: m + (d - 0.5) * cw * 0.5, y: Y)) }
            if white { a.addPath(q) } else if green { b.addPath(q) } else { c.addPath(q) }
        } }
        g.fill(box(0, 0, s.width, s.height), with: .color(Color(hex: 0x7E1220)))
        g.fill(c, with: .color(Color(hex: 0xB4222F))); g.fill(b, with: .color(Color(hex: 0x2F7D53))); g.fill(a, with: .color(Color(hex: 0xF8EDE0)))
    }
}

// MARK: - Cảnh động

struct Pen {
    var g: GraphicsContext
    let w: Double, h: Double, k: Double, t: Double
    let cursor: Double, pull: Double
    let playing: Bool, cars: Int, groups: [ClosedRange<Double>]
    let shape: DockShape
    var air: GraphicsContext? = nil         // cùng toạ độ nhưng không bị cắt theo mép dock
    /// Cảnh bị cắt theo khung của dock; `air` thì không.
    static func framed(_ g: GraphicsContext, _ w: Double, _ h: Double, _ k: Double, _ f: (GraphicsContext, GraphicsContext) -> Void) { g.scoped { l in l.clip(to: box(0, 0, w, h + Scene.head * k)); f(l, g) } }
    var top: Double { Scene.head * k }
    var bot: Double { top + h }
    var body: Path { shape.path(in: CGRect(x: 0, y: top, width: w, height: h)) }
    func c(_ x: UInt32, _ a: Double = 1) -> GraphicsContext.Shading { .color(Color(hex: x, a)) }
    func line(_ p: [(Double, Double)], _ s: GraphicsContext.Shading, _ lw: Double, _ gg: GraphicsContext? = nil) { var q = Path(); for (i, a) in p.enumerated() { let z = CGPoint(x: a.0, y: a.1); if i == 0 { q.move(to: z) } else { q.addLine(to: z) } }; (gg ?? g).stroke(q, with: s, style: StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round)) }
    func glow(_ x: Double, _ y: Double, _ r: Double, _ col: UInt32, _ a: Double, _ gg: GraphicsContext? = nil) { (gg ?? g).fill(oval(x, y, r, r), with: .radialGradient(Gradient(colors: [Color(hex: col, a), Color(hex: col, 0)]), center: CGPoint(x: x, y: y), startRadius: 0, endRadius: r)) }
    func rim(_ col: UInt32, _ a: Double, _ lw: Double = 1) { g.stroke(shape.inset(by: lw / 2).path(in: CGRect(x: 0, y: top, width: w, height: h)), with: c(col, a), lineWidth: lw) }
    func inside(_ f: (GraphicsContext) -> Void) { g.scoped { l in l.clip(to: body); f(l) } }
    /// 0 ở hai đầu bo góc, 1 ở giữa.
    func edge(_ x: Double, _ m: Double = 40) -> Double { min(1, max(0, min(x, w - x) - shape.radius * 0.6) / (m * k)) }
    func sprite(_ rows: [String], _ x: Double, _ y: Double, _ s: Double, _ pal: [Character: UInt32], flip: Bool = false) {
        for (j, r) in rows.enumerated() { let a = flip ? Array(r.reversed()) : Array(r); for (i, ch) in a.enumerated() { if let q = pal[ch] { g.fill(box(x + Double(i) * s, y + Double(j) * s, s + 0.3, s + 0.3), with: c(q)) } } }
    }

    func draw(_ th: Theme) {
        switch th.id {
        case .quang: quang(); case .phienda: rim(0xFFFFFF, 0.65)
        case .khay: khay(); case .gachbong: rim(0x123F42, 1, 1.5); case .sonmai: sonmai()
        case .suongmai: suongmai(); case .daytoc: daytoc(); case .thanchi: thanchi(); case .dan: dan()
        case .sapa: sapa(); case .beca: beca(); case .tau: tau(); case .caphe: caphe(); case .caurong: caurong()
        case .phoco: phoco(); case .donglua: donglua(); case .giangsinh: giangsinh(); case .saigonmua: mua(); case .tet: tet()
        case .hanoi: hanoi(); case .saigon: saigon(); case .dienbien: dienbien(); case .hue: hue(); case .dalat: dalat()
        case .cyberpunk: cyberpunk(); case .deche: deche(); case .thaonguyen: thaonguyen(); case .khunglong: khunglong(); case .khonggian: khonggian()
        case .laclong: laclong(); case .trongdong: trongdong(); case .giong: giong(); case .aulac: aulac(); case .haibatrung: haibatrung()
        case .bachdang: bachdang(); case .thanglong: thanglong(); case .champa: champa(); case .quangtrung: quangtrung(); case .trieunguyen: trieunguyen()
        default: break
        }
    }

    func quang() {
        let a = 0.35 + 0.65 * pull, R = 190 * k, p = CGPoint(x: cursor, y: top + h * 0.35)
        inside { l in l.fill(box(cursor - R, top, R * 2, h), with: .radialGradient(Gradient(stops: [.init(color: Color(hex: 0xFFE3A6, 0.5 * a), location: 0), .init(color: Color(hex: 0xFFCF7A, 0.16 * a), location: 0.4), .init(color: .clear, location: 1)]), center: p, startRadius: 0, endRadius: R)) }
        rim(0xFFF3D6, 0.12)
        g.stroke(shape.inset(by: 0.75).path(in: CGRect(x: 0, y: top, width: w, height: h)), with: .radialGradient(Gradient(colors: [Color(hex: 0xFFF6DF, a), Color(hex: 0xFFDF9A, 0)]), center: p, startRadius: 0, endRadius: R * 1.3), lineWidth: 1.6)
    }
    func khay() {
        for (i, r) in groups.enumerated() {
            let q = CGRect(x: r.lowerBound - 2 * k, y: top + 6 * k, width: r.upperBound - r.lowerBound + 4 * k, height: h - 12 * k), cs: [UInt32] = [0x9DB89A, 0xEFE0BE, 0xD98355]
            let p = Path(roundedRect: q, cornerRadius: 12 * k, style: .continuous)
            g.fill(p, with: c(cs[i % 3]))
            g.scoped { l in l.clip(to: p); l.stroke(p, with: c(0x1A0E07, 0.55), lineWidth: 4 * k); l.fill(box(q.minX, q.minY, q.width, 5 * k), with: .linearGradient(Gradient(colors: [.black.opacity(0.3), .clear]), startPoint: CGPoint(x: 0, y: q.minY), endPoint: CGPoint(x: 0, y: q.minY + 5 * k))) }
            // Chấm ứng dụng nằm trên nền sáng nên lót một rãnh tối.
            g.fill(Path(roundedRect: CGRect(x: q.minX + 6 * k, y: bot - 11.5 * k, width: q.width - 12 * k, height: 5.5 * k), cornerRadius: 2.7 * k), with: c(0x2E1D14, 0.9))
        }
        rim(0x8A5F42, 0.8, 1.2)
    }
    func sonmai() {
        inside { l in var r = RNG(s: 77)
            for side in [-1.0, 1.0] { for _ in 0..<Int(50) { let u = r.next() * r.next(), x = side < 0 ? u * h * 0.62 : w - u * h * 0.62, y = top + r.next() * h, z = 2 + r.next() * 4; var p: [(Double, Double)] = []
                for i in 0..<5 { let a = Double(i) / 5 * 2 * .pi + r.next() * 0.7, d = z * (0.6 + r.next() * 0.5); p.append((x + cos(a) * d, y + sin(a) * d)) }
                l.fill(poly(p), with: c(0xF3E6CB, 0.35 + 0.5 * (1 - u))) } } }
        rim(0xD9A94E, 0.75)
    }
    func suongmai() {
        inside { l in
            for i in 0..<Int(w / (17 * k)) {
                let x = (Double(i) + hash(i)) * 17 * k, y = top + (0.08 + 0.84 * hash(i, 1)) * h, d = abs(x - cursor) / (90 * k)
                let z = (1.6 + 4.2 * pow(hash(i, 2), 2)) * k * (1 + 0.9 * pull * exp(-d * d))
                l.fill(oval(x, y + z * 0.35, z, z * 0.95), with: c(0x06281A, 0.35))
                l.fill(oval(x, y, z, z * 0.95), with: .linearGradient(Gradient(colors: [Color(hex: 0xE8FFE9, 0.35), Color(hex: 0xE8FFE9, 0.72)]), startPoint: CGPoint(x: x, y: y - z), endPoint: CGPoint(x: x, y: y + z)))
                l.fill(oval(x - z * 0.32, y - z * 0.36, z * 0.26, z * 0.2), with: c(0xFFFFFF, 0.95))
            }
        }
        rim(0xD7F5C6, 0.45)
        for i in 0..<Int(w / (120 * k)) { let x = (Double(i) + 0.25 + 0.5 * hash(i, 5)) * 120 * k, z = (2.4 + 2.2 * hash(i, 6)) * k; guard edge(x) > 0.5 else { continue }
            g.fill(oval(x, top - z * 0.45, z * 1.2, z), with: .linearGradient(Gradient(colors: [Color(hex: 0xF4FFF4, 0.95), Color(hex: 0x8FCFA0, 0.9)]), startPoint: CGPoint(x: x, y: top - z * 1.4), endPoint: CGPoint(x: x, y: top + z * 0.6))) }
    }
    func thanchi() {
        for j in 0..<3 { var p = Path(); let o = Double(j) * 1.1, base = shape.inset(by: 0.8 + o * 0.5).path(in: CGRect(x: 0, y: top, width: w, height: h)); p.addPath(base)
            g.scoped { l in l.translateBy(x: (hash(j, 3) - 0.5) * 1.6, y: (hash(j, 4) - 0.5) * 1.8); l.stroke(p, with: c(0x2E2D2B, 0.6 - Double(j) * 0.14), style: StrokeStyle(lineWidth: 1.1, dash: j == 0 ? [] : [90 + 40 * hash(j), 5 + 9 * hash(j, 1)])) } }
        // Bút chì nằm trên mép.
        let x = w * 0.72, L = 74 * k, y = top - 2.8 * k, z = 2.7 * k
        g.fill(box(x, y - z, L * 0.78, z * 2), with: c(0xE4B23C)); g.fill(box(x, y - z * 0.3, L * 0.78, z * 0.9), with: c(0xC9942A)); g.fill(box(x - 5 * k, y - z, 5 * k, z * 2), with: c(0xB9BCC0)); g.fill(Path(roundedRect: CGRect(x: x - 11 * k, y: y - z, width: 7 * k, height: z * 2), cornerRadius: 1.6 * k), with: c(0xD98080))
        g.fill(poly([(x + L * 0.78, y - z), (x + L * 0.92, y), (x + L * 0.78, y + z)]), with: c(0xEAD2A8)); g.fill(poly([(x + L * 0.87, y - z * 0.36), (x + L * 0.93, y), (x + L * 0.87, y + z * 0.36)]), with: c(0x2A2927))
    }
    func dan() {
        rim(0xFFFFFF, 0.8); let y = top + 2.2 * k, step = 6 * k, n = Int((w - 60 * k) / step)
        g.fill(Path(roundedRect: CGRect(x: 26 * k, y: y - 1 * k, width: w - 52 * k, height: 5 * k), cornerRadius: 2 * k), with: c(0x1A1916))
        for i in 0..<n { let u = Double(i) / Double(n), x = 30 * k + Double(i) * step
            let lv = playing ? 0.5 + 0.5 * sin(t * 5.3 + u * 21) * sin(t * 2.1 - u * 9) * cos(t * 3.7 + u * 5) : 0, on = playing && lv > 0.42 + 0.2 * hash(i)
            g.fill(box(x, y + 0.2 * k, step * 0.62, 2.8 * k), with: on ? c(u > 0.9 || u < 0.1 ? 0xFF5136 : 0xFFB648) : c(0xFFB648, 0.17)) }
        for x in [13 * k, w - 13 * k] { for yy in [top + 10 * k, bot - 10 * k] { g.fill(oval(x, yy, 3.4 * k, 3.4 * k), with: .linearGradient(Gradient(colors: [Color(hex: 0xF7F7F7), Color(hex: 0x8D8F92)]), startPoint: CGPoint(x: x, y: yy - 3 * k), endPoint: CGPoint(x: x, y: yy + 3 * k))); line([(x - 2.2 * k, yy - 1.2 * k), (x + 2.2 * k, yy + 1.2 * k)], c(0x3C3D40), 1 * k) } }
    }

    // MARK: Nhập vai

    func ridge(_ s: Double, _ amp: Double, _ y: Double, _ x: Double) -> Double { y - amp * (0.5 + 0.28 * sin(x / k * 0.011 * s + s * 3) + 0.16 * sin(x / k * 0.027 * s + s * 7) + 0.07 * sin(x / k * 0.071 + s)) }
    static func trainProgress(_ t: Double) -> Double? { let u = t.truncatingRemainder(dividingBy: 46); return u < 20 ? u / 20 : nil }
}
