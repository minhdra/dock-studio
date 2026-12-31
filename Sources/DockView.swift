import SwiftUI

// Dock gồm ba cây giao diện xếp chồng: nền đứng yên, phần chuyển động, và biểu tượng.
// Tách ra để cảnh chạy 60 hình một giây mà không kéo theo cả hàng biểu tượng và tiện ích phải dò lại.

private extension View {
    /// Trượt lên xuống khi dock ẩn hiện, áp cho cả ba lớp như nhau.
    func onDock(_ s: DockState) -> some View {
        let th = Store.shared.theme
        return offset(y: (1 - s.reveal) * (s.height + 60)).opacity(s.reveal < 0.01 ? 0 : 1)
            .environment(\.colorScheme, th.scheme ?? (NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? .dark : .light)).ignoresSafeArea()
    }
}

/// Nền dock, chỉ vẽ lại khi đổi cỡ hay đổi giao diện.
struct DockBack: Seen {
    var state: DockState
    var seen: some View {
        let th = Store.shared.theme
        ZStack(alignment: .topLeading) {
            Color.clear
            if th.id != .ben {
                Scene(theme: th, w: max(1, state.total), h: state.height, k: state.k, x0: state.x0, still: true).offset(x: state.x0, y: DockController.windowH - DockController.margin - state.height - Scene.head * state.k)
            }
        }.onDock(state)
    }
}

/// Mọi thứ nhúc nhích: cảnh và thú vẽ chung trong một khung.
struct DockLive: Seen {
    var state: DockState
    private let H = DockController.windowH, M = DockController.margin
    var seen: some View {
        let th = Store.shared.theme, k = state.k, h = state.height, w = max(1, state.total), x0 = state.x0, p = Pets.shared, y = H - M - h - Scene.head * k
        let pets = state.primary && !p.hidden && !p.actors.isEmpty, scene = th.id != .ben && Scene.moves(th.id), pad = 60.0, n = pets || th.live || th.reactive ? state.frame : 0
        let playing = scene && Music.shared.playing, cars = scene ? Apps.shared.running.count : 0, groups = th.id == .khay ? groups : [], shape = DockShape(radius: th.radius * k, pixel: th.pixel)
        ZStack(alignment: .topLeading) {
            Color.clear
            if th.id == .ben {
                RiverDock(state: state).offset(x: x0, y: y)
                if Store.shared.config.showBoat { BoatOnWater(state: state) }
                if pets { Pier(w: w, k: k).equatable().frame(width: w, height: 24 * k).offset(x: x0, y: H - M - h - 8 * k) }
            }
            if scene || pets {
                Canvas { g, _ in
                    _ = n
                    if scene { g.scoped { l in l.translateBy(x: pad, y: y); Backdrop.paint(&l, id: th.id, k: k, h: h, w: w, x0: x0, top: Scene.head * k, shape: shape); Pen.framed(l, w, h, k) { Pen(g: $0, w: w, h: h, k: k, t: state.time, cursor: state.cursor * w, pull: state.pull, playing: playing, cars: cars, groups: groups, shape: shape, air: $1).draw(th) } } }
                    if pets { PetLayer.draws &+= 1; for a in p.actors { g.scoped { l in l.translateBy(x: pad - x0, y: 0); PetLayer.draw(l, a, p.scale(a, k)) } } }
                }.frame(width: w + pad * 2, height: H).offset(x: x0 - pad)
            }
            if pets, let g = p.game { ToyLayer(g: g, ground: p.actor(g.lead)?.ground ?? p.ground(state), k: k) }
        }.allowsHitTesting(false).onDock(state)
    }
    /// Các nhóm biểu tượng nằm giữa hai vạch ngăn, dùng cho theme Khay gỗ.
    private var groups: [ClosedRange<Double>] {
        var out: [ClosedRange<Double>] = [], a: Double?, b = 0.0
        for s in state.slots {
            let icon = s.item.isIcon
            if icon { if a == nil { a = s.x - state.x0 }; b = s.x + s.w - state.x0 }
            else if let x = a { out.append(x...b); a = nil }
        }
        if let x = a { out.append(x...b) }
        return out
    }
}

