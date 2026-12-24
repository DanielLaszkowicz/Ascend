import CoreGraphics
import Foundation

extension CGPoint {
  func moved(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: self.x + x, y: self.y + y) }
  func towards(_ other: CGPoint, _ t: CGFloat) -> CGPoint {
    moved((other.x - x) * t, (other.y - y) * t)
  }
  func distance(_ b: CGPoint) -> CGFloat { hypot(x - b.x, y - b.y) }
  func box(_ w: CGFloat, _ h: CGFloat) -> CGRect {
    CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h)
  }
}
func smoothAtlas(_ a: CGFloat, _ b: CGFloat, _ z: CGFloat) -> CGFloat {
  let t = min(1, max(0, (z - a) / (b - a)))
  return t * t * (3 - 2 * t)
}
enum SkillLevel: Int { case atlas, area, detail }
enum AtlasSelection: Equatable {
  case overview
  case region(String)
  case category(String)
  case topic(String)
  var id: String? {
    switch self {
    case .overview: return nil
    case .region(let id), .category(let id), .topic(let id): return id
    }
  }
  static func resolve(_ id: String?, in graph: SkillGraph = .shared) -> Self {
    guard let id, let n = graph.byID[id] else { return .overview }
    return n.leaf ? .topic(id) : n.kind == .branch ? .category(id) : .region(id)
  }
}
struct SkillCamera: Codable, Equatable {
  var center = CGPoint.zero
  var z: CGFloat = 0.20
  // Only an explicit tap, search result or deep link changes the choice.
  var choice: String?
  var last = ""
  var layers = MapLayers()
  var d: CGFloat { smoothAtlas(0.26, 0.54, z) }
  var s: CGFloat { isTopic ? smoothAtlas(0.72, 0.93, z) : 0 }
  // Transfer each linked ID only once. Unrelated regional points remain visible
  // until the annotations can supply context themselves.
  var focusAnnotations: Bool { isTopic && z > 0.79 }
  func visibility(linked: Bool) -> CGFloat {
    guard isTopic else { return 1 }
    if linked {
      return focusAnnotations ? smoothAtlas(0.79, 0.875, z) : 1 - smoothAtlas(0.735, 0.79, z)
    }
    return 1 - smoothAtlas(0.79, 0.90, z)
  }
  var isTopic: Bool {
    if case .topic = selection { return true }
    return false
  }
  var selection: AtlasSelection { .resolve(choice) }
  var domain: String? { choice.flatMap { SkillGraph.shared.byID[$0]?.domain } }
  var level: SkillLevel { z < 0.37 ? .atlas : s >= 0.5 ? .detail : .area }
  var presented: AtlasSelection {
    switch level {
    case .atlas: return .overview
    case .detail: return selection
    case .area:
      if isTopic, let domain { return .region(domain) }
      return selection
    }
  }
  var highlight: String? {
    if level == .atlas { return domain ?? SkillGraph.shared.byID[last]?.domain }
    return presented.id
  }
  // UIKit gets the actual content rectangle, after navigation, header and panel.
  func origin(_ size: CGSize) -> CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }
  func screen(_ p: CGPoint, _ size: CGSize) -> CGPoint {
    origin(size).moved((p.x - center.x) * z, (p.y - center.y) * z)
  }
  func world(_ p: CGPoint, _ size: CGSize) -> CGPoint {
    let o = origin(size)
    return center.moved((p.x - o.x) / z, (p.y - o.y) / z)
  }
  mutating func pinch(
    _ magnification: CGFloat, anchor: CGPoint, to: CGPoint, in size: CGSize, minimum: CGFloat
  ) {
    guard magnification.isFinite && magnification > 0 else { return }
    z = min(1.25, max(minimum, z * magnification))
    let o = origin(size)
    center = anchor.moved((o.x - to.x) / z, (o.y - to.y) / z)
  }
  mutating func select(_ id: String?) {
    choice = AtlasSelection.resolve(id).id
    if isTopic, let choice { last = choice }
  }
  static func restore(_ bytes: Data?, _ graph: SkillGraph = .shared) -> Self {
    guard let bytes, var c = try? JSONDecoder().decode(Self.self, from: bytes),
      (0.05...1.25).contains(c.z), abs(c.center.x) < 5000, abs(c.center.y) < 5000
    else { return Self() }
    c.layers.domains.formIntersection(SkillGraph.domains)
    if graph.byID[c.last]?.leaf != true { c.last = "" }
    if let id = c.choice, graph.byID[id] == nil { c = Self(layers: c.layers) }
    return c
  }
  // v1 used positions local to a single domain. Refit instead of applying obsolete offsets.
  static func migrate(_ data: Data?) -> Self {
    struct Previous: Decodable {
      let z: CGFloat, domain: String, selected: String, branch: String, last: String,
        layers: MapLayers
    }
    guard let data, let old = try? JSONDecoder().decode(Previous.self, from: data) else {
      return Self()
    }
    var c = Self(layers: old.layers)
    let g = SkillGraph.shared
    if g.byID[old.last]?.leaf == true { c.last = old.last }
    if old.z >= 0.45, g.byID[old.domain]?.kind == .domain {
      c.select(old.domain)
      if g.byID[old.branch]?.parent == old.domain { c.select(old.branch) }
      if old.z > 0.82, g.byID[old.selected]?.leaf == true, g[old.selected].domain == old.domain {
        c.select(old.selected)
      }
      c.z = c.isTopic ? 1 : 0.6
    }
    return c
  }
}

