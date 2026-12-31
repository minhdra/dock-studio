import SwiftUI

extension Art {
    // MARK: Phố cổ (vẽ xong gom thành điểm ảnh)

    static let oldFrame = CGRect(x: -4, y: -56, width: 60, height: 58)
    static func oldHouse(_ i: Ink, _ n: Int) {
        let W = [46.0, 38, 50, 42, 40][n], H = [26.0, 32, 22, 34, 28][n], wall: [UInt32] = [[0xF2C45A, 0xD99A36], [0xE9A94A, 0xC47E2C], [0xF5D27A, 0xDBA848], [0x8FB4A0, 0x5E8A78], [0xE2935A, 0xB8683A]][n]
        i.v(i.r(0, -H, W, H + 1), wall); for j in 0..<9 { i.f(oval(W * hash(j, n), -H * hash(j, n + 9), 2.6, 1.2), 0x7A5A2E, 0.28) }; i.f(i.r(0, -2, W, 3), 0x6E5038)
        // Tầng trệt: cửa bức bàn, mắt cửa
        let mid = W / 2; i.f(i.r(mid - 9, -13, 18, 14), 0x4A2A1A); i.v(i.r(mid - 3, -12, 6, 12), [0xFFE28A, 0xF0A040]); for x in [mid - 8, mid - 5.4, mid + 3.2, mid + 5.8] { i.f(i.r(x, -12, 2.2, 12), 0x8A5230); i.f(i.r(x + 0.4, -10.8, 1.4, 3), 0x5A3018) }; for x in [mid - 6, mid + 6] { i.f(oval(x, -14.4, 1.2, 1.2), 0xC2362F) }
        for x in [3.0, W - 8] where W > 40 { i.f(i.r(x, -11, 5, 6), 0x5A3018); i.f(i.r(x + 0.7, -10.4, 3.6, 4.8), 0xFFD978); i.l(x + 2.5, -10.4, x + 2.5, -5.6, 0x5A3018, 0.7) }
        // Mái ngói âm dương
        func roof(_ y: Double, _ e: Double, _ h: Double) { let p = SVG.path("M\(-e) \(y) C\(e) \(y - 1.4) \(e + 1) \(y - h) \(e + 2) \(y - h) L\(W - e - 2) \(y - h) C\(W - e - 1) \(y - h) \(W - e) \(y - 1.4) \(W + e) \(y) L\(W + e) \(y + 1.4) L\(-e) \(y + 1.4) Z"); i.v(p, [0xB4573C, 0x7A3626]); i.clip(p) { var x = -e; while x < W + e { i.l(x, y - h, x, y + 1, 0x5A2418, 0.8); i.l(x + 1.3, y - h, x + 1.3, y + 1, 0xD98A62, 0.6); x += 2.6 }; i.f(i.r(-e, y + 0.4, W + e * 2, 1.2), 0x4A1E14); for j in 0..<5 { i.f(oval(W * hash(j, n + 30), y - h * hash(j, n + 31), 2, 0.9), 0x6E8A4A, 0.8) } }; i.f(i.r(e, y - h - 1, W - e * 2, 1.7), 0xD9A07A) }
        roof(-15.4, 3, 4.4)
        if H > 24 { let c = Int((W - 8) / 10); for j in 0..<c { let x = 5 + Double(j) * (W - 10) / Double(c); i.f(i.r(x, -H + 3, 6.4, 8), 0x5A3018); i.v(i.r(x + 1.2, -H + 3.8, 4, 6.4), hash(j, n) < 0.75 ? [0xFFF0A8, 0xF7B84A] : [0x4A5A70, 0x2E3A50]); i.f(i.r(x - 1.4, -H + 3, 2, 8), 0x3F7A66); i.f(i.r(x + 5.8, -H + 3, 2, 8), 0x3F7A66) }; i.f(i.r(1, -20.4, W - 2, 0.9), 0x7A4A28); var x = 2.0; while x < W - 1 { i.f(i.r(x, -22.6, 0.8, 2.6), 0x7A4A28); x += 2 } }
        roof(-H, 3, 7)
        // Hoa giấy, đèn lồng treo hiên
        if n % 2 == 0 { for j in 0..<34 { let a = hash(j, n + 50), x = W - 2 - 13 * a * hash(j, n + 51), y = -17 + 9 * hash(j, n + 52) - 6 * (1 - a); i.f(oval(x, y, 1.3, 1.1), [0xE84A9A, 0xF58AC0, 0x4F8A44][j % 3]) } }
    }
    static let lanternFrame = CGRect(x: -6, y: -4, width: 12, height: 20)
    static func lantern(_ i: Ink, _ c: UInt32) { i.l(0, -3, 0, 2, 0x3A2418, 0.6); i.f(i.r(-2, 1.4, 4, 1.4), 0xF2C94C); i.v(oval(0, 6.6, 4.8, 4.4), [c, c]); i.f(oval(0, 6.6, 1.6, 4), 0xFFF2B0, 0.75); i.s(oval(0, 6.6, 3.2, 4.4), 0xFFFFFF, 0.4, 0.4); i.f(i.r(-2, 10.4, 4, 1.4), 0xF2C94C); i.l(0, 11.6, 0, 15.4, 0xE5383B, 1) }
    static let folkFrame = CGRect(x: -9, y: -28, width: 20, height: 30)
    static func folk(_ i: Ink, _ n: Int, _ step: Double) { switch n { case 0: person(i, 0xF7F3EE, 0xF7F3EE, hat: true, step: step, dress: true); case 1: person(i, 0xC2274E, 0xF7F3EE, step: step, dress: true); case 2: person(i, 0x3E6E9C, 0x2C2A33, step: step); default: person(i, 0x7A4E9C, 0x26222B, hat: true, step: step) } }

