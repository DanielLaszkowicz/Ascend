import SwiftUI
import UIKit

@MainActor func skillArt(_ id: String, compact: Bool = false) -> UIImage? {
  id.hasPrefix("atlas-")
    ? UIImage(named: id) : EditorialStore.shared.image(id, scale: compact ? 2 : 3)
}

private struct MapGlyph {
  let n: Skill, at: CGPoint, diameter: CGFloat, alpha: CGFloat, art: CGFloat, icon: CGFloat
  var label: CGRect, text: NSAttributedString?, caption: CGFloat, selected: Bool, pill: Bool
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
  private let layout = SkillLayout.shared
  private var symbols = [String: UIImage]()
  private var texts = [String: NSAttributedString]()
  private var glyphs = [MapGlyph]()
  private var voiceNodes = [String: VoiceNode]()
  private var warming: Task<Void, Never>?
  private var display: CADisplayLink?
  private var begin = SkillCamera(), target = SkillCamera()
  private var started = 0.0, duration = 0.0
  private var anchor = CGPoint.zero
  private var viewport = CGSize.zero
  private var touching = false, fitting = false
  private let ink = UIColor(DS.rgb(0x08090A))
  private let orange = UIColor(DS.accent)
  private let line = UIColor(white: 0.68, alpha: 1)
  private var reduced: Bool { UIAccessibility.isReduceMotionEnabled }

  #if DEBUG
    private(set) var wires = 0, visible = 0, drawMS = 0.0
    private var samples = [Double]()
  #endif

