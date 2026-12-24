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
struct SkillCamera: Codable, Equatable {
  var center = CGPoint.zero
  var z: CGFloat = 0.25
  var domain = "career", selected = "", branch = "", last = ""
  var layers = MapLayers()
  var d: CGFloat { smoothAtlas(0.30, 0.60, z) }
  var s: CGFloat { smoothAtlas(0.65, 1, z) }
  // Once rows separate, show their heading in the clear band above the first icon.
  func branchLabelAlpha(clearance: CGFloat) -> CGFloat {
    smoothAtlas(0.47, 0.58, z) * smoothAtlas(30, 43, clearance)
  }
  var panel: CGFloat { 48 + 28 * d + 56 * s }
  var level: SkillLevel { z < 0.45 ? .atlas : z < 0.825 ? .area : .detail }
  func level(after old: SkillLevel) -> SkillLevel {
    if old == .atlas && z < 0.46 || old == .detail && z > 0.815 { return old }
    if old == .area && z > 0.44 && z < 0.835 { return old }
    return level
  }
  func origin(_ size: CGSize) -> CGPoint {
    CGPoint(x: size.width / 2, y: (size.height - panel - 12) / 2)
  }
  func screen(_ p: CGPoint, _ size: CGSize) -> CGPoint {
    origin(size).moved((p.x - center.x) * z, (p.y - center.y) * z)
  }
  func world(_ p: CGPoint, _ size: CGSize) -> CGPoint {
    let o = origin(size)
    return center.moved((p.x - o.x) / z, (p.y - o.y) / z)
  }
  mutating func pinch(_ scale: CGFloat, from: CGPoint, to: CGPoint, in size: CGSize) {
    let anchor = world(from, size)
    z = max(0.25, min(1.25, z * scale))
    let after = world(to, size)
    center = center.moved(anchor.x - after.x, anchor.y - after.y)
  }
  func limited(_ size: CGSize, rubber: Bool = false) -> CGPoint {
    func constrain(_ x: CGFloat, _ limit: CGFloat) -> CGFloat {
      let v = min(limit, max(-limit, x))
      return v + (rubber ? tanh((x - v) * z / 90) * 36 / z : 0)
    }
    let reach = 0.37 + max(0, z - 1) * 0.45
    return CGPoint(
      x: constrain(center.x, size.width * reach / z),
      y: constrain(center.y, (size.height - panel) * reach / z))
  }
  static func restore(_ bytes: Data?, _ graph: SkillGraph = .shared) -> Self {
    guard let bytes, let c = try? JSONDecoder().decode(Self.self, from: bytes),
      (0.25...1.25).contains(c.z), SkillGraph.domains.contains(c.domain),
      c.selected.isEmpty
        ? c.z <= 0.65 : graph.byID[c.selected]?.domain == c.domain && graph[c.selected].leaf,
      c.branch.isEmpty || graph.byID[c.branch]?.parent == c.domain,
      c.last.isEmpty || graph.byID[c.last]?.leaf == true,
      c.layers.domains.isSubset(of: Set(SkillGraph.domains)),
      abs(c.center.x * c.z) < 440, abs(c.center.y * c.z) < 956
    else { return Self() }
    return c
  }
}