    // MARK: Hoa đào

    static func bloom(_ i: Ink, _ x: Double, _ y: Double, _ z: Double, _ rot: Double, _ q: Int) {
        i.at(x, y, z / 10, rot: rot) {
            for j in 0..<5 { i.at(0, 0, 1, rot: Double(j) * 1.2566) { let p = SVG.path("M0 0 C-5 -2.6 -6.2 -8 -3 -10.4 C-1.8 -11.2 -0.8 -10.8 0 -9.8 C0.8 -10.8 1.8 -11.2 3 -10.4 C6.2 -8 5 -2.6 0 0 Z"); i.v(p, q % 3 == 0 ? [0xFFE6EC, 0xF58FAE] : [0xFFCDDA, 0xEE6E95]); i.clip(p) { for n in -2...2 { i.l(0, 0, Double(n) * 1.7, -9.4, 0xD94A78, 0.28, 0.5) } }; i.s(p, 0xDB5A84, 0.35, 0.6) } }
            i.f(oval(0, 0, 1.7, 1.7), 0xC2274E); for j in 0..<9 { let a = Double(j) / 9 * 2 * .pi, r = 3.4 + 1 * hash(j, q); i.l(0, 0, cos(a) * r, sin(a) * r, 0xFFF0D0, 0.35); i.f(oval(cos(a) * r, sin(a) * r, 0.65, 0.65), 0xF7C23C) } }
    }
    static let branchFrame = CGRect(x: -12, y: -56, width: 300, height: 90)
    static func branch(_ i: Ink) {
        func wood(_ q: [(P, Double)]) { let p = ribbon(q); i.v(p, [0x8A5A44, 0x43271E]); i.clip(p) { for j in 0..<q.count - 1 { for n in 0..<7 { let m = lerp(q[j].0, q[j + 1].0, Double(n) / 7), w = q[j].1; i.l(m.x, m.y - w, m.x + 1, m.y + w * 0.4, 0x2A1610, 0.4, 0.6); i.l(m.x + 2, m.y - w * 0.7, m.x + 6, m.y - w * 0.8, 0xC79A84, 0.4, 0.5) } } } }
        wood([(pt(-8, 30), 5.4), (pt(6, 6), 4.6), (pt(34, -9), 3.8), (pt(74, -6), 3.1), (pt(118, -8), 2.5), (pt(164, -5), 2), (pt(210, -11), 1.5), (pt(262, -9), 0.8)])
        let twigs: [[(P, Double)]] = [[(pt(26, -8), 2.2), (pt(40, -22), 1.6), (pt(48, -40), 0.7)], [(pt(66, -7), 2), (pt(82, -24), 1.4), (pt(104, -34), 0.6)], [(pt(108, -8), 1.7), (pt(124, -26), 1.2), (pt(138, -46), 0.5)], [(pt(150, -6), 1.5), (pt(172, -20), 1), (pt(192, -38), 0.5)], [(pt(205, -11), 1.2), (pt(222, -24), 0.8), (pt(240, -30), 0.4)], [(pt(40, -20), 1), (pt(58, -28), 0.8), (pt(70, -42), 0.4)], [(pt(124, -24), 0.9), (pt(150, -34), 0.6), (pt(162, -46), 0.3)]]
        for t in twigs { wood(t) }
        func leaf(_ x: Double, _ y: Double, _ a: Double, _ L: Double) { i.at(x, y, L / 8, rot: a) { i.v("M0 0 C2 -2.6 6 -2.4 8 0 C6 1.6 2 1.6 0 0 Z", [0xA8D06A, 0x5E9A40]); i.l(0.4, 0, 7, -0.1, 0xE2F0B8, 0.3) } }
        for (x, y, a) in [(48.0, -40.0, -1.0), (105, -34, -0.3), (138, -46, -1.3), (192, -38, -0.8), (240, -30, -0.4), (262, -9, -0.2), (70, -42, -1), (162, -46, -0.6), (90, -7, 0.6), (180, -8, 0.7)] { leaf(x, y, a, 9); leaf(x, y, a - 0.8, 6.6) }
        let bl: [(Double, Double, Double)] = [(12, 0, 9), (30, -16, 8), (47, -31, 7.4), (56, -12, 7), (70, -36, 7.6), (82, -22, 8.6), (99, -31, 7), (96, -5, 7.4), (118, -18, 7.6), (133, -38, 8.4), (126, -4, 6), (150, -31, 7), (164, -16, 8), (187, -34, 8.2), (158, -43, 5.6), (184, -8, 7), (206, -16, 6.4), (224, -24, 7.6), (236, -9, 7.4), (256, -10, 6), (38, 0, 6)]
        for (j, b) in bl.enumerated() { bloom(i, b.0, b.1, b.2, Double(j) * 0.9, j) }
        for (x, y) in [(40.0, -44.0), (58, -26), (110, -37), (142, -50), (172, -26), (198, -42), (244, -33), (268, -10), (214, -30), (88, -14), (146, -9), (18, -14)] { i.f(oval(x, y + 1.6, 1.3, 1.2), 0x7A2A36); i.v(oval(x, y, 1.9, 2.4), [0xF9A3BC, 0xDB3F70]) }
        for (x, y) in [(76.0, -4.0), (172, -4)] { i.l(x, y - 2.6, x, y + 7, 0xC8241F, 0.5); i.at(x, y + 6.4, 1) { i.v(i.r(-4, 0, 8, 11.6, 0.8), [0xE5382F, 0xA81A18]); i.f("M-4 0 L4 0 L0 4.4 Z", 0xC02620); i.s("M-4 0 L0 4.4 L4 0", 0xF2C94C, 0.4); i.f(oval(0, 5.6, 1.9, 1.9), 0xF7D25A); i.text("福", 0, 5.6, 2.6, 0xB01F1A); i.l(0, 11.6, 0, 15, 0xF2C94C, 0.8) } }
    }