// One immutable world. A focus neighbour is an annotation of an actual relationship.
// Its local anchor is only shown after the ordinary representation has faded away.
struct SkillLayout {
  static let shared = SkillLayout()
  var points = [String: CGPoint]()
  var regions = [String: CGRect]()
  var neighbours = [String: [String]]()
  var context = [String: [String: CGPoint]]()
  var extent = CGRect.null
  var links = [(String, String)]()
  init(_ graph: SkillGraph = .shared) {
    let centers: [CGPoint] = [
      .init(x: -490, y: -1140), .init(x: 490, y: -1140), .zero, .init(x: -490, y: 1140),
      .init(x: 490, y: 1140),
    ]
    for (key, o) in zip(SkillGraph.domains, centers) {
      let root = o.moved(0, -463)
      points[key] = root
      var rect = CGRect(origin: root, size: .zero)
      for (j, b) in (graph.children[key] ?? []).enumerated() {
        let x: CGFloat = j == 0 ? -184 : j == 1 ? 184 : 0
        let p = o.moved(x, j == 2 ? 293 : -107)
        points[b] = p
        rect = rect.union(CGRect(origin: p, size: .zero))
        let ids = graph.children[b] ?? []
        let cols = max(1, j == 2 ? ids.count : (ids.count + 1) / 2)
        for (k, id) in ids.enumerated() {
          let row = k / cols
          let offset = CGFloat(k % cols) - CGFloat(min(cols, ids.count - row * cols) - 1) / 2
          let q = p.moved(offset * (j == 2 ? 98 : 85), j == 2 ? 181 : 170 + CGFloat(row) * 114)
          points[id] = q
          rect = rect.union(CGRect(origin: q, size: .zero))
        }
      }
      regions[key] = rect
      extent = extent.union(rect)
    }
    var seen = Set<String>()
    for n in graph.nodes where n.leaf {
      guard let p = points[n.id] else { continue }
      var list = [n.parent]
      var arts = Set([n.art, graph[n.parent].art])
      for id in graph.related(n.id) where id != n.parent && list.count < 4 {
        if arts.insert(graph[id].art).inserted { list.append(id) }
      }
      neighbours[n.id] = list
      for (k, id) in list.enumerated() {
        let single = list.count % 2 == 1 && k == list.count - 1
        context[n.id, default: [:]][id] = p.moved(
          single ? 0 : k % 2 == 0 ? -107 : 107, k < 2 ? -187 : 187)
      }
      for id in n.links {
        let other = graph[id].domain
        if n.domain == other { continue }
        let pair = [n.domain, other].sorted()
        if seen.insert(pair.joined(separator: "/")).inserted { links.append((pair[0], pair[1])) }
      }
    }
  }