// Immutable keyframes in world coordinates. Only interpolation and projection run during pan.
struct SkillLayout {
  static let roots: [CGPoint] = [
    .init(x: 0.25, y: 0.20), .init(x: 0.75, y: 0.20), .init(x: 0.50, y: 0.49),
    .init(x: 0.25, y: 0.81), .init(x: 0.75, y: 0.81),
  ]
  let domain: String, selected: String, size: CGSize
  var overview = [String: CGPoint](), area = [String: CGPoint](), focus = [String: CGPoint]()
  var nearby = [String]()
  init(_ c: SkillCamera, _ size: CGSize, _ graph: SkillGraph = .shared) {
    self.domain = c.domain
    self.selected = c.selected
    self.size = size
    func point(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CGPoint {
      let panel: CGFloat = z == 1 ? 132 : z == 0.6 ? 76 : 48
      return CGPoint(x: (x - 0.5) * size.width / z, y: (y - 0.5) * (size.height - panel - 12) / z)
    }
    for (i, key) in SkillGraph.domains.enumerated() {
      let r = Self.roots[i]
      let root = point(r.x, r.y, 0.25)
      overview[key] = root
      let direction: CGFloat = i < 2 ? -1 : 1
      let w: CGFloat = i == 2 ? 0.197 : 0.151
      for (j, b) in (graph.children[key] ?? []).enumerated() {
        let side: CGFloat = j == 0 ? -1 : j == 1 ? 1 : 0
        let by = r.y + (j == 2 ? direction * 0.127 : -direction * 0.025)
        let bx = r.x + side * w
        overview[b] = point(bx, by, 0.25)
        let ids = graph.children[b] ?? []
        for (k, id) in ids.enumerated() {
          let offset = CGFloat(k) - CGFloat(ids.count - 1) / 2
          let radial: CGFloat = i == 2 ? (k % 2 == 0 ? 0.039 : 0.065) : (k % 2 == 0 ? 0.046 : 0.074)
          let x = j == 2 ? bx + offset * 0.051 : bx + side * radial
          let y = j == 2 ? by + direction * 0.047 : by + offset * 0.031
          overview[id] = point(x, y, 0.25)
        }
      }
    }
    area[domain] = point(0.5, 0.106, 0.60)
    for (j, b) in (graph.children[domain] ?? []).enumerated() {
      let bx: CGFloat = j == 0 ? 0.246 : j == 1 ? 0.754 : 0.50
      area[b] = point(bx, j == 2 ? 0.742 : 0.345, 0.6)
      let ids = graph.children[b] ?? []
      let cols = j == 2 ? max(1, ids.count) : (ids.count + 1) / 2
      for (k, id) in ids.enumerated() {
        let row = k / cols
        let shift = CGFloat(k % cols) - CGFloat(min(cols, ids.count - row * cols) - 1) / 2
        let x = bx + shift * (j == 2 ? 0.122 : 0.109)
        let y: CGFloat = j == 2 ? 0.922 : 0.517 + CGFloat(row) * 0.085
        area[id] = point(x, y, 0.6)
      }
    }
    if !selected.isEmpty {
      let item = graph[selected]
      let side: CGFloat = item.parent == graph.children[domain]?.first ? 0.17 : 0.83
      if domain == "career" {
        overview[selected] = point(side < 0.5 ? 0.108 : 0.892, 0.49, 0.25)
      } else if let i = SkillGraph.domains.firstIndex(of: domain) {
        overview[selected] = point(
          i % 2 == 0 && i < 2 || i == 3 ? 0.145 : 0.855, i < 2 ? 0.344 : 0.641, 0.25)
      }
      if item.parent != graph.children[domain]?.last { area[selected] = point(side, 0.745, 0.6) }
      focus[selected] = point(0.5, 0.475, 1)
      nearby = Array(graph.related(selected).prefix(4))
      for (k, id) in nearby.enumerated() {
        focus[id] = point(k % 2 == 0 ? 0.245 : 0.755, k < 2 ? 0.144 : 0.793, 1)
      }
    }
  }
  func position(_ id: String, _ c: SkillCamera) -> CGPoint {
    let start = overview[id] ?? .zero
    let a = area[id] ?? start
    let end = focus[id] ?? a
    // A disappearing cluster drifts outward. Active anchors interpolate between
    // compositions, preserving a continuous projection at both thresholds.
    if area[id] == nil {
      if focus[id] == nil || c.s == 0 { return start }
      return start.towards(end, c.s)
    }
    let u = CGPoint(x: start.x * 0.25, y: start.y * 0.25)
    let scale = min(0.6, c.z)
    let v = CGPoint(x: a.x * scale, y: a.y * scale)
    let t = u.towards(v, c.d).towards(end, c.s)
    return CGPoint(x: t.x / min(c.z, 1), y: t.y / min(c.z, 1))
  }
}