    // MARK: Đà Nẵng về đêm

    static let cityFrame = CGRect(x: -150, y: -58, width: 300, height: 60)
    static func city(_ i: Ink, _ s: Int) {
        for j in 0..<17 { let x = -146 + Double(j) * 17, H = 12 + 18 * hash(j, s) * sin((Double(j) + 1) / 18 * .pi); i.v(i.r(x, -H, 18, H + 1), [0x2C2F66, 0x1D1C48]); for q in 0..<12 where hash(q, j + s) < 0.45 { i.f(i.r(x + 2 + Double(q % 5) * 3, -H + 2 + Double(q / 5) * 4, 1.2, 1.4), 0xFFD98A, 0.6) } }
        let B: [(Double, Double, Double, Int)] = [(-112, 15, 26, 0), (-90, 13, 37, 1), (-66, 17, 30, 2), (-42, 12, 47, 3), (-22, 18, 34, 0), (2, 15, 53, 4), (24, 17, 31, 1), (48, 12, 42, 2), (68, 18, 27, 0), (94, 13, 34, 3), (114, 14, 20, 1)]
        for (n, b) in B.enumerated() { let (x, w, H, k) = b; let p: Path = k == 4 ? SVG.path("M\(x) 1 L\(x) \(-H * 0.9) C\(x + 2) \(-H) \(x + w * 0.5) \(-H * 1.02) \(x + w) \(-H * 0.8) L\(x + w) 1 Z") : k == 3 ? SVG.path("M\(x) 1 L\(x) \(-H + 6) L\(x + w / 2) \(-H) L\(x + w) \(-H + 6) L\(x + w) 1 Z") : i.r(x, -H, w, H + 1)
            i.v(p, [[0x4C5CA8, 0x23265C], [0x5A4A94, 0x2A2358], [0x3C6A94, 0x1E2E5A], [0x6A5490, 0x2E2558], [0x3E86B4, 0x1F3264]][k]); i.clip(p) { let nx = Int(w / 2.5); var y = -H + 4; var r = 0; while y < -1 { for q in 0..<nx { let h = hash(q + r * 17, n + s); if h < 0.62 { i.f(i.r(x + 1.2 + Double(q) * 2.5, y, 1.5, 1.7), h < 0.4 ? 0xFFE3A0 : h < 0.52 ? 0xA8E4FF : 0xFFB37A, 0.95) } }; y += 3; r += 1 }; i.f(i.r(x + w - 2.4, -H, 2.4, H), 0x0A0A24, 0.3); i.l(x + 0.4, -H, x + 0.4, 0, 0x9FB4FF, 0.5, 0.5) }
            if n % 3 == 0 { i.l(x + w / 2, -H, x + w / 2, -H - 5, 0x8A93C8, 0.5); i.glow(x + w / 2, -H - 5, 3, 0xFF4A4A, 0.9) }; if n % 4 == 1 { i.f(i.r(x + 2, -H - 2.4, w - 4, 2.4), 0xFF5FA2); i.glow(x + w / 2, -H, 9, 0xFF5FA2, 0.4) } }
        // Vòng quay
        i.at(132, -13, 1) { i.s("M0 0 L-6 14 M0 0 L6 14", 0x8A93C8, 0.8); i.s(oval(0, 0, 11, 11), 0x6BE4F0, 0.8); i.s(oval(0, 0, 8.6, 8.6), 0xFF7ABF, 0.4); for q in 0..<14 { let a = Double(q) / 14 * 2 * .pi; i.l(0, 0, cos(a) * 11, sin(a) * 11, 0xB9A8FF, 0.3); i.f(oval(cos(a) * 11, sin(a) * 11, 1.2, 1.2), [0xFFC24B, 0xFF5FA2, 0x6BF0A8][q % 3]) } }
        for j in 0..<40 { bush(i, -146 + Double(j) * 7.4, 1, 2.4, j, [0x14304A, 0x1E4A54, 0x3A7A64]) }
    }
    static let sontraFrame = CGRect(x: -150, y: -46, width: 300, height: 48)
    static func sontra(_ i: Ink) { // bán đảo Sơn Trà và tượng Phật
        let p = smooth([pt(-150, 2), pt(-120, -8), pt(-84, -19), pt(-52, -24), pt(-18, -36), pt(14, -31), pt(44, -33), pt(78, -20), pt(112, -13), pt(150, 2)]); i.v(p, [0x3B4A86, 0x1A2250]); i.clip(p) { for j in 0..<340 { let x = -150 + 300 * hash(j, 1), y = -36 * hash(j, 2); i.f(oval(x, y, 2.4, 1.3), j % 2 == 0 ? 0x4C609C : 0x141B42, 0.5) }; for j in 0..<16 { let u = Double(j) / 16; i.f(oval(-110 + 220 * u, -7 - 9 * sin(u * 5), 0.6, 0.6), 0xFFE3A0) } }
        i.at(60, -24, 0.62) { i.glow(0, -9, 18, 0xCFE4FF, 0.55); i.v("M-3 0 C-4 -8 -3 -14 0 -15 C3 -14 4 -8 3 0 Z", [0xFFFFFF, 0xB9C9E8]); i.f(oval(0, -16.6, 1.8, 2.2), 0xFFFFFF); i.f("M-2.6 -14 C-2.8 -20.6 2.8 -20.6 2.6 -14 L1.6 -15 C1.6 -19 -1.6 -19 -1.6 -15 Z", 0xE2ECFA); i.f(i.r(-4, 0, 8, 2.4, 0.6), 0xB9C9E8) }
    }
    static let cruiseFrame = CGRect(x: -34, y: -24, width: 68, height: 30)
    static func cruise(_ i: Ink) { // tàu du lịch hai tầng, đèn viền
        i.v("M-31 -5 L32 -5 C31 0 28 4 23 4 L-25 4 C-29 3 -31 0 -31 -5 Z", [0xF7F9FC, 0x8E9BC4]); i.f("M-31 -3.4 L31.8 -3.4 L31.4 -2 L-30.8 -2 Z", 0xE5383B)
        i.v(i.r(-26, -12, 46, 7.4, 0.8), [0xEEF2FA, 0xB4BEDC]); i.v(i.r(-21, -18.4, 33, 6.6, 0.8), [0xEEF2FA, 0xB4BEDC]); for j in 0..<10 { i.v(i.r(-24 + Double(j) * 4.3, -10.6, 3.2, 3.8, 0.4), [0xFFF2B8, 0xFFB84A]); if hash(j, 3) < 0.6 { i.f(oval(-22.4 + Double(j) * 4.3, -8.4, 0.8, 0.9), 0x4A2A3A); i.f(i.r(-23.4 + Double(j) * 4.3, -7.8, 2, 1), 0x4A2A3A) } }; for j in 0..<7 { i.v(i.r(-19 + Double(j) * 4.3, -17.2, 3.2, 3.4, 0.4), [0xFFF2B8, 0xFFB84A]) }
        i.f(i.r(-23, -20, 38, 1.7, 0.8), 0xF24A7A); i.v("M20 -12 L26 -8 L26 -5 L20 -5 Z", [0xCFE4FF, 0x5A78B0]); for j in 0..<16 { i.f(oval(-22 + Double(j) * 2.4, -20.8, 0.7, 0.7), [0xFFD84A, 0x6BF0A8, 0xFF7ABF, 0x6BE4F0][j % 4]) }; i.l(-15, -20, -15, -24, 0xB4BEDC, 0.5); i.f("M-15 -24 L-10.6 -22.8 L-15 -21.6 Z", 0xE5383B)
    }
    /// Đầu rồng quay sang trái, cổ nối ở (14, 6).
    static let dragonFrame = CGRect(x: -52, y: -38, width: 104, height: 64)
    static func dragonHead(_ i: Ink) {
        let G: [UInt32] = [0xFFF0A8, 0xFFC63E, 0xE88A1C], D: UInt32 = 0x7A3A0C
        // Bờm lửa cuộn ra sau, nhiều lớp
        for (j, q) in [("M8 -10 C18 -20 30 -22 46 -34 C42 -22 36 -14 24 -8 Z"), ("M10 -4 C22 -12 34 -12 50 -20 C44 -8 34 -2 22 0 Z"), ("M10 3 C22 -3 34 -1 48 -6 C42 5 30 9 18 8 Z"), ("M8 9 C18 6 28 9 40 8 C32 17 20 18 12 15 Z"), ("M4 -14 C10 -24 18 -28 28 -37 C27 -26 22 -18 14 -11 Z")].enumerated() { i.v(q, j % 2 == 0 ? [0xFFD860, 0xE8791A] : [0xFFB83A, 0xC95A14]); i.s(q, D, 0.7); i.s(["M12 -11 C22 -17 32 -21 41 -29", "M14 -4 C26 -9 36 -11 45 -16", "M14 4 C24 1 34 2 43 -2", "M12 11 C20 10 28 12 35 11", "M8 -15 C13 -22 19 -26 25 -33"][j], 0xFFF6C8, 0.7, 0.9) }
        // Hàm dưới
        i.v("M12 6 C2 14 -14 17 -29 12.6 C-34 11 -36.6 7 -35 3.6 L-30 5.4 C-20 8.4 -8 6.4 2 0 Z", [G[1], G[2]]); i.s("M12 6 C2 14 -14 17 -29 12.6 C-34 11 -36.6 7 -35 3.6 L-30 5.4 C-20 8.4 -8 6.4 2 0 Z", D, 0.8)
        i.f("M-31 5 C-20 8.6 -8 6.6 3 0 L4 -4 C-6 -3 -20 -2.6 -34 -4 Z", 0x9A1E16); i.v("M-27 3.6 C-18 0.6 -8 1.6 0 -0.6 C-6 5.6 -18 7.6 -27 3.6 Z", [0xFF7A5A, 0xC9302A]); i.s("M-31 13 C-33 17 -32 20 -29 22 M-26 14 C-27 18 -25 21 -22 22 M-20 15 C-20 19 -18 21 -15 21", 0xFFC63E, 1.3)
        // Đầu trên, mũi hếch
        let u = SVG.path("M14 2 C6 -4 -6 -4 -18 -4 C-28 -4 -36 -4.6 -42 -7 C-47 -9.4 -48.6 -15 -45 -18.6 C-42 -21.4 -37.6 -20.6 -35.6 -17.8 C-30 -18.4 -24 -21 -18 -24.6 C-8 -29 8 -24 14 -12 C17 -6 17 -1 14 2 Z"); i.v(u, G)
        i.clip(u) { for r in 0..<5 { for q in 0..<5 { let x = 12 - Double(q) * 4.2 - Double(r % 2) * 2, y = -20 + Double(r) * 4.4; if x > -6 { i.f(oval(x, y, 2.4, 2.2), 0xE88A1C, 0.55); i.s(oval(x, y, 2.4, 2.2), D, 0.35, 0.8); i.f(oval(x - 0.6, y - 0.7, 0.8, 0.6), 0xFFF6C8, 0.9) } } }; i.s("M-34 -16 C-26 -14.6 -18 -16 -12 -19", D, 0.7, 0.6); i.s("M-38 -8.4 C-28 -6 -14 -7 -4 -7.4", 0xFFF6C8, 0.9, 0.8) }
        i.s(u, D, 0.9)
        for j in 0..<8 { let x = -39 + Double(j) * 4.4; i.f("M\(x) -5.6 L\(x + 3.4) -5 L\(x + 1.6) \(j == 1 ? 3 : -0.4) Z", 0xFFFDF0); i.s("M\(x) -5.6 L\(x + 1.6) \(j == 1 ? 3 : -0.4) L\(x + 3.4) -5", D, 0.35) }; for j in 0..<6 { let x = -31 + Double(j) * 4.6; i.f("M\(x) 6 L\(x + 3) 6.8 L\(x + 1.4) 2 Z", 0xFFFDF0); i.s("M\(x) 6 L\(x + 1.4) 2 L\(x + 3) 6.8", D, 0.35) }
        i.f(oval(-42.4, -14.6, 1.9, 1.5), 0x5A2408); i.s("M-46 -17 C-45 -23 -39 -24 -37 -20", 0xFFE68A, 1.6); i.s("M-46 -17 C-45 -23 -39 -24 -37 -20", D, 0.35)
        // Râu dài uốn
        for q in ["M-43 -10 C-52 -8 -51 2 -45 3 C-42 3.4 -41 0 -43.4 -0.6", "M-39 -9 C-45 -2 -43 7 -38 9"] { i.s(q, D, 1.9); i.s(q, 0xFFD860, 1.2) }
        // Mắt hình trái tim, lông mày lửa
        i.at(-15, -14, 1.05) { i.f("M0 6 C-8 1.4 -7.4 -6 -3.4 -6 C-1.4 -6 0 -4.4 0 -3 C0 -4.4 1.4 -6 3.4 -6 C7.4 -6 8 1.4 0 6 Z", 0xFFFFFF); i.s("M0 6 C-8 1.4 -7.4 -6 -3.4 -6 C-1.4 -6 0 -4.4 0 -3 C0 -4.4 1.4 -6 3.4 -6 C7.4 -6 8 1.4 0 6 Z", 0xC9302A, 1); i.f(oval(-1, -0.8, 2.2, 2.5), 0x14100E); i.f(oval(-1.8, -1.8, 0.8, 0.8), 0xFFFFFF) }
        i.v("M-24 -20 C-18 -30 -8 -30 0 -36 C-1 -27 -6 -22 -14 -21 Z", [0xFFF0A8, 0xE8791A]); i.s("M-24 -20 C-18 -30 -8 -30 0 -36 C-1 -27 -6 -22 -14 -21 Z", D, 0.6)
        i.v("M2 -24 C6 -32 14 -33 20 -30 C16 -29 11 -26 9 -19 Z", [0xFFF9DC, 0xD9A05A]); i.s("M2 -24 C6 -32 14 -33 20 -30 C16 -29 11 -26 9 -19 Z", D, 0.6); i.s(oval(6, -4, 5, 5.4), D, 0.6); i.v(oval(6, -4, 4.4, 4.8), [0xFFE68A, 0xE8791A]); i.s("M6 -4 C8 -7 3 -8 3 -4 C3 0 9 1 9.4 -3.6", D, 0.7)
    }
}