/// Hàng biểu tượng, tiện ích và nhãn. Nằm trên thú: biểu tượng phồng lên thì che chân thú, thú không đè lên app.
struct DockView: Seen {
    var state: DockState
    private let H = DockController.windowH, M = DockController.margin

    var seen: some View {
        let th = Store.shared.theme
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(state.slots) { s in
                let q = state.slips[s.id] ?? Slip()
                SlotView(slot: s, state: state, theme: th)
                    .frame(width: s.w, height: H - M, alignment: .bottom)
                    .scaleEffect(x: q.sx, y: q.sy, anchor: .bottom).rotationEffect(.degrees(q.tilt), anchor: UnitPoint(x: 0.5, y: 0.86))
                    .offset(x: s.x + q.x, y: -q.lift * state.k)
                    .transition(.opacity)
            }
            ForEach(state.gone) { a in
                SlotView(slot: a.slot, state: state, theme: th).frame(width: a.slot.w, height: H - M, alignment: .bottom)
                    .scaleEffect(0.4 + 0.6 * a.u, anchor: .bottom).opacity(a.u).offset(x: a.slot.x).id("gone" + a.id)
            }
            if state.petHover != nil, !state.quiet { PetName(state: state) }
            if let a = state.ghost {
                Image(nsImage: th.pixel ? Apps.shared.pixelated(Apps.shared.icon(a.path)) : Apps.shared.icon(a.path)).resizable().interpolation(th.pixel ? .none : .high)
                    .frame(width: a.size, height: a.size).shadow(color: .black.opacity(a.mode == .held ? 0.35 : 0.2), radius: a.mode == .held ? 9 : 4, y: a.mode == .held ? 6 : 2)
                    .rotationEffect(.degrees(a.tilt)).opacity(a.alpha * (state.drag?.off == true ? 0.6 : 1)).position(x: a.x, y: H - a.y)
                if state.drag?.off == true { Label1(text: "Bỏ khỏi Dock").fixedSize().position(x: a.x, y: H - a.y - a.size / 2 - 20) }
            } else if let d = state.drag {        // máy bật Giảm chuyển động
                VStack(spacing: 6) {
                    if d.off { Label1(text: "Bỏ khỏi Dock") }
                    Image(nsImage: Apps.shared.icon(d.path)).resizable().frame(width: 58, height: 58).opacity(d.off ? 0.6 : 1)
                }.fixedSize().position(x: d.at.x, y: H - d.at.y - (d.off ? 14 : 0))
            } else if let h = state.hovered, !state.quiet, let s = state.slots.first(where: { $0.id == h }), let t = label(s.item) {
                Label1(text: t).fixedSize().position(x: s.x + s.w / 2, y: H - M - max(state.height, s.icon + 12) - 22)
            }
        }.onDock(state)
    }
    private func label(_ i: DockItem) -> String? {
        switch i {
        case .app(let p): Store.shared.config.showLabels ? Apps.shared.name(p) : nil
        case .folder(let p): Store.shared.config.showLabels ? Apps.shared.name(p) : nil
        case .trash: Store.shared.config.showLabels ? "Thùng rác" : nil
        case .workspace: Store.shared.ws.name
        default: nil
        }
    }
}

/// Tên và tâm trạng con thú đang rê chuột, đi theo nó.
struct PetName: Seen {
    var state: DockState
    var seen: some View {
        let _ = state.frame
        if let id = state.petHover, let a = Pets.shared.actor(id), let d = Pets.shared.data(id) { Label1(text: "\(d.name): \((Pets.shared.mood[id] ?? "").lowercased())").fixedSize().position(x: a.x, y: DockController.windowH - a.ground - a.y - 62 * Pets.shared.scale(a, state.k)) }
    }
}

struct Label1: Seen {
    var text: String
    var seen: some View {
        Text(text).font(.system(size: 12.5, weight: .medium)).foregroundStyle(.white).lineLimit(1)
            .padding(.horizontal, 11).padding(.vertical, 5)
            .background(Color(hex: 0x17181B, 0.94), in: Capsule())
    }
}