  static func fit(_ content: CGRect, in size: CGSize, padding: CGSize, cap: CGFloat) -> (
    center: CGPoint, zoom: CGFloat
  ) {
    guard !content.isNull, size.width > 0, size.height > 0 else { return (.zero, 0.2) }
    let w = max(1, size.width - 2 * padding.width)
    let h = max(1, size.height - 2 * padding.height)
    return (
      CGPoint(x: content.midX, y: content.midY),
      max(0.05, min(cap, w / max(1, content.width), h / max(1, content.height)))
    )
  }
  func overview(_ size: CGSize) -> (center: CGPoint, zoom: CGFloat) {
    // Top art, lower terminal points and scope clearance.
    Self.fit(extent, in: size, padding: CGSize(width: 31, height: 54), cap: 0.245)
  }
  func region(_ key: String, _ size: CGSize) -> (center: CGPoint, zoom: CGFloat) {
    guard let r = regions[key] else { return overview(size) }
    let f = Self.fit(r, in: size, padding: CGSize(width: 32, height: 69), cap: 0.63)
    // Below 0.53 the icons become too small for reliable selection.
    // On a short canvas preserve the top edge and allow vertical panning.
    let z = max(0.53, f.zoom)
    let top = r.minY + (size.height / 2 - 51) / z
    return (CGPoint(x: f.center.x, y: min(f.center.y, top)), z)
  }
  func fitted(_ input: SkillCamera, _ size: CGSize) -> SkillCamera {
    var c = input
    switch c.selection {
    case .overview: (c.center, c.z) = overview(size)
    case .region(let id), .category(let id):
      guard let domain = c.domain else { return c }
      (c.center, c.z) = region(domain, size)
      if case .category = c.selection, let anchor = points[id] {
        let children = SkillGraph.shared.children[id] ?? []
        let rows = children.compactMap { points[$0] }
        let r = rows.reduce(CGRect(origin: anchor, size: .zero)) {
          $0.union(CGRect(origin: $1, size: .zero))
        }
        let fit = Self.fit(r, in: size, padding: CGSize(width: 50, height: 76), cap: 0.84)
        c.z = max(c.z, fit.zoom)
        c.center = fit.center.towards(c.center, 0.24)
      }
    case .topic(let id):
      c.center = points[id] ?? .zero
      c.z = max(0.93, min(1.04, (size.height - 134) / 374, (size.width - 178) / 214))
    }
    return c
  }
  // Keep the scope clear of the last row when the region needs scrolling.
  static func scopeShift(_ size: CGSize) -> CGFloat {
    size.height < 525 ? 27 - size.height * 0.55 : 0
  }
  func annotation(_ point: CGPoint, around id: String, in size: CGSize) -> CGPoint {
    guard let hub = points[id] else { return point }
    // Only the callout offset depends on available height, never the node's position.
    let range = min(187, max(135, (size.height - 120) / 1.86))
    return hub.moved(point.x - hub.x, (point.y - hub.y) * range / 187)
  }
  func limited(_ c: SkillCamera, _ size: CGSize, rubber: Bool = false) -> CGPoint {
    let home = overview(size)
    if c.z <= home.zoom + 0.00001 && !rubber { return home.center }
    var rect = extent
    let regional = c.domain.flatMap { regions[$0] }
    if let regional {
      let t = smoothAtlas(home.zoom, 0.48, c.z)
      rect = CGRect(
        x: extent.minX + (regional.minX - extent.minX) * t,
        y: extent.minY + (regional.minY - extent.minY) * t,
        width: extent.width + (regional.width - extent.width) * t,
        height: extent.height + (regional.height - extent.height) * t)
    }
    if regional == nil && c.z > 0.4 {
      // A corner between domains can be empty even inside the overall bounding box.
      // Keep at least one actual node in view while freely zooming without a selection.
      let halfW = size.width * 0.41 / c.z
      let halfH = size.height * 0.41 / c.z
      let nearest = points.values.map { p in
        CGPoint(
          x: max(p.x - halfW, min(p.x + halfW, c.center.x)),
          y: max(p.y - halfH, min(p.y + halfH, c.center.y)))
      }.min { $0.distance(c.center) < $1.distance(c.center) }
      if let nearest, nearest.distance(c.center) > 0.01 { return nearest }
    }
    let base = CGPoint(x: rect.midX, y: rect.midY)
    let t = c.s
    let focus = c.choice.flatMap { points[$0] } ?? base
    var origin = base.towards(focus, t)
    if case .category = c.selection {
      let fit = fitted(c, size)
      origin = origin.towards(fit.center, smoothAtlas(0.61, fit.z, c.z))
    }
    let slack = smoothAtlas(home.zoom, 0.39, c.z)
    func axis(
      _ value: CGFloat, _ center: CGFloat, _ content: CGFloat, _ width: CGFloat, _ pad: CGFloat
    ) -> CGFloat {
      let travel =
        max(0, (content * c.z + pad - width) / 2) + slack * max(9, (c.z - 0.60) * width * 0.52)
      let limit = travel * (1 - t) + max(16, (c.z - 0.93) * width * 0.65) * t
      let delta = (value - center) * c.z
      let safe = max(-limit, min(limit, delta))
      return center + (safe + (rubber ? tanh((delta - safe) / 85) * 32 : 0)) / c.z
    }
    return CGPoint(
      x: axis(c.center.x, origin.x, rect.width, size.width, 60),
      y: axis(c.center.y, origin.y, rect.height, size.height, 132))
  }
}

func atlasCount(_ n: Int, _ singular: String, _ few: String, _ many: String) -> String {
  let plural = (2...4).contains(n % 10) && !(12...14).contains(n % 100)
  return String(n) + " " + (n == 1 ? singular : plural ? few : many)
}
