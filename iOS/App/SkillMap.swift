import UIKit

@MainActor func skillArt(_ id: String) -> UIImage? {
  id.hasPrefix("atlas-") ? UIImage(named: id) : EditorialStore.shared.image(id)
}

private struct MapGlyph {
  let n: Skill, at: CGPoint, diameter: CGFloat, alpha: CGFloat, art: CGFloat, icon: CGFloat
  let label: CGRect, text: NSAttributedString?, caption: CGFloat, selected: Bool, pill: Bool
  var image: CGRect { at.box(diameter, diameter) }
  var hit: CGRect { at.box(max(44, diameter), max(44, diameter)).union(label) }
}
private final class VoiceNode: UIAccessibilityElement {
  var activate: (() -> Void)?
  override func accessibilityActivate() -> Bool {
    activate?()
    return true
  }
}

final class SkillMap: UIView {
  let model: AtlasController
  private let g = SkillGraph.shared
  private(set) var camera: SkillCamera
  private var layout: SkillLayout!
  private var source: SkillLayout?
  private var transition: CGFloat = 1
  private var symbols = [String: UIImage]()
  private var texts = [String: NSAttributedString]()
  private var glyphs = [MapGlyph]()
  private var routes = [String: [CGPoint]]()
  private var routeScale: CGFloat = -1
  private var routeOrigin = CGPoint.zero
  private var routeLayout: String = ""
  private var routeSize = CGSize.zero
  private var warming: Task<Void, Never>?
  private var display: CADisplayLink?
  private var begin = SkillCamera(), target = SkillCamera()
  private var started = 0.0, duration = 0.0
  private var followup: (() -> Void)?
  private var touch = CGPoint.zero
  private var anchorID = ""
  private var panStart = CGPoint.zero
  private let ink = UIColor(red: 8 / 255, green: 9 / 255, blue: 10 / 255, alpha: 1)
  private let orange = UIColor(red: 0.965, green: 0.632, blue: 0.173, alpha: 1)
  private let line = UIColor(white: 0.68, alpha: 1)
  private var level: SkillLevel
  private var reduced: Bool { UIAccessibility.isReduceMotionEnabled }
  #if DEBUG
    private(set) var wires = 0, visible = 0, drawMS = 0.0
    private var samples = [Double]()
  #endif