/// Bảng hình thử của các mảnh cảnh.
enum ArtSheet {
    /// Mảnh của mười theme thêm sau.
    static let more: [(CGRect, Double?, (Ink) -> Void)] = [
        (Art.turtleFrame, nil, Art.turtleTower), (Art.huc, nil, Art.theHuc), (Art.khue, nil, Art.khueVan), (Art.cotco, nil, Art.flagTower), (Art.flowerFrame, nil, { Art.flowerBike($0, 1.2) }), (Art.l81Frame, nil, Art.landmark), (Art.bitFrame, nil, Art.bitexco), (Art.benFrame, nil, Art.benThanh), (Art.ducFrame, nil, Art.notreDame), (Art.metroFrame, nil, { Art.metro($0, head: true) }),
        (Art.victory, nil, Art.monument), (Art.thoFrame, nil, { Art.tho($0, 0, 1.2) }), (Art.gunFrame, nil, Art.gun), (Art.ngoFrame, nil, Art.ngoMon), (Art.thienFrame, nil, Art.thienMu), (Art.spanFrame, nil, Art.truongTien), (Art.rongFrame, nil, Art.dragonBoat), (Art.hoadang, nil, { Art.lotus($0, 0xFF8AB4) }),
        (Art.gaFrame, nil, Art.gaDaLat), (Art.conga, nil, Art.rooster), (Art.thong, nil, { Art.pineTall($0, 50, 3) }), (Art.villaFrame, nil, { Art.villa($0, 0) }), (Art.villaFrame, nil, { Art.villa($0, 1) }), (Art.steamFrame, nil, Art.steam), (Art.woodFrame, nil, { Art.woodCar($0, 0) }),
        (Art.megaFrame, nil, { Art.mega($0, 0) }), (Art.megaFrame, nil, { Art.mega($0, 1) }), (Art.megaFrame, nil, { Art.mega($0, 2) }), (Art.stallFrame, nil, Art.stall), (Art.motoFrame, nil, { Art.moto($0, 0xFCEE0A) }), (Art.avFrame, nil, { Art.flyer($0, 0x00F0FF) }), (Art.punkFrame, nil, { Art.punk($0, 0, 1) }), (Art.punkFrame, nil, { Art.punk($0, 1, 1) }),
        (Art.hallFrame, nil, { Art.townHall($0, 0x2F6FC4) }), (Art.castleFrame, nil, Art.keep), (Art.mineFrame, nil, { Art.mine($0, gold: true) }), (Art.workerFrame, nil, { Art.worker($0, -0.8, 0x2F6FC4) }), (Art.catFrame, nil, Art.catapult), (Art.knightFrame, nil, { Art.knight($0, 0x2F6FC4) }), (Art.warFrame, nil, { Art.warElephant($0, 0xC8322A) }),
        (Art.acaciaFrame, nil, { Art.acacia($0, 1) }), (Art.baobabFrame, nil, Art.baobab), (Art.triFrame, nil, Art.triceratops), (Art.pteroFrame, nil, { Art.ptero($0, 1.2) }), (Art.cycadFrame, nil, { Art.cycad($0, 26, 1) }), (Art.nestFrame, nil, Art.nest), (Art.volcanoFrame, nil, Art.volcano), (Art.astroFrame, nil, { Art.astronaut($0, 0, flag: true) }), (Art.landerFrame, nil, Art.lander), (Art.domeFrame, nil, Art.dome), (Art.roverFrame, nil, Art.rover), (Art.worldFrame, nil, { Art.world($0, 0) }), (Art.worldFrame, nil, { Art.world($0, 1) }),
    ]
    /// Mảnh của nhóm Lịch sử Việt Nam.
    static let history: [(CGRect, Double?, (Ink) -> Void)] = [
        (Art.lacFrame, nil, { Art.lac($0, 0.9, 0xF6CE7A, 0x5A4420) }), (Art.lacFrame, nil, { Art.lac($0, -0.6, 0xF6CE7A, 0x5A4420) }), (Art.drumFrame, nil, Art.drum), (Art.sanFrame, nil, { Art.san($0, 0) }), (Art.pirogueFrame, nil, { Art.pirogue($0, 0.6) }), (Art.faceFrame, nil, Art.drumFace),
        (Art.eggFrame, nil, Art.eggs), (Art.auFrame, nil, Art.auCo), (Art.longFrame, nil, Art.longQuan), (Art.kidFrame, nil, { Art.kid($0, 0, 1) }), (Art.kidFrame, nil, { Art.kid($0, 1, -1) }), (Art.lyHead, nil, { Art.dragonLy($0, [0xFFF2B0, 0xFFC53A, 0xD8841A], [0xF0603A, 0xFFB04A], 0x8A4210) }), (Art.lyHead, nil, { Art.dragonLy($0, [0x9AF0DC, 0x2AA6A8, 0x0E5E7E], [0xFFD25A, 0xF08A3A], 0x0A3A4E) }),
        (Art.giongFrame, nil, Art.giong), (Art.treFrame, nil, { Art.tre($0, 54, 5, true) }), (Art.potFrame, nil, Art.pot), (Art.loaFrame, nil, Art.coLoa), (Art.noFrame, nil, { Art.no($0, true) }), (Art.warDrum, nil, Art.trong),
        (Art.voiFrame, nil, { Art.voi($0, 0xC8282A, 0xFFD05A) { i in i.at(-3, -4, 0.94) { i.arm(.parasol, -1.6, 0) }; Art.seat(i, 0xFFC93A, 0xE09A1E, .vanh, .sword, skin: 0xF0C49E, belt: 0xB3261E) } }), (Art.lauFrame, nil, { Art.lau($0, true) }), (Art.nheFrame, nil, { Art.nhe($0, 0.5) }), (Art.cocFrame, nil, { Art.coc($0, 1) }),
        (Art.motCot, nil, Art.lienHoa), (Art.baoThien, nil, Art.thapBao), (Art.dienFrame, nil, Art.dienLy), (Art.chamFrame, nil, Art.chamMain), (Art.chamFrame, nil, Art.chamFire), (Art.chamFrame, nil, Art.chamGate), (Art.apsaraFrame, nil, { Art.apsara($0, 0.8) }), (Art.apsaraFrame, nil, { Art.apsara($0, -0.8) }), (Art.ginangFrame, nil, { Art.ginang($0, 0.5) }), (Art.xrFrame, nil, { Art.cactus($0, 1) }),
        (Art.mocFrame, nil, { Art.moc($0, 1) }), (Art.donFrame, nil, Art.don), (Art.thaiFrame, nil, Art.thaiHoa), (Art.vuaFrame, nil, Art.vua), (Art.quanFrame, nil, { Art.quan($0, 0x8E3AA0, 0x5A2270, 0) }), (Art.quanFrame, nil, { Art.quan($0, 0x2E6EB0, 0x1C4478, 1) }), (Art.dinhFrame, nil, Art.dinh),
    ] + zip([Hat.feather, .dau, .khan, .canh, .vua, .helm, .vanh, .non, .tuft], [Arm.spear, .axe, .sword, .none, .none, .shield, .bow, .parasol, .sword]).map { a in (Art.troopFrame, nil, { Art.troop($0, 0xA8482E, 0x2E2430, a.0, a.1) }) }
    @MainActor static func write(_ path: String, _ z: Double, extra: Bool = false) {
        let I: [(CGRect, Double?, (Ink) -> Void)] = extra ? (ProcessInfo.processInfo.environment["BEN_SU"] != nil ? history : more) : [
            (Art.locoFrame, nil, Art.loco), (Art.coachFrame, nil, { Art.coach($0, 2) }), (Art.coachFrame, nil, { Art.coach($0, 1) }), (Art.stationFrame, nil, Art.station), (Art.farmFrame, nil, Art.farm), (Art.hillFrame, nil, { Art.hill($0, 1) }),
            (Art.junkFrame, nil, { Art.junk($0, lantern: false) }), (Art.sampanFrame, nil, { Art.sampan($0, lantern: true) }), (Art.karstFrame, nil, { Art.karst($0, 3, far: [0x7FA7B8, 0xA9C9D4], near: [0x8FA6A0, 0x4E6E6A], leaf: [0x2F6B4A, 0x43885A, 0x6BAF6F], lit: false) }),
            (Art.bikeFrame, nil, { Art.bike($0, 0) }), (Art.bikeFrame, nil, { Art.bike($0, 1) }), (Art.bikeFrame, nil, { Art.bike($0, 2) }), (Art.cycloFrame, nil, Art.cyclo), (Art.cartFrame, nil, Art.cart), (Art.umbrellaFrame, nil, { Art.umbrella($0, 0xE5484D, 0xF7F3EE) }), (Art.vendorFrame, nil, { Art.vendor($0) }), (Art.lampFrame, nil, Art.lamp),
            (Art.shopFrame, nil, { Art.shop($0, 0) }), (Art.shopFrame, nil, { Art.shop($0, 1) }), (Art.shopFrame, nil, { Art.shop($0, 2) }), (Art.shopFrame, nil, { Art.shop($0, 3) }), (Art.shopFrame, nil, { Art.shop($0, 4) }), (Art.shopFrame, nil, { Art.shop($0, 5) }),
            (Art.phinFrame, nil, Art.phin), (Art.paperFrame, nil, Art.paper), (Art.fishFrame, nil, { Art.fish($0, 0) }), (Art.fishFrame, nil, { Art.fish($0, 1) }), (Art.fishFrame, nil, { Art.fish($0, 3) }), (Art.fishFrame, nil, { Art.fish($0, 5) }), (Art.reefFrame, nil, { Art.reef($0, 4) }),
            (Art.pineFrame, nil, { Art.pine($0, 1) }), (Art.cabinFrame, nil, Art.cabin), (Art.snowmanFrame, nil, Art.snowman), (Art.giftFrame, nil, Art.gifts), (Art.stiltFrame, nil, Art.stilt), (Art.hmongFrame, nil, { Art.hmong($0, 0) }), (Art.dragonFrame, nil, Art.dragonHead), (Art.cruiseFrame, nil, Art.cruise),
            (Art.branchFrame, nil, Art.branch), (Art.cityFrame, nil, { Art.city($0, 2) }), (Art.sontraFrame, nil, Art.sontra),
            (Art.buffaloFrame, nil, { Art.buffalo($0, 1, boy: true) }), (Art.egretFrame, nil, { Art.egret($0) }), (Art.egretFrame, nil, { Art.egret($0, fly: 1.2) }),
            (Art.buffaloFrame, 1, { Art.buffalo($0, 1, boy: true) }), (Art.farmFrame, 1, Art.farm), (Art.oldFrame, 1, { Art.oldHouse($0, 0) }), (Art.oldFrame, 1, { Art.oldHouse($0, 1) }), (Art.oldFrame, 1, { Art.oldHouse($0, 2) }), (Art.oldFrame, 1, { Art.oldHouse($0, 3) }), (Art.oldFrame, 1, { Art.oldHouse($0, 4) }), (Art.lanternFrame, 1, { Art.lantern($0, 0xFF5A4A) }), (Art.folkFrame, 1, { Art.folk($0, 0, 1) }), (Art.folkFrame, 1, { Art.folk($0, 1, 1) }),
        ]
        let W = 640.0; var pos: [P] = [], x = 0.0, y = 0.0, row = 0.0
        for a in I { if x + a.0.width > W { x = 0; y += row + 4; row = 0 }; pos.append(pt(x - a.0.minX, y - a.0.minY)); x += a.0.width + 5; row = max(row, a.0.height) }
        let v = Canvas { g, _ in for (n, a) in I.enumerated() { Art.put(g, "s\(n)", a.0, pos[n].x * z, pos[n].y * z, z, pixel: a.1, a.2) } }.frame(width: W * z, height: (y + row) * z).background(Color(hex: 0x8FA9B8))
        let r = Snap(v, 1); if let c = r.cgImage { try? NSBitmapImageRep(cgImage: c).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path)) }
    }
}