struct RiverDock: Seen {
    var state: DockState
    var seen: some View {
        ZStack(alignment: .topLeading) {
            Shore(w: max(1, state.total), k: state.k, hour: River.hour).equatable().frame(width: max(1, state.total), height: Scene.head * state.k + 3)
            RiverSurface(water: state.water, frame: state.frame, hour: River.hour, radius: Store.shared.theme.radius * state.k, k: state.k)
                .frame(width: max(1, state.total), height: state.height + 10).padding(.top, Scene.head * state.k - 10)
        }
    }
}

struct BoatOnWater: Seen {
    var state: DockState
    var seen: some View {
        _ = state.frame
        let f = Focus.shared, hour = River.hour
        let p = f.active ? f.progress : hour / 24
        let size = 46 * state.k, u = 0.03 + 0.94 * p, w = state.total
        let y = state.water.height(u, w), slope = (state.water.height(min(1, u + 0.012), w) - state.water.height(max(0, u - 0.012), w)) / (0.024 * max(1, w))
        return Boat(lantern: River.isNight(hour)).frame(width: size, height: size)
            .rotationEffect(.radians(-atan(slope) * 1.6 + 0.03 * sin(state.water.time * 0.9)), anchor: .bottom)
            .position(x: state.x0 + u * w, y: DockController.windowH - DockController.margin - state.height - y - size / 2 + 4.5 * state.k)
    }
}

struct SlotView: Seen {
    var slot: Slot; var state: DockState; var theme: Theme
    private var bottomPad: Double { 12 * state.k }

    var seen: some View {
        switch slot.item {
        case .sep:
            Rectangle().fill(theme.separator).frame(width: 1, height: state.height * 0.5).padding(.bottom, state.height * 0.25)
        case .workspace:
            Image(systemName: Store.shared.ws.symbol).font(.system(size: slot.icon * 0.62 * 0.62, weight: .semibold))
                .foregroundStyle((state.hovered == slot.id || theme.busy) ? theme.tile.ink : theme.ink)
                .frame(width: slot.w - 6 * state.k, height: state.height - 16 * state.k)
                .background(state.hovered == slot.id || theme.busy ? theme.tile.fill : .clear, in: RoundedRectangle(cornerRadius: theme.tileRadius * state.k, style: .continuous))
                .padding(.bottom, 8 * state.k)
        case .widget(let k):
            let q = state.k * Store.shared.config.iconSize / 46, a = Arranger.shared, held = a.kind == k
            WidgetTile(kind: k, theme: theme, k: q, span: Store.shared.ws.span(k), hovered: state.hovered == slot.id).opacity(held ? 0 : 1)
                .overlay { if held { RoundedRectangle(cornerRadius: theme.tileRadius * state.k, style: .continuous).strokeBorder(theme.ink.opacity(0.75), style: StrokeStyle(lineWidth: 1.6, dash: [5, 4])).background(theme.ink.opacity(0.1), in: RoundedRectangle(cornerRadius: theme.tileRadius * state.k, style: .continuous)) } }
                .overlay(alignment: .topLeading) { if a.editing && a.kind == nil { Image(systemName: "minus").font(.system(size: 9, weight: .heavy)).foregroundStyle(.white).frame(width: 18, height: 18).background(Color(hex: 0x3A3C41), in: Circle()).overlay(Circle().strokeBorder(.white.opacity(0.85), lineWidth: 1.2)).offset(x: -5, y: -5) } }
                .frame(width: slot.w - 6 * state.k, height: state.height - 14 * state.k)
                .padding(.bottom, 7 * state.k)
        case .app(let p):
            icon(Apps.shared.icon(p), dim: Apps.shared.info(p)?.hidden == true)
                .overlay(alignment: .topTrailing) { if let b = Apps.shared.badges[p] { badge(b) } }
                .opacity(state.drag?.path == p || (state.ghost?.path == p && state.ghost?.mode == .landing) ? 0.001 : 1)
                .overlay(alignment: .bottom) {
                    if let r = Apps.shared.info(p) {
                        let front = r.pid == Apps.shared.frontPID
                        DockShape(radius: theme.pixel ? 0 : 2 * state.k).fill(front ? theme.accent : theme.ink.opacity(0.75))
                            .frame(width: (front ? 12 : 4) * state.k, height: 4 * state.k).padding(.bottom, 4 * state.k)
                            .animation(.snappy(duration: 0.25), value: front)
                    }
                }
        case .folder(let p): icon(Apps.shared.icon(p), dim: false)
        case .trash: icon(Trash.shared.full ? Trash.shared.filled : Trash.shared.empty, dim: false)
                .background(alignment: .bottom) { if theme.busy { RoundedRectangle(cornerRadius: theme.tileRadius * state.k, style: .continuous).fill(theme.tile.fill).frame(width: slot.w - 2 * state.k, height: state.height - 14 * state.k).padding(.bottom, 7 * state.k) } }
        }
    }
    private func icon(_ i: NSImage, dim: Bool) -> some View {
        Image(nsImage: theme.pixel ? Apps.shared.pixelated(i) : i).resizable().interpolation(theme.pixel ? .none : .high)
            .saturation(theme.icon == .mono && state.hovered != slot.id ? 0 : 1)
            .frame(width: slot.icon, height: slot.icon)
            .scaleEffect(state.dropOn == slot.id ? 1.14 : 1, anchor: .bottom)
            .opacity(dim ? 0.5 : 1)
            .padding(.bottom, bottomPad + (state.bounce[slot.id] ?? 0))
    }
    private func badge(_ t: String) -> some View {
        Text(t).font(.system(size: 11 * state.k, weight: .bold)).foregroundStyle(.white).padding(.horizontal, 5 * state.k)
            .frame(minWidth: 18 * state.k, minHeight: 18 * state.k).background(Color(hex: 0xE5372B), in: Capsule()).fixedSize().offset(x: 3, y: -2)
    }
}