  init(_ controller: AtlasController) {
    model = controller
    camera = controller.snapshot
    level = camera.level
    super.init(frame: .zero)
    model.canvas = self
    backgroundColor = ink
    isOpaque = true
    clipsToBounds = true
    contentMode = .redraw
    accessibilityIdentifier = "atlas-canvas"
    let tap = UITapGestureRecognizer(target: self, action: #selector(single(_:)))
    let twice = UITapGestureRecognizer(target: self, action: #selector(double(_:)))
    twice.numberOfTapsRequired = 2
    tap.require(toFail: twice)
    let drag = UIPanGestureRecognizer(target: self, action: #selector(pan(_:)))
    drag.maximumNumberOfTouches = 1
    [tap, twice, drag, UIPinchGestureRecognizer(target: self, action: #selector(pinch(_:)))].forEach
    { addGestureRecognizer($0) }
  }
  required init?(coder: NSCoder) { fatalError() }
  override func layoutSubviews() {
    super.layoutSubviews()
    if layout?.size != bounds.size {
      layout = SkillLayout(camera, bounds.size)
      camera.center = camera.limited(bounds.size)
      setNeedsDisplay()
    }
  }
  override func didMoveToWindow() {
    super.didMoveToWindow()
    warming?.cancel()
    if window == nil {
      stop()
      return
    }
    // Warm glyphs after the first frame in small batches. Never compete with a live gesture.
    let first = camera.domain
    let nodes = g.nodes.filter { $0.domain == first } + g.nodes.filter { $0.domain != first }
    warming = Task { [weak self] in
      try? await Task.sleep(for: .milliseconds(90))
      for n in nodes {
        guard !Task.isCancelled, let self else { return }
        while self.display != nil
          || self.gestureRecognizers?.contains(where: { $0.state == .changed }) == true
        {
          if Task.isCancelled { return }
          try? await Task.sleep(for: .milliseconds(50))
        }
        if n.leaf { self.prepareSymbol(n.symbol) } else if n.domain == first { _ = skillArt(n.art) }
        try? await Task.sleep(for: .milliseconds(5))
      }
    }
  }
  private func prepareSymbol(_ name: String) {
    guard symbols[name] == nil,
      let source = UIImage(
        systemName: name,
        withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .regular))
    else { return }
    let white = source.withTintColor(.white, renderingMode: .alwaysOriginal)
    symbols[name] = UIGraphicsImageRenderer(size: white.size).image { _ in
      white.draw(at: .zero)
    }
  }
  func stop() {
    display?.invalidate()
    display = nil
    followup = nil
  }
  func settle() {
    stop()
    level = camera.level
    model.save(camera)
    setNeedsDisplay()
  }
  #if DEBUG
    func reset() {
      var v = SkillCamera()
      v.layers = model.layers
      animate(v, 0.42)
    }
  #endif
  func home() {
    var v = camera
    v.z = 0.25
    v.center = .zero
    v.branch = ""
    animate(v, 0.65)
  }
  func recenter() {
    if camera.center.distance(.zero) * camera.z < 4 && camera.z > 0.26 {
      home()
      return
    }
    var v = camera
    v.center = .zero
    v.branch = ""
    v.z = v.level == .atlas ? 0.25 : v.level == .area ? 0.60 : 1
    animate(v, 0.44)
  }
  func visit(_ id: String) {
    guard let n = g.byID[id] else { return }
    model.muted = false
    layoutIfNeeded()
    if !reduced && camera.domain != n.domain && camera.z > 0.32 {
      var out = camera
      out.z = 0.25
      out.center = .zero
      animate(out, 0.42) { [weak self] in self?.visit(id) }
      return
    }
    if !reduced && n.leaf && camera.z > 0.67 && id != camera.selected {
      var middle = camera
      middle.z = 0.6
      middle.center = .zero
      animate(middle, 0.32) { [weak self] in self?.visit(id) }
      return
    }
    var v = camera
    if n.domain != v.domain { v.selected = "" }
    v.domain = n.domain
    v.center = .zero
    v.branch = ""
    if n.leaf {
      v.selected = id
      v.last = id
      v.z = 1
    } else {
      v.z = 0.6
      if n.kind == .branch {
        v.branch = id
        v.center = SkillLayout(v, bounds.size).area[id] ?? .zero
      }
    }
    animate(v, abs(camera.z - v.z) > 0.55 ? 0.92 : n.leaf ? 0.55 : 0.61)
  }
  private func animate(_ v: SkillCamera, _ time: Double, then: (() -> Void)? = nil) {
    stop()
    begin = camera
    target = v
    if v.z >= 0.6 && camera.z < 0.6 {
      for id in g.children[v.domain] ?? [] { _ = skillArt(g[id].art) }
    }
    if v.z >= 1, let active = g.byID[v.selected] { _ = skillArt(active.art) }
    if camera.selected != v.selected || camera.domain != v.domain {
      source = layout
      transition = 0
      camera.domain = v.domain
      camera.selected = v.selected
      camera.last = v.last
      layout = SkillLayout(v, bounds.size)
    }
    camera.branch = v.branch
    if reduced || time == 0 {
      camera = v
      transition = 1
      source = nil
      settle()
      then?()
      return
    }
    followup = then
    duration = time
    started = CACurrentMediaTime()
    let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
    link.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 120, preferred: 120)
    link.add(to: .main, forMode: .common)
    display = link
  }
  @objc private func tick(_ link: CADisplayLink) {
    let t = smoothAtlas(0, 1, (link.targetTimestamp - started) / duration)
    camera.center = begin.center.towards(target.center, t)
    camera.z = begin.z + (target.z - begin.z) * t
    if source != nil { transition = max(transition, t) }
    changed()
    if t >= 1 {
      let next = followup
      camera = target
      source = nil
      transition = 1
      settle()
      next?()
    }
  }
  private func changed() {
    let next = camera.level(after: level)
    if level != next {
      level = next
      model.snapshot = camera
      if !reduced { UISelectionFeedbackGenerator().selectionChanged() }
    }
    setNeedsDisplay()
  }
  private func nearest(_ point: CGPoint, where accepts: (Skill) -> Bool) -> String? {
    glyphs.filter { $0.alpha > 0.16 && accepts($0.n) }.min {
      $0.at.distance(point) < $1.at.distance(point)
    }?.n.id
  }
  private func choose(_ point: CGPoint) {
    let old = camera
    if camera.z <= 0.30 {
      if let id = nearest(point, where: { $0.kind == .domain }), id != camera.domain {
        camera.domain = id
        camera.selected = ""
        camera.branch = ""
      }
    }
    if camera.z <= 0.65 && camera.selected.isEmpty {
      let group = g.children[camera.domain] ?? []
      let ids = group.flatMap { g.children[$0] ?? [] }.filter { model.matches.contains($0) }
      let id =
        nearest(point, where: { $0.leaf && $0.domain == self.camera.domain }) ?? ids.first
        ?? group.flatMap { g.children[$0] ?? [] }.first
      if let id {
        camera.selected = id
        camera.last = id
      }
    }
    if camera != old {
      source = layout
      transition = 0
    }
    layout = SkillLayout(camera, bounds.size)
  }
  @objc private func double(_ tap: UITapGestureRecognizer) {
    let p = tap.location(in: self)
    if camera.z >= 0.95 {
      visit(camera.domain)
      return
    }
    stop()
    let next: CGFloat = camera.z < 0.56 ? 0.6 : 1
    if next == 1, let id = nearest(p, where: { $0.leaf && $0.domain == self.camera.domain }) {
      visit(id)
      return
    }
    if let id = nearest(p, where: { $0.kind == .domain }) { visit(id) }
  }
  @objc private func single(_ tap: UITapGestureRecognizer) {
    let point = tap.location(in: self)
    guard
      let id = glyphs.filter({ $0.alpha > 0.16 && $0.hit.contains(point) }).min(by: {
        $0.at.distance(point) < $1.at.distance(point)
      })?.n.id
    else {
      model.muted.toggle()
      return
    }
    activate(id)
  }
  private func activate(_ id: String) {
    let n = g[id]
    model.muted = false
    if camera.level == .atlas {
      visit(n.domain)
    } else if camera.level == .detail && camera.selected == id {
      model.sheet = .detail(id)
    } else if camera.branch == id {
      model.sheet = .list(id)
    } else {
      visit(id)
    }
  }
  @objc private func pan(_ drag: UIPanGestureRecognizer) {
    if drag.state == .began {
      stop()
      panStart = camera.center
    }
    let p = drag.translation(in: self)
    camera.center = panStart.moved(-p.x / camera.z, -p.y / camera.z)
    camera.center = camera.limited(bounds.size, rubber: true)
    if drag.state == .ended || drag.state == .cancelled {
      let velocity = drag.velocity(in: self)
      var v = camera
      if !reduced && drag.state == .ended {
        v.center = v.center.moved(-velocity.x * 0.068 / v.z, -velocity.y * 0.068 / v.z)
      }
      v.center = v.limited(bounds.size)
      animate(v, 0.24)
    }
    changed()
  }
  @objc private func pinch(_ pinch: UIPinchGestureRecognizer) {
    let p = pinch.location(in: self)
    if pinch.state == .began {
      stop()
      touch = p
      begin = camera
      choose(p)
      anchorID = nearest(p, where: { $0.domain == self.camera.domain }) ?? camera.domain
    }
    if pinch.state == .changed {
      let old = projected(anchorID, camera)
      camera.pinch(pinch.scale, from: touch, to: p, in: bounds.size)
      if source != nil { transition = max(transition, smoothAtlas(0.65, 0.95, camera.z)) }
      let new = projected(anchorID, camera)
      camera.center = camera.center.moved(new.x - old.x, new.y - old.y)
      pinch.scale = 1
      touch = p
      changed()
    }
    if pinch.state == .ended || pinch.state == .cancelled {
      var v = camera
      for z: CGFloat in [0.25, 0.6, 1] where abs(v.z - z) < 0.023 {
        v.pinch(z / v.z, from: touch, to: touch, in: bounds.size)
      }
      if v.s > 0 {
        v.last = v.selected
      } else if transition == 0 && source?.selected == "" {
        camera.selected = ""
        camera.last = begin.last
        v.selected = ""
        v.last = camera.last
        layout = SkillLayout(v, bounds.size)
        source = nil
        transition = 1
      }
      v.center = v.limited(bounds.size)
      animate(v, 0.20)
    }
  }

  private func grid(_ ctx: CGContext) {
    let z = camera.z
    let origin = camera.screen(.zero, bounds.size)
    func layer(_ gap: CGFloat, _ opacity: CGFloat) {
      guard opacity > 0.01 else { return }
      ctx.setLineWidth(0.65)
      for i in 0...1 {
        let first = (i == 0 ? origin.x : origin.y).truncatingRemainder(dividingBy: gap)
        for k in -1...Int(max(bounds.width, bounds.height) / gap) + 1 {
          let v = first + CGFloat(k) * gap
          ctx.move(to: i == 0 ? CGPoint(x: v, y: 0) : CGPoint(x: 0, y: v))
          ctx.addLine(to: i == 0 ? CGPoint(x: v, y: bounds.height) : CGPoint(x: bounds.width, y: v))
        }
      }
      ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.044 * opacity).cgColor)
      ctx.strokePath()
    }
    layer(80 * z, 1)
    layer(320 * z, 0.6)
    layer(40 * z, camera.d)
    layer(20 * z, camera.s)
    let step = 640 * z
    let x = origin.x.truncatingRemainder(dividingBy: step)
    let y = origin.y.truncatingRemainder(dividingBy: step)
    for a in -1...4 {
      for b in -1...6 {
        let p = CGPoint(x: x + CGFloat(a) * step, y: y + CGFloat(b) * step)
        ctx.move(to: p.moved(-4, 0))
        ctx.addLine(to: p.moved(4, 0))
        ctx.move(to: p.moved(0, -4))
        ctx.addLine(to: p.moved(0, 4))
      }
    }
    ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.32).cgColor)
    ctx.strokePath()
  }
  private func projected(_ id: String, _ c: SkillCamera) -> CGPoint {
    let w = layout.position(id, c)
    return source?.position(id, c).towards(w, transition) ?? w
  }
  private func glyph(_ n: Skill) -> MapGlyph? {
    let id = n.id
    let c = camera
    let d = c.d
    let s = c.s
    let root = n.kind == .domain
    let branch = n.kind == .branch
    let local = n.domain == c.domain
    let selected = c.selected == id
    let close = layout.focus[id] != nil && (model.layers.links || local)
    let fade = local ? 1 : 1 - smoothAtlas(0.31, 0.51, c.z)
    let localFade = 1 - smoothAtlas(0.68, n.leaf ? 0.79 : 0.855, c.z)
    let strength: CGFloat =
      close ? (local ? 1 : max(fade, smoothAtlas(0.75, 0.92, c.z))) : fade * localFade
    let alpha = strength * (model.matches.contains(id) ? 1 : 0.095)
    guard alpha > 0.008 else { return nil }
    let world = projected(id, c)
    let p = c.screen(world, bounds.size)
    let active = selected ? transition : 0
    let leafSize: CGFloat = 4 + 29 * d + active * (39 - 15 * d)
    let base: CGFloat = root ? 100 + 28 * d : branch ? 7 + 79 * d : leafSize
    let emerge = smoothAtlas(0.76, 0.96, c.z)
    let size = close ? base + ((selected ? 149 : 111) - base) * (selected ? s : emerge) : base
    let art: CGFloat =
      root
      ? 1
      : branch
        ? smoothAtlas(0.33, 0.55, c.z) : max(active, close ? smoothAtlas(0.82, 0.91, c.z) : 0)
    let icon: CGFloat = n.leaf ? (1 - art) * smoothAtlas(0.38, 0.54, c.z) : 0
    let pill = branch && s < 0.5
    var caption: CGFloat = root || branch ? 1 : max(active, close ? smoothAtlas(0.87, 0.96, c.z) : 0)
    if branch && d < 1 {
      let rowRadius = (4 + 29 * d) / 2
      let minY = (g.children[id] ?? []).map { child in
        c.screen(projected(child, c), bounds.size).y - rowRadius
      }.min() ?? p.y
      caption = c.branchLabelAlpha(clearance: minY - p.y - size / 2)
    }
    let extra = model.layers.labels && n.leaf && !selected && d > 0.95 && s < 0.3
    if extra { caption = 1 }
    let font: CGFloat =
      extra
      ? 10 : selected ? 12 + 2 * d + 7 * s : root && local ? 18 + 4 * d : branch ? 15 + 2 * s : 17
    var text: NSAttributedString?
    var box = CGRect.null
    if caption > 0.01 {
      let maxWidth: CGFloat =
        extra ? 46 : selected ? 84 + 46 * d + 166 * s : root ? 172 : branch ? 154 : 186
      let key = id + "#\(Int(font.rounded()))#\(selected)#\(extra)"
      if let cached = texts[key] {
        text = cached
      } else {
        let title = extra ? String(n.title.prefix(6)) + (n.title.count > 6 ? "…" : "") : n.title
        var f = UIFont.systemFont(ofSize: font.rounded(), weight: .semibold)
        let w = (title as NSString).size(withAttributes: [.font: f]).width
        if w > maxWidth { f = f.withSize(f.pointSize * maxWidth / w) }
        text = NSAttributedString(
          string: title,
          attributes: [
            .font: f, .foregroundColor: selected ? orange : UIColor(white: 0.96, alpha: 1),
          ])
        texts[key] = text
      }
      let m = text!.size()
      box = p.moved(0, size / 2 + m.height / 2 + (selected ? 9 : pill ? 6 : 2)).box(
        ceil(m.width), ceil(m.height))
    }
    return MapGlyph(
      n: n, at: p, diameter: size, alpha: alpha, art: art, icon: icon, label: box, text: text,
      caption: caption, selected: selected, pill: pill)
  }
  private func connections(_ ctx: CGContext, _ items: [String: MapGlyph]) {
    let c = camera
    let d = c.d
    let s = c.s
    let parent = g.byID[c.selected]?.parent
    let key = c.domain + "/" + c.selected
    let start = c.screen(.zero, bounds.size)
    if c.z != routeScale || key != routeLayout || bounds.size != routeSize || source != nil {
      routes.removeAll(keepingCapacity: true)
      routeScale = source == nil ? c.z : -1
      routeOrigin = start
      routeLayout = key
      routeSize = bounds.size
    }
    let dx = start.x - routeOrigin.x
    let dy = start.y - routeOrigin.y
    func path(
      _ a: String, _ b: String, _ opacity: CGFloat, active: Bool = false, dashed: Bool = false,
      vertical: Bool = true
    ) {
      guard let u = items[a], let v = items[b], opacity > 0.005 else { return }
      let x = u.at
      let y = v.at
      guard
        CGRect(origin: x, size: .zero).union(CGRect(origin: y, size: .zero)).insetBy(dx: -1, dy: -1)
          .intersects(bounds)
      else { return }
      let edgeID = a + "/" + b
      if routes[edgeID] == nil {
        let mid = x.towards(y, 0.5)
        var bus = mid.y
        if v.n.leaf && u.n.kind == .branch && !dashed {
          let spacing = (bounds.height - c.panel - 12) * 0.14
          bus = mid.y + (x.y + spacing - mid.y) * d
        }
        if a == c.selected { bus = x.y + (y.y - x.y) * (y.y > x.y ? 0.632 : 0.49) }
        if u.n.kind == .domain && v.n.kind == .branch && d > 0 {
          bus = mid.y + (x.y + (bounds.height - c.panel - 12) * 0.141 - mid.y) * d
        }
        let axis: CGFloat = vertical ? 1 : d
        let lane = mid.x + (x.x - mid.x) * axis
        let turn = x.y + (bus - x.y) * axis
        let end = y.y + (bus - y.y) * axis
        let m = CGPoint(x: lane, y: turn)
        let t = CGPoint(x: y.x, y: end)
        var steps = [x, CGPoint(x: x.x, y: turn), m, CGPoint(x: lane, y: end), t, y]
        if active && b == c.selected && g.children[c.domain]?.last != a {
          let edge: CGFloat = a == g.children[c.domain]?.first ? -1 : 1
          let rail = mid.x + (x.x + edge * bounds.width * 0.218 - mid.x) * d
          let y1 = x.y + (bounds.height - c.panel - 12) * 0.14 * d
          steps = [x, CGPoint(x: x.x, y: y1), CGPoint(x: rail, y: y1), CGPoint(x: rail, y: y.y), y]
        }
        routes[edgeID] = steps.map { $0.moved(-dx, -dy) }
      }
      guard let route = routes[edgeID], route.count >= 4 else { return }
      let m = route[2].moved(dx, dy)
      let t = route[route.count - 2].moved(dx, dy)
      ctx.setAlpha(min(u.alpha, v.alpha) * opacity)
      let color = active ? orange : line
      ctx.setStrokeColor(color.cgColor)
      ctx.setFillColor(color.cgColor)
      ctx.setLineWidth(active ? 1.65 : dashed ? 0.8 : 0.86)
      if dashed { ctx.setLineDash(phase: 0, lengths: [4, 3]) }
      ctx.saveGState()
      ctx.translateBy(x: dx, y: dy)
      ctx.addLines(between: route)
      ctx.strokePath()
      ctx.restoreGState()
      if dashed { ctx.setLineDash(phase: 0, lengths: []) }
      if !v.n.leaf || dashed || active { ctx.fill(t.box(3.6, 3.6)) }
      #if DEBUG
        wires += 1
        if model.ports {
          ctx.setFillColor(UIColor.cyan.cgColor)
          ctx.fill(m.box(5, 5))
          ctx.fill(t.box(5, 5))
        }
      #endif
    }
    if model.layers.links {
      for id in ["look", "style", "fitness", "social"] { path("career", id, 0.8 * (1 - d)) }
    }
    for item in glyphs where item.n.kind != .domain {
      let n = item.n
      let vertical = abs((layout.overview[n.id]?.x ?? 0) - (layout.overview[n.parent]?.x ?? 0)) < 1
      if n.id != c.selected { path(n.parent, n.id, 0.76 * (1 - s), vertical: vertical) }
    }
    if let parent {
      path(c.domain, parent, (1 - s) * transition, active: true, vertical: false)
      path(parent, c.selected, (1 - s) * transition, active: true, vertical: false)
      for id in layout.nearby {
        path(c.selected, id, s, active: id == parent, dashed: id != parent)
      }
    }
    ctx.setAlpha(1)
  }
  private func paint(_ v: MapGlyph, _ ctx: CGContext) {
    let p = v.at
    let r = v.image
    let n = v.n
    let size = v.diameter
    guard bounds.intersects(v.hit) else { return }
    ctx.setAlpha(v.alpha)
    if v.art > 0.01 {
      let id = n.art
      if let image = skillArt(id) {
        ctx.setAlpha(v.alpha * v.art)
        let scale = size / max(image.size.width, image.size.height)
        let frame = p.box(image.size.width * scale, image.size.height * scale)
        let swap = n.id == "sales" ? smoothAtlas(0.77, 0.91, camera.z) : 0
        ctx.setAlpha(1)
        image.draw(in: frame, blendMode: .normal, alpha: v.alpha * v.art * (1 - swap))
        if swap > 0 {
          skillArt("atlas-case")?.draw(in: r, blendMode: .normal, alpha: v.alpha * swap)
        }
      }
    }
    if v.art + v.icon < 1 && size < 22 {
      ctx.setAlpha(v.alpha * (1 - v.art - v.icon))
      ctx.setFillColor(line.cgColor)
      if n.kind == .branch {
        ctx.fill(p.box(min(size, 8), min(size, 8)))
      } else {
        ctx.fillEllipse(in: p.box(min(size, 5), min(size, 5)))
      }
    }
    if v.icon > 0.01 {
      ctx.setAlpha(v.alpha * v.icon)
      let path = UIBezierPath(roundedRect: r, cornerRadius: 8)
      UIColor(white: 0.065, alpha: 1).setFill()
      path.fill()
      line.setStroke()
      path.lineWidth = 0.8
      path.stroke()
      prepareSymbol(n.symbol)
      if let sym = symbols[n.symbol] {
        let a = size * 0.57 / max(sym.size.width, sym.size.height)
        ctx.setAlpha(1)
        sym.draw(
          in: p.box(a * sym.size.width, a * sym.size.height), blendMode: .normal,
          alpha: v.alpha * v.icon)
      }
    }
    if v.selected {
      ctx.setAlpha(v.alpha * v.art)
      let len = min(15, 0.2 * size)
      for x: CGFloat in [-1, 1] {
        for y: CGFloat in [-1, 1] {
          let q = p.moved(x * (size / 2 + 4), y * (size / 2 + 4))
          ctx.addLines(between: [q.moved(-x * len, 0), q, q.moved(0, -y * len)])
        }
      }
      ctx.setStrokeColor(orange.cgColor)
      ctx.setLineWidth(1.7)
      ctx.strokePath()
    }
    if let text = v.text {
      ctx.setAlpha(v.alpha * v.caption)
      if v.pill {
        let box = UIBezierPath(roundedRect: v.label.insetBy(dx: -10, dy: -4), cornerRadius: 10)
        ink.setFill()
        box.fill()
        line.setStroke()
        box.lineWidth = 0.65
        box.stroke()
      }
      text.draw(in: v.label)
    }
    if model.layers.progress, let status = model.progress[n.id], let fraction = status.fraction,
      size > 24
    {
      ctx.setAlpha(v.alpha)
      let bar = p.moved(0, -size / 2 - 5).box(min(48, size), 3)
      ctx.setFillColor(UIColor.darkGray.cgColor)
      ctx.fill(bar)
      ctx.setFillColor(orange.cgColor)
      ctx.fill(CGRect(origin: bar.origin, size: CGSize(width: bar.width * fraction, height: 3)))
    }
    #if DEBUG
      if model.boxes {
        ctx.setStrokeColor(UIColor.systemPink.cgColor)
        ctx.stroke(v.hit, width: 0.7)
      }
    #endif
  }
  override func draw(_ rect: CGRect) {
    guard let ctx = UIGraphicsGetCurrentContext(), layout != nil else { return }
    #if DEBUG
      let start = CACurrentMediaTime()
      wires = 0
    #endif
    ctx.setFillColor(ink.cgColor)
    ctx.fill(bounds)
    let c = camera
    ctx.interpolationQuality = display == nil ? .high : .medium
    ctx.clip(to: CGRect(x: 0, y: 0, width: bounds.width, height: bounds.height - c.panel - 6))
    if model.layers.grid { grid(ctx) }
    glyphs = g.nodes.compactMap { glyph($0) }
    let items = Dictionary(uniqueKeysWithValues: glyphs.map { ($0.n.id, $0) })
    connections(ctx, items)
    for v in glyphs where v.diameter > 10 && bounds.intersects(v.hit) {
      ctx.setAlpha(min(1, v.alpha * 4))
      ctx.setFillColor(ink.cgColor)
      ctx.fillEllipse(in: v.image.insetBy(dx: -1, dy: -1))
      if !v.label.isNull { ctx.fill(v.label.insetBy(dx: -5, dy: -3)) }
    }
    for v in glyphs where !v.selected { paint(v, ctx) }
    if let selected = items[c.selected] { paint(selected, ctx) }
    ctx.setAlpha(1)
    if display == nil {
      accessibilityElements = glyphs.filter {
        $0.alpha > 0.4 && bounds.contains($0.at) && (c.level != .atlas || $0.n.kind == .domain)
      }.map { v in
        let el = VoiceNode(accessibilityContainer: self)
        el.accessibilityLabel = v.n.title
        el.accessibilityIdentifier = "node-" + v.n.id
        #if DEBUG
          if ProcessInfo.processInfo.environment["ASCEND_TEST_SESSION"] != nil && v.n.id == "price"
          {
            el.accessibilityValue = samples.map { String(format: "%.2f", $0) }.joined(
              separator: ",")
          }
        #endif
        el.accessibilityTraits = v.selected ? [.selected, .button] : .button
        el.accessibilityFrameInContainerSpace = v.hit
        el.activate = { [weak self] in self?.activate(v.n.id) }
        return el
      }
    }
    #if DEBUG
      visible = glyphs.filter { bounds.intersects($0.image) }.count
      drawMS = (CACurrentMediaTime() - start) * 1000
      if display != nil && ProcessInfo.processInfo.environment["ASCEND_TEST_SESSION"] != nil {
        samples.append(drawMS)
        if samples.count > 600 { samples.removeFirst(300) }
      }
    #endif
  }
}
