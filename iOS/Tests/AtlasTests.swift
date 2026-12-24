import CoreGraphics
import Foundation

@main struct AtlasTests {
  @MainActor static func main() throws {
    let g = SkillGraph.shared
    let a = Atlas.live
    let catalog: Catalog = Catalog.load("index")!
    let art =
      try JSONSerialization.jsonObject(
        with: Data(contentsOf: URL(fileURLWithPath: "App/Editorial2A/manifest.json")))
      as! [[String: Any]]
    var ids = Set(art.compactMap { $0["id"] as? String })
    for name in ["atlas-price", "atlas-case", "atlas-scales"] {
      for scale in [2, 3] {
        precondition(
          FileManager.default.fileExists(
            atPath: "App/Assets.xcassets/\(name).imageset/\(name)@\(scale)x.png"))
      }
      ids.insert(name)
    }
    let skills = g.nodes.filter(\.leaf)
    let edges = Set(
      g.nodes.flatMap { n in n.links.map { [n.id, $0].sorted().joined(separator: "/") } })
    precondition(g.byID.count == g.nodes.count && Set(g.children[""]!) == Set(SkillGraph.domains))
    for n in g.nodes {
      precondition(ids.contains(n.art) && !n.summary.isEmpty && !n.symbol.isEmpty, n.id)
      precondition(!n.links.contains(n.id) && n.links.allSatisfy { g.byID[$0] != nil })
      var seen = Set<String>()
      var id = n.id
      while !id.isEmpty {
        precondition(seen.insert(id).inserted)
        id = g[id].parent
      }
      precondition(seen.contains(n.domain))
      precondition(n.courses.count == Set(n.courses).count)
    }
    precondition(Set(skills.flatMap(\.topics)) == Set(a.topics.map(\.id)))
    precondition(Set(skills.flatMap(\.courses)) == Set(catalog.courses.map(\.id)))
    precondition(Set(SkillGraph.tracks.values) == Set(catalog.tracks.map(\.id)))
    for c in catalog.courses {
      let l: Lesson = Catalog.load(c.id)!
      precondition(!l.task.instructions.isEmpty)
    }
    precondition(g.search("sprzedaz", catalog).first?.id == "sales")
    precondition(g.search("targowanie", catalog).contains { $0.id == "negotiate" })
    precondition(g.search("za drogo", catalog).contains { $0.id == "price" })
    print(
      "Graph", g.nodes.count, skills.count, "relations", edges.count, "art",
      Set(g.nodes.map(\.art)).count, "topics", a.topics.count, "missions",
      a.topics.flatMap(\.steps).count, "courses", catalog.courses.count)
    let size = CGSize(width: 440, height: 742)
    let point = CGPoint(x: 105, y: 402)
    let to = CGPoint(x: 160, y: 440)
    var c = SkillCamera()
    let world = c.world(point, size)
    precondition(c.screen(world, size).distance(point) < 0.001)
    c.pinch(2.4, from: point, to: to, in: size)
    precondition(c.level == .area && c.screen(world, size).distance(to) < 0.001)
    c.pinch(10, from: point, to: to, in: size)
    precondition(c.z == 1.25)
    c.pinch(0.001, from: point, to: point, in: size)
    precondition(c.z == 0.25)
    c = SkillCamera(z: 1, domain: "career", selected: "price", last: "price")
    c.layers.grid = false
    let restored = SkillCamera.restore(try JSONEncoder().encode(c))
    precondition(c == restored)
    var stale = c
    stale.selected = "orphan"
    let reset = SkillCamera.restore(try JSONEncoder().encode(stale))
    precondition(reset == SkillCamera() && SkillCamera.restore(Data()) == reset)
    let layout = SkillLayout(c, size)
    precondition(layout.nearby == ["sales", "negotiate", "listen", "social"])
    precondition(
      layout.focus == SkillLayout(c, size).focus && layout.overview.count == g.nodes.count)
    var last: CGFloat = 0
    var lastPosition: CGPoint?
    var previousLabel: CGFloat = 0
    precondition(SkillCamera(z: 0.451).level(after: .atlas) == .atlas)
    precondition(SkillCamera(z: 0.82).level(after: .detail) == .detail)
    precondition(SkillCamera(z: 0.25).level == .atlas && c.level == .detail)
    precondition(SkillCamera(z: 0.825).level == .detail)
    precondition(SkillCamera(z: 0.4).d > 0 && SkillCamera(z: 0.8).s > 0)

    for i in 250...1000 {
      c.z = CGFloat(i) / 1000
      let f = c.d + c.s
      precondition(f >= last && f - last < 0.006)
      precondition(c.panel >= 48 && c.panel <= 132)
      let projected = c.screen(layout.position("price", c), size)
      if let lastPosition { precondition(projected.distance(lastPosition) < 4) }
      lastPosition = projected
      let opacity = c.branchLabelAlpha(clearance: 50)
      precondition(opacity >= previousLabel && opacity - previousLabel < 0.014)
      precondition(c.branchLabelAlpha(clearance: 27) == 0)
      previousLabel = opacity
      last = f
    }
    for d in SkillGraph.domains {
      c = SkillCamera(z: 0.6, domain: d)
      let l = SkillLayout(c, size)
      let ps = l.area.filter { g[$0.key].leaf }
      for (id, pos) in ps {
        let p = c.screen(pos, size)
        precondition(p.x >= 22 && p.x <= 418 && p.y < size.height - c.panel - 22)
        for (id2, q) in ps where id != id2 { precondition(p.distance(c.screen(q, size)) >= 44) }
      }
    }
    for n in skills {
      c = SkillCamera(z: 1, domain: n.domain, selected: n.id)
      let l = SkillLayout(c, size)
      var boxes = [CGRect]()
      for (id, pos) in l.focus {
        let p = c.screen(pos, size)
        let frame = p.moved(0, 14).box(id == n.id ? 300 : 190, id == n.id ? 182 : 136)
        precondition(!boxes.contains { $0.intersects(frame) }, n.id)
        precondition(
          frame.minX >= 0 && frame.maxX <= 440 && frame.minY >= 0
            && frame.maxY < size.height - c.panel)
        boxes.append(frame)
      }
    }
    // Check clear horizontal corridors between the full-size illustrations and labels.
    c = SkillCamera(z: 1, domain: "career", selected: "price")
    let hub = c.screen(layout.focus["price"]!, size)
    for id in layout.nearby {
      let p = c.screen(layout.focus[id]!, size)
      let lower = p.y > hub.y
      let bus = hub.towards(p, lower ? 0.632 : 0.49)
      let topLimit = lower ? hub.y + 74.5 + 9 + 26 : p.y + 55.5 + 2 + 21
      let bottomLimit = lower ? p.y - 55.5 : hub.y - 74.5
      precondition(bus.y > topLimit && bus.y < bottomLimit, id)
    }
    print("Camera, semantic zoom, focus and hit areas OK")
    var j = Journal()
    var p = ProgressData()
    let n = g["price"]
    let original = try JSONEncoder().encode(p)
    p = try JSONDecoder().decode(ProgressData.self, from: original)
    let legacy = try JSONEncoder().encode(DayItem(day: "2026-03-01"))
    let old = try JSONDecoder().decode(DayItem.self, from: legacy)
    precondition(old.skillID == nil)
    func live() -> SkillProgress { SkillProgress(n, j, p, a) }
    precondition(
      !live().started && live().fraction == 0 && SkillProgress(g["batna"], j, p).fraction == nil)
    j.records["sales7"] = Record()
    j.records["sales7"]?.read = true
    precondition(live().read == 1 && live().finished == 0)
    j.records["sales7"]?.finished = Date()
    j.records["sales7"]?.attempts = [1, 2]
    let task = DayItem(
      id: "practice-sales7", day: "2026-03-01", course: "sales7", exercise: true, skillID: n.id)
    j.book.put(task)
    j.book.put(task)
    j.toggle(task, now: Date())
    precondition(j.book.entries.count == 1 && live().exercises == 1 && live().tasks == 0)
    precondition(live().attempts == 2 && live().best["sales7"] == 2)
    p.done[a.topic(38)!.steps[0].id] = "2026-03-01"
    precondition(live().missions == 1 && live().finished == 1 && live().read == 1 && p.xp == 10)
    precondition(SkillProgress(g["career"], j, p).finished == 1)
    var filter = MapLayers()
    filter.filter = .begun
    precondition(filter.includes(n, live(), []))
    filter.domains.remove("career")
    precondition(!filter.includes(n, live(), []))
    print("Progress, compatibility, filters and practice deduplication OK")
  }
}