// MARK: - Tiện ích trên dock

struct WidgetTile: Seen {
    var kind: WidgetKind; var theme: Theme; var k: Double; var span = 0; var hovered = false
    func f(_ s: Double, _ w: Font.Weight = .medium) -> Font { .system(size: s * k, weight: w) }

    var seen: some View {
        sized.foregroundStyle(look.ink).lineLimit(1)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background { TileBack(theme: theme, look: look, kind: kind, k: k, hovered: hovered) }
            .contentShape(Rectangle())
    }

    var look: TileLook { theme.look(kind) }
    var hot: Color { theme.id == .khay || theme.id == .tet ? look.ink : theme.tileAccent }

    @ViewBuilder var content: some View {
        switch kind {
        case .music:
            let m = Music.shared
            HStack(spacing: 8 * k) {
                ArtView(size: 40 * k, radius: (theme.tileRadius - 6) * k)
                VStack(alignment: .leading, spacing: 1 * k) {
                    Text(m.hasTrack ? m.title : "Nhạc").font(f(12.5, .semibold))
                    Text(m.hasTrack ? m.artist : "Chưa phát").font(f(11)).foregroundStyle(look.sub)
                }.frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: m.playing ? "pause.fill" : "play.fill").font(.system(size: 14 * k)).frame(width: 22 * k)
                    .swapping()
            }.padding(.leading, 6 * k).padding(.trailing, 8 * k)
        case .calendar:
            TimelineView(.everyMinute) { t in
                let c = Calendar.current.dateComponents([.day, .weekday], from: t.date), a = Agenda.shared
                HStack(spacing: 9 * k) {
                    VStack(spacing: -1 * k) {
                        Text(VN.weekday(c.weekday!)).font(f(10, .bold)).foregroundStyle(hot)
                        Text("\(c.day!)").font(f(21, .semibold)).monospacedDigit()
                    }.frame(width: 32 * k)
                    VStack(alignment: .leading, spacing: 1 * k) {
                        if !a.granted { let l = Agenda.lunarDay(t.date); Text("Âm lịch").font(f(12.5, .semibold)); Text("\(l.day) tháng \(l.month)").font(f(11)).foregroundStyle(look.sub) }
                        else if let n = a.next { Text(n.title).font(f(12.5, .semibold)); Text(VN.when(n)).font(f(11)).foregroundStyle(look.sub) }
                        else { Text("Không có lịch").font(f(12.5, .semibold)); Text("14 ngày tới trống").font(f(11)).foregroundStyle(look.sub) }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }.padding(.horizontal, 9 * k)
            }
        case .clock:
            TimelineView(.everyMinute) { t in
                let c = Calendar.current.dateComponents([.day, .month, .weekday], from: t.date)
                VStack(spacing: 0) {
                    Text(VN.time(t.date)).font(f(22, .semibold)).monospacedDigit()
                    Text("\(VN.weekday(c.weekday!)), \(c.day!)/\(c.month!)").font(f(11)).foregroundStyle(look.sub)
                }
            }
        case .weather:
            let w = Weather.shared
            VStack(spacing: 1 * k) {
                HStack(spacing: 5 * k) {
                    Image(systemName: Weather.symbol(w.code, w.night)).symbolRenderingMode(sky).font(.system(size: 16 * k))
                    Text(w.temp.map { "\(Int($0.rounded()))°" } ?? "--").font(f(20, .semibold)).monospacedDigit()
                }
                Text(w.failed ? "Mất kết nối" : w.temp == nil ? "Đang tải" : Weather.text(w.code)).font(f(11)).foregroundStyle(look.sub)
            }.padding(.horizontal, 6 * k)
        case .quota: quota
        case .system:
            let s = SystemStats.shared
            VStack(spacing: 5 * k) {
                bar("CPU", s.cpu); bar("RAM", s.memUsed / s.memTotal)
            }.padding(.horizontal, 10 * k)
        case .focus:
            TimelineView(.periodic(from: .now, by: Focus.shared.end != nil ? 1 : 60)) { _ in
                let x = Focus.shared
                VStack(spacing: 0) {
                    Text(VN.clock(x.left)).font(f(20, .semibold)).monospacedDigit()
                    Text(x.paused != nil ? "Tạm dừng" : x.end != nil ? "Đang chạy" : x.done ? "Xong phiên" : "Tập trung").font(f(11)).foregroundStyle(x.end != nil || x.done ? hot : look.sub)
                }
            }
        case .voice:
            let v = Voice.shared
            action(v.since, "Ghi âm", "Micro", "Đang ghi", v.on ? "stop.fill" : "mic.fill", v.on)
        case .capture:
            let c = Capture.shared
            action(c.since, "Màn hình", c.starting ? "Chờ chút" : "Chụp, quay", "Đang quay", c.on ? "stop.fill" : "camera.fill", c.on)
        case .pet:
            let p = Pets.shared, d = p.current
            HStack(spacing: 3 * k) {
                if let d { PetPortrait(kind: d.kind, pose: p.mood[d.id] == "Đang ngủ" ? .sleep : .sit, young: 1 - d.growth, size: 42 * k).frame(width: 46 * k) } else { Image(systemName: "pawprint.fill").font(.system(size: 20 * k)).frame(width: 40 * k) }
                VStack(alignment: .leading, spacing: 1 * k) { Text(d?.name ?? "Thú nuôi").font(f(12.5, .semibold)); Text(d.map { p.mood[$0.id] ?? "" } ?? "Nhận nuôi").font(f(11)).foregroundStyle(look.sub) }.frame(maxWidth: .infinity, alignment: .leading).minimumScaleFactor(0.7)
            }.padding(.horizontal, 5 * k)
        case .clipboard:
            VStack(spacing: 2 * k) {
                Image(systemName: "doc.on.clipboard").font(.system(size: 17 * k, weight: .medium))
                Text("\(Clipboard.shared.clips.count)").font(f(11)).monospacedDigit().foregroundStyle(look.sub)
            }
        }
    }
    private func action(_ since: Date?, _ t: String, _ sub: String, _ live: String, _ icon: String, _ on: Bool) -> some View {
        HStack(spacing: 4 * k) {
            VStack(alignment: .leading, spacing: 1 * k) {
                if let since { TimelineView(.periodic(from: since, by: 1)) { x in Text(VN.clock(x.date.timeIntervalSince(since))).font(f(15, .semibold)).monospacedDigit() } } else { Text(t).font(f(12.5, .semibold)) }
                if since != nil, icon == "stop.fill", t == "Ghi âm" { Bars(levels: Array(Voice.shared.levels.suffix(14)), color: Theme.rec).frame(height: 13 * k) }
                else { Text(since == nil ? sub : live).font(f(11)).foregroundStyle(look.sub) }
            }.frame(maxWidth: .infinity, alignment: .leading).minimumScaleFactor(0.75)
            Image(systemName: icon).font(.system(size: 12 * k, weight: .semibold)).foregroundStyle(on ? .white : look.ink)
                .frame(width: 27 * k, height: 27 * k).background(on ? Theme.rec : look.ink.opacity(0.16), in: Circle())
        }.padding(.leading, 9 * k).padding(.trailing, 7 * k)
    }
    private func bar(_ n: String, _ v: Double) -> some View {
        HStack(spacing: 6 * k) {
            Text(n).font(.system(size: 10 * k, weight: .semibold)).foregroundStyle(look.sub).frame(width: 25 * k, alignment: .leading)
            GeometryReader { g in ZStack(alignment: .leading) { Capsule().fill(look.ink.opacity(0.18)); Capsule().fill(v > 0.85 ? Color(hex: 0xFF6A4D) : hot).frame(width: max(4 * k, g.size.width * v.clamped(0, 1))) } }.frame(height: 5 * k)
            Text("\(Int(v * 100))").font(.system(size: 10.5 * k, weight: .semibold)).monospacedDigit().frame(width: 19 * k, alignment: .trailing)
        }
    }
}