  init(_ controller: AtlasController) {
    model = controller
    camera = controller.snapshot
    super.init(frame: .zero)
    model.canvas = self
    NotificationCenter.default.addObserver(
      self, selector: #selector(releaseCache),
      name: UIApplication.didReceiveMemoryWarningNotification, object: nil)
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
    let size = bounds.size
    guard size.width > 0, size.height > 0, size != viewport else { return }
    let old = viewport
    viewport = size
    if old == .zero {
      fitting = model.needsFit
      model.needsFit = false
    }
    if fitting {
      if display != nil {
        target = layout.fitted(target, size)
      } else {
        camera = layout.fitted(camera, size)
      }
    } else if old != .zero && touching {
      camera.center = camera.center.moved(
        (size.width - old.width) / (2 * camera.z), (size.height - old.height) / (2 * camera.z))
    } else if display == nil {
      camera.center = layout.limited(camera, size)
    }
    setNeedsDisplay()
  }
  @objc private func releaseCache() {
    warming?.cancel()
    texts.removeAll()
    symbols.removeAll()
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
    let ordered = g.nodes.filter { $0.domain == first } + g.nodes.filter { $0.domain != first }
    // A branch thumbnail fits in 320 px at 3x. Warm these before the smaller symbols.
    let nodes = ordered.filter { $0.kind == .branch } + ordered.filter(\.leaf)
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
        guard !Task.isCancelled else { return }
        if n.leaf { self.prepareSymbol(n.symbol) } else { _ = skillArt(n.art, compact: true) }
        try? await Task.sleep(for: .milliseconds(5))
      }
    }
  }
  private func prepareSymbol(_ name: String) {
    guard symbols[name] == nil,
      let source = UIImage(
        systemName: name,
        withConfiguration: UIImage.SymbolConfiguration(pointSize: 23, weight: .regular))
    else { return }
    let white = source.withTintColor(.white, renderingMode: .alwaysOriginal)
    symbols[name] = UIGraphicsImageRenderer(size: white.size).image { _ in
      white.draw(at: .zero)
    }
  }
  private func interrupt() {
    display?.invalidate()
    display = nil
    fitting = false
  }
  func stop() {
    warming?.cancel()
    warming = nil
    settle()
  }
  func settle() {
    display?.invalidate()
    display = nil
    touching = false
    if viewport != .zero {
      if fitting {
        camera = layout.fitted(camera, viewport)
      } else {
        camera.center = layout.limited(camera, viewport)
      }
      model.save(camera)
      setNeedsDisplay()
    }
  }
  #if DEBUG
    func reset() { animate(SkillCamera(), fit: true) }
  #endif
  func home() {
    var next = camera
    next.select(nil)
    animate(next, fit: true)
  }
  func recenter() {
    var next = camera
    next.select(camera.presented.id)
    let ideal = layout.fitted(next, viewport)
    if camera.center.distance(ideal.center) * camera.z < 5 && abs(camera.z - ideal.z) < 0.015 {
      home()
    } else {
      animate(next, fit: true)
    }
  }
  func visit(_ id: String) {
    guard g.byID[id] != nil else { return }
    layoutIfNeeded()
    var next = camera
    next.select(id)
    animate(next, fit: true)
  }
  private func animate(_ value: SkillCamera, fit: Bool) {
    interrupt()
    touching = false
    fitting = fit
    begin = camera
    target = fit ? layout.fitted(value, viewport) : value
    if reduced || viewport == .zero || target == begin {
      camera = target
      settle()
      return
    }
    started = CACurrentMediaTime()
    duration = fit ? 0.36 : 0.16
    let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
    display = link
    link.add(to: .main, forMode: .common)
  }
  @objc private func tick(_ link: CADisplayLink) {
    guard link === display else { return }
    let t = min(1, max(0, (link.targetTimestamp - started) / duration))
    if t >= 1 {
      camera = target
      settle()
      return
    }
    let u = smoothAtlas(0, 1, t)
    let crossing = begin.domain != target.domain && begin.domain != nil && target.domain != nil
    let leaving = begin.isTopic && begin.choice != target.choice
    let pivot = crossing ? layout.overview(viewport).zoom : 0.62
    let change = begin.choice != target.choice
    if (leaving || crossing) && min(begin.z, target.z) > pivot {
      // One interruptible flight. Change context at a scale where neither focus is visible.
      camera = u < 0.5 ? begin : target
      camera.z = pivot + ((u < 0.5 ? begin.z : target.z) - pivot) * abs(2 * u - 1)
    } else {
      camera = change && (leaving || target.choice == nil) && u < 0.80 ? begin : target
      camera.z = begin.z + (target.z - begin.z) * u
    }
    // Interpolate projected positions rather than sweeping far past a corner region.
    let travel = begin.z + (target.z - begin.z) * u
    camera.center = begin.center.towards(target.center, u * target.z / travel)
    changed()
  }
  private func changed() {
    if model.snapshot.presented != camera.presented { model.snapshot = camera }
    setNeedsDisplay()
  }
  private func eligible(_ v: MapGlyph) -> Bool {
    v.alpha > 0.48 && v.diameter >= 28 && bounds.contains(v.at)
      && (camera.level != .atlas || v.n.kind == .domain)
  }
  private func hit(_ p: CGPoint) -> MapGlyph? {
    glyphs.filter { eligible($0) && $0.hit.contains(p) }.min {
      $0.at.distance(p) < $1.at.distance(p)
    }
  }
  @objc private func double(_ tap: UITapGestureRecognizer) {
    let p = tap.location(in: self)
    if camera.level == .detail, let key = camera.domain {
      visit(key)
    } else if let node = hit(p) {
      visit(node.n.id)
    } else if camera.level != .atlas {
      home()
    } else if let n = glyphs.filter({ eligible($0) }).min(by: {
      $0.at.distance(p) < $1.at.distance(p)
    }) {
      visit(n.n.domain)
    }
  }
  @objc private func single(_ tap: UITapGestureRecognizer) {
    if let v = hit(tap.location(in: self)) { activate(v.n.id) } else { model.muted.toggle() }
  }
  private func activate(_ id: String) {
    guard model.matches.contains(id) else { return }
    model.muted = false
    switch camera.presented {
    case .topic(id): model.sheet = .detail(id)
    case .category(id): model.sheet = .list(id)
    default: visit(id)
    }
  }
  private func finishGesture() {
    touching = false
    var adjusted = camera
    adjusted.center = layout.limited(camera, viewport)
    if adjusted.center.distance(camera.center) * camera.z < 0.3 {
      settle()
    } else {
      animate(adjusted, fit: false)
    }
  }
  @objc private func pan(_ drag: UIPanGestureRecognizer) {
    switch drag.state {
    case .began:
      interrupt()
      touching = true
      begin = camera
    case .changed:
      guard touching else { return }
      let d = drag.translation(in: self)
      camera.center = begin.center.moved(-d.x / begin.z, -d.y / begin.z)
      camera.center = layout.limited(camera, viewport, rubber: true)
      changed()
    case .ended, .cancelled, .failed: if touching { finishGesture() }
    default: break
    }
  }
  @objc private func pinch(_ pinch: UIPinchGestureRecognizer) {
    switch pinch.state {
    case .began:
      interrupt()
      touching = true
      begin = camera
      anchor = begin.world(pinch.location(in: self), viewport)
      pinch.scale = 1
    case .changed:
      guard touching, pinch.numberOfTouches >= 2 else { return }
      camera = begin
      camera.pinch(
        pinch.scale, anchor: anchor, to: pinch.location(in: self), in: viewport,
        minimum: layout.overview(viewport).zoom)
      // Preserve the centroid until the selected cluster is about to leave the canvas.
      if camera.isTopic, camera.s > 0, let id = camera.choice, let point = layout.points[id] {
        let p = camera.screen(point, viewport)
        let x = max(68, min(viewport.width - 68, p.x))
        let y = max(86, min(viewport.height - 100, p.y))
        camera.center = camera.center.moved(
          (p.x - x) * camera.s / camera.z, (p.y - y) * camera.s / camera.z)
      }
      changed()
    case .ended, .cancelled, .failed: if touching { finishGesture() }
    default: break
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
      ctx.setStrokeColor(UIColor.white.withAlphaComponent(0.038 * opacity).cgColor)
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
  private func glyph(_ n: Skill) -> MapGlyph? {
    let c = camera
    let id = n.id
    guard model.matches.contains(id), var point = layout.points[id] else { return nil }
    let selected = c.choice == id && n.leaf
    let root = n.kind == .domain
    let branch = n.kind == .branch
    let local = c.domain == nil || c.domain == n.domain
    var alpha: CGFloat = local ? 1 : 1 - smoothAtlas(0.27, 0.5, c.z)
    var nearby = false
    if !selected, c.isTopic, let key = c.choice {
      if c.focusAnnotations, let q = layout.context[key]?[id],
        model.layers.links || n.domain == c.domain
      {
        nearby = true
        point = layout.annotation(q, around: key, in: viewport)
        alpha = c.visibility(linked: true)
      } else {
        alpha *= c.visibility(linked: layout.context[key]?[id] != nil)
      }
    }
    guard alpha > 0.008 else { return nil }
    let p = c.screen(point, viewport)
    guard bounds.insetBy(dx: -170, dy: -210).contains(p) else { return nil }
    let d = c.d
    let focus: CGFloat = selected ? c.s : 0
    let size: CGFloat
    if nearby {
      size = min(72, max(50, (viewport.height - 240) / 3))
    } else if root {
      size = min(80, 358 * c.z) + 12 * d
    } else if branch {
      size = 7 + 61 * d
    } else {
      size = 4 + 32 * d + min(84, max(60, (viewport.height - 210) / 3)) * focus
    }
    let art: CGFloat =
      nearby || root ? 1 : branch ? smoothAtlas(0.30, 0.48, c.z) : smoothAtlas(0.14, 0.56, focus)
    let icon: CGFloat = n.leaf && !nearby ? smoothAtlas(0.34, 0.51, c.z) * (1 - art) : 0
    let highlighted = c.highlight == id && !nearby
    let pill = branch && !nearby
    let extra =
      n.leaf && !nearby && focus == 0
      && (model.layers.labels || c.choice == n.parent || (!c.isTopic && c.z > 0.77))
    let caption: CGFloat =
      nearby || root
      ? 1
      : branch
        ? smoothAtlas(0.42, 0.54, c.z)
        : extra ? smoothAtlas(0.52, 0.65, c.z) : smoothAtlas(0.4, 0.8, focus)
    var box = CGRect.null
    var text: NSAttributedString?
    if caption > 0.01 {
      let base: CGFloat = extra ? 12 : nearby ? 15 : root ? 17 + 2 * d : branch ? 16 : 19
      let font = min(
        base * 1.23,
        max(base, UIFontMetrics.default.scaledValue(for: base, compatibleWith: traitCollection))
      ).rounded()
      let width: CGFloat =
        extra
        ? 74
        : nearby
          ? min(183, viewport.width * 0.42)
          : root ? 148 : branch ? 146 : min(340, viewport.width - 32)
      let key = "\(id)-\(Int(font))-\(highlighted)-\(Int(width))"
      if let cached = texts[key] {
        text = cached
      } else {
        var f = UIFont.systemFont(ofSize: font, weight: extra ? .medium : .semibold)
        let w = (n.title as NSString).size(withAttributes: [.font: f]).width
        if w > width {
          if extra {
            return MapGlyph(
              n: n, at: p, diameter: size, alpha: alpha, art: art, icon: icon, label: .null,
              text: nil, caption: 0, selected: false, pill: false)
          }
          f = f.withSize(f.pointSize * width / w)
        }
        let title = NSAttributedString(
          string: n.title,
          attributes: [
            .font: f, .foregroundColor: highlighted ? orange : UIColor(white: 0.96, alpha: 1),
          ])
        texts[key] = title
        text = title
      }
      if let m = text?.size() {
        box = p.moved(0, size / 2 + m.height / 2 + (selected && focus > 0 ? 10 : pill ? 8 : 3)).box(
          ceil(m.width), ceil(m.height))
      }
    }
    return MapGlyph(
      n: n, at: p, diameter: size, alpha: alpha, art: art, icon: icon, label: box, text: text,
      caption: caption, selected: selected && focus > 0.40, pill: pill)
  }
  private func visibleGlyphs() -> [MapGlyph] {
    var items = g.nodes.compactMap { glyph($0) }
    let scope = CGRect(
      x: bounds.maxX - 64, y: bounds.maxY - 54 + SkillLayout.scopeShift(viewport), width: 56,
      height: 54)
    var reserved = [scope]
    let order = items.indices.sorted { a, b in
      let v = items[a]
      let w = items[b]
      if v.n.id == camera.choice { return w.n.id != v.n.id }
      if w.n.id == camera.choice { return false }
      return v.diameter * v.alpha > w.diameter * w.alpha
    }
    var hidden = Set<Int>()
    for i in order {
      let v = items[i]
      let frame = v.image.insetBy(dx: -2, dy: -2)
      if !v.selected && reserved.dropFirst().contains(where: { $0.intersects(frame) }) {
        hidden.insert(i)
        continue
      }
      reserved.append(frame)
      guard !v.label.isNull else { continue }
      let label = v.label.insetBy(dx: v.pill ? -12 : -3, dy: v.pill ? -5 : -1)
      if !bounds.contains(label) || reserved.dropLast().contains(where: { $0.intersects(label) })
        || (v.n.leaf && !v.selected && v.diameter < 45
          && items.contains(where: {
            $0.n.id != v.n.id && $0.image.insetBy(dx: -4, dy: -5).intersects(label)
          }))
      {
        items[i].text = nil
        items[i].label = .null
      } else {
        reserved.append(label)
      }
    }
    return items.indices.compactMap { hidden.contains($0) ? nil : items[$0] }
  }
  private func connections(_ ctx: CGContext, _ items: [String: MapGlyph]) {
    let c = camera
    ctx.saveGState()
    defer { ctx.restoreGState() }
    ctx.setLineJoin(.round)
    ctx.setLineCap(.round)
    func wire(
      _ a: MapGlyph, _ b: MapGlyph, secondary: Bool = false, active: Bool = false,
      main: Bool = false
    ) {
      let alpha = min(a.alpha, b.alpha)
      guard alpha > 0.03 else { return }
      let top = a.at.y < b.at.y ? a : b
      let bottom = a.at.y < b.at.y ? b : a
      let x = top.at.x
      let y = bottom.at.x
      let start =
        max(top.image.maxY, top.label.isNull ? top.image.maxY : top.label.maxY + (top.pill ? 5 : 0))
        + 3
      let end = bottom.image.minY - 3
      let path: [CGPoint]
      if main {
        let dir: CGFloat = a.at.x < b.at.x ? 1 : -1
        let p = a.at.moved(dir * (a.diameter / 2 + 3), 0)
        let q = b.at.moved(-dir * (b.diameter / 2 + 3), 0)
        if abs(a.at.x - b.at.x) < a.diameter { return }
        let mid =
          a.n.id == "career" ? a.at.x + dir * (b.at.y > a.at.y ? 360 : 119) * c.z : (p.x + q.x) / 2
        path = [p, CGPoint(x: mid, y: p.y), CGPoint(x: mid, y: q.y), q]
      } else if !c.focusAnnotations && top.n.kind == .branch && bottom.n.leaf
        && top.n.id == bottom.n.parent,
        let firstID = g.children[top.n.id]?.first, let pos = layout.points[firstID],
        bottom.at.y - c.screen(pos, viewport).y > 10
      {
        // Route the second row through the gap between the first row's symbols.
        let first = c.screen(pos, viewport)
        let cols = ((g.children[top.n.id]?.count ?? 1) + 1) / 2
        let gap = cols.isMultiple(of: 2) ? x : x + (x < bounds.midX ? 1 : -1) * 42.5 * c.z
        let rail = start + max(0, (first.y - bottom.diameter / 2 - 3 - start) * 0.46)
        let mid = (first.y + bottom.at.y) / 2
        path = [
          CGPoint(x: x, y: start), CGPoint(x: x, y: rail), CGPoint(x: gap, y: rail),
          CGPoint(x: gap, y: mid), CGPoint(x: y, y: mid), CGPoint(x: y, y: end),
        ]
      } else if start < end {
        let mid = start + (end - start) * 0.46
        path = [
          CGPoint(x: x, y: start), CGPoint(x: x, y: mid), CGPoint(x: y, y: mid),
          CGPoint(x: y, y: end),
        ]
      } else if abs(x - y) > 18 && top.n.kind == .domain {
        let first = top.image.maxY - 4
        path = [CGPoint(x: x, y: first), CGPoint(x: y, y: first), CGPoint(x: y, y: end)]
      } else {
        return
      }
      ctx.setLineDash(phase: 0, lengths: secondary ? [4, 5] : [])
      ctx.setLineWidth(active ? 1.65 : main ? 1.25 : b.n.leaf ? 0.8 : 1.05)
      ctx.setStrokeColor((active ? orange : line).cgColor)
      ctx.setAlpha(alpha * (active ? 1 : main ? 0.78 : b.n.leaf ? 0.53 : 0.79))
      ctx.addLines(between: path)
      ctx.strokePath()
      #if DEBUG
        wires += 1
        if model.ports {
          for p in [path.first!, path.last!] {
            ctx.setFillColor(UIColor.systemPink.cgColor)
            ctx.fillEllipse(in: p.box(5, 5))
          }
        }
      #endif
    }
    if c.isTopic, c.focusAnnotations, let key = c.choice, let hub = items[key] {
      for id in layout.neighbours[key] ?? [] {
        if let n = items[id] {
          wire(hub, n, secondary: id != hub.n.parent, active: id == hub.n.parent)
        }
      }
      return
    }
    if model.layers.links && c.z < 0.49 {
      for (a, b) in layout.links {
        if let first = items[a], let last = items[b], abs(first.at.y - last.at.y) < 1200 * c.z {
          wire(first, last, secondary: true, main: true)
        }
      }
    }
    for v in glyphs where v.n.kind != .domain {
      guard let a = items[v.n.parent] else { continue }
      let chosen =
        c.highlight == v.n.id
        || (c.level == .atlas && c.highlight == v.n.domain
          && (c.last == v.n.id || g.byID[c.last]?.parent == v.n.id))
      wire(a, v, active: chosen)
    }
  }

  private static let narrow: Set<String> = [
    "styl-sneakers", "wyglad-pomada", "kariera-laptop", "forma-hantel", "forma-mata",
    "wyglad-obiektyw", "wyglad-wlosy", "styl-jeansy",
  ]
  private func paint(_ v: MapGlyph, _ ctx: CGContext) {
    let p = v.at
    let r = v.image
    let n = v.n
    let size = v.diameter
    guard bounds.intersects(v.hit) else { return }
    ctx.setAlpha(v.alpha)
    if v.art > 0.01 {
      let id = n.art
      if let image = skillArt(id, compact: n.kind != .domain && size <= 76) {
        ctx.setAlpha(v.alpha * v.art)
        // 2A drawings occupy ~61–76% of their canvas. The three dedicated
        // Atlas images already fill ~90%. Keep the same optical footprint.
        let optical: CGFloat = id.hasPrefix("atlas-") ? 1 : Self.narrow.contains(id) ? 1.30 : 1.19
        let scale = size * optical / max(image.size.width, image.size.height)
        let frame = p.box(image.size.width * scale, image.size.height * scale)
        ctx.setAlpha(1)
        image.draw(in: frame, blendMode: .normal, alpha: v.alpha * v.art)
      } else {
        prepareSymbol(n.symbol)
        symbols[n.symbol]?.draw(in: r.insetBy(dx: size * 0.2, dy: size * 0.2))
      }
    }
    if v.art + v.icon < 1 && size < 32 {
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
    guard let ctx = UIGraphicsGetCurrentContext() else { return }
    #if DEBUG
      let start = CACurrentMediaTime()
      wires = 0
    #endif
    ctx.setFillColor(ink.cgColor)
    ctx.fill(bounds)
    let c = camera
    ctx.interpolationQuality = display == nil && !touching ? .high : .medium

    if model.layers.grid { grid(ctx) }
    glyphs = visibleGlyphs()
    let items = Dictionary(uniqueKeysWithValues: glyphs.map { ($0.n.id, $0) })
    connections(ctx, items)
    for v in glyphs where v.diameter > 10 && bounds.intersects(v.hit) {
      ctx.setAlpha(min(1, v.alpha * 4))
      ctx.setFillColor(ink.cgColor)
      ctx.fillEllipse(in: v.image.insetBy(dx: -1, dy: -1))
      if !v.label.isNull { ctx.fill(v.label.insetBy(dx: -5, dy: -3)) }
    }
    for v in glyphs where !v.selected { paint(v, ctx) }
    if let key = c.choice, let selected = items[key], selected.selected { paint(selected, ctx) }
    ctx.setAlpha(1)
    if display == nil && !touching {
      // Preserve the object's identity across consecutive gestures. VoiceOver
      // and XCTest can retain the previous element while the viewport settles.
      var current = [String: VoiceNode]()
      let elements = glyphs.filter { eligible($0) }.map { v in
        let id = v.n.id
        let el = voiceNodes[id] ?? VoiceNode(accessibilityContainer: self)
        current[id] = el
        el.accessibilityLabel = v.n.title
        el.accessibilityIdentifier = "node-" + v.n.id
        #if DEBUG
          if ProcessInfo.processInfo.environment["ASCEND_TEST_SESSION"] != nil && v.n.id == "price"
          {
            el.accessibilityValue = samples.map { String(format: "%.2f", $0) }.joined(
              separator: ",")
          }
        #endif
        el.accessibilityTraits = c.presented.id == v.n.id ? [.selected, .button] : .button
        el.accessibilityFrameInContainerSpace = v.hit.intersection(bounds)
        el.activate = { [weak self] in
          guard let self, self.voiceNodes[id] != nil else { return }
          self.activate(id)
        }
        return el
      }
      voiceNodes = current
      accessibilityElements = elements
    }
    #if DEBUG
      visible = glyphs.filter { bounds.intersects($0.image) }.count
      drawMS = (CACurrentMediaTime() - start) * 1000
      if (display != nil || touching)
        && ProcessInfo.processInfo.environment["ASCEND_TEST_SESSION"] != nil
      {
        samples.append(drawMS)
        if samples.count > 600 { samples.removeFirst(300) }
      }
    #endif
  }
}