/// Bảng hình thử của cả cảnh, vẽ ra tệp nên không cần mở dock.
enum SceneSheet {
    @MainActor static func write(_ path: String, _ t: Double, _ ids: [ThemeID]) {
        let e = ProcessInfo.processInfo.environment
        let v = VStack(spacing: 6) { ForEach(ids) { id in Scene(theme: Theme.all[id]!, w: Double(e["BEN_W"] ?? "") ?? 1720, h: Double(e["BEN_H"] ?? "") ?? 54, k: Double(e["BEN_K"] ?? "") ?? 0.76, x0: Double(e["BEN_X0"] ?? "") ?? 0, t: t, cursor: 0.5, pull: 0.4, playing: true, cars: 8, groups: [60...900]) } }.padding(10).background(Color(hex: 0x7896AA))
        let r = Snap(v, 2); if let c = r.cgImage { try? NSBitmapImageRep(cgImage: c).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path)) }
    }
    @MainActor static func panel(_ path: String) {
        let v = HStack(alignment: .top, spacing: 20) { PetPanel().padding(18).background(Color(hex: 0xF4F6F7), in: RoundedRectangle(cornerRadius: 22)); PetPanel(adopting: true).padding(18).background(Color(hex: 0x26282C), in: RoundedRectangle(cornerRadius: 22)).environment(\.colorScheme, .dark) }.padding(14).background(Color(hex: 0x7896AA))
        let r = Snap(v, 2); if let c = r.cgImage { try? NSBitmapImageRep(cgImage: c).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path)) }
    }
    @MainActor static func swatches(_ path: String) {
        let v = LazyVGrid(columns: Array(repeating: GridItem(.fixed(250), spacing: 14), count: 6), spacing: 14) { ForEach(ThemeID.allCases) { ThemeSwatch(id: $0, selected: false) } }.padding(14).frame(width: 1640).background(.white)
        let r = Snap(v, 1.4); if let c = r.cgImage { try? NSBitmapImageRep(cgImage: c).representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path)) }
    }
}