struct ArtView: Seen {
    var size: Double; var radius: Double
    var seen: some View {
        let m = Music.shared, s = RoundedRectangle(cornerRadius: max(3, radius), style: .continuous)
        Group {
            if let a = m.art { Image(nsImage: a).resizable().scaledToFill() }
            else if m.hasTrack, let b = m.source?.id, let u = Player.url(b) { Image(nsImage: Apps.shared.icon(u.path)).resizable().padding(size * 0.08) }
            else { ZStack { s.fill(.primary.opacity(0.12)); Image(systemName: "music.note").font(.system(size: size * 0.42)) } }
        }.frame(width: size, height: size).clipShape(s)
    }
}

struct TileBack: Seen {
    var theme: Theme; var look: TileLook; var kind: WidgetKind; var k: Double; var hovered: Bool
    var seen: some View {
        let s = DockShape(radius: theme.tileRadius * k, pixel: theme.pixel)
        s.fill(look.fill).overlay(s.fill(look.ink.opacity(hovered ? 0.09 : 0)))
            .overlay { s.strokeBorder(look.line, lineWidth: theme.pixel ? 2 * k : theme.id == .caphe && kind == .clock ? 2.5 * k : 1) }
            .overlay {
                switch theme.id {
                case .caurong, .saigonmua, .cyberpunk: s.strokeBorder(look.line, lineWidth: 1.4).blur(radius: 3).opacity(0.9)
                case .dan: s.fill(LinearGradient(stops: [.init(color: .white.opacity(0.13), location: 0), .init(color: .white.opacity(0.03), location: 0.45), .init(color: .clear, location: 0.46)], startPoint: .top, endPoint: .bottom))
                case .tet: // nắp bao lì xì
                    GeometryReader { g in Path { p in p.move(to: CGPoint(x: 0, y: 1)); p.addQuadCurve(to: CGPoint(x: g.size.width, y: 1), control: CGPoint(x: g.size.width / 2, y: 17 * k)) }.stroke(look.line.opacity(0.45), lineWidth: 1) }.clipShape(s)
                case .giangsinh: s.inset(by: 3 * k).stroke(Color(hex: 0xB8303A, 0.55), style: StrokeStyle(lineWidth: 1.2 * k, dash: [4 * k, 3 * k]))
                case .thanchi: s.inset(by: 1.5).stroke(look.line.opacity(0.35), lineWidth: 0.8).rotationEffect(.degrees(0.5))
                default: EmptyView()
                }
            }
    }
}
