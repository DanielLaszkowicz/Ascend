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
    for (parent, children) in g.children {
      let art = Set(children.map { g[$0].art })
      precondition(art.count == children.count, "Repeated artwork under " + parent)
      if let p = g.byID[parent] { precondition(!art.contains(p.art), parent) }
    }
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
    let size = CGSize(width: 440, height: 626)
    let layout = SkillLayout.shared
    precondition(layout.points.count == g.nodes.count && layout.points == SkillLayout().points)
    precondition(Set(layout.points.values.map { "\($0.x)/\($0.y)" }).count == g.nodes.count)
    let home = layout.fitted(SkillCamera(), size)
    for (a, b) in layout.links {
      precondition(
        a != b
          && g.nodes.contains { n in
            n.leaf && n.links.contains { Set([g[$0].domain, n.domain]) == Set([a, b]) }
          })
    }
    let small = CGSize(width: 375, height: 410)
    precondition(SkillLayout.scopeShift(size) == 0)
    let scope = CGRect(
      x: small.width - 60, y: small.height - 49 + SkillLayout.scopeShift(small), width: 44,
      height: 44)
    for id in SkillGraph.domains {
      let area = layout.fitted(SkillCamera(choice: id), small)
      for node in g.nodes where node.domain == id {
        let p = area.screen(layout.points[node.id]!, small)
        let side: CGFloat = node.leaf ? 44 : node.kind == .branch ? 68 : 92
        precondition(!p.box(side, side).intersects(scope), node.id)
      }
      precondition(area.d > 0.95 && area.screen(layout.points[id]!, small).y >= 50)
      let bottom = layout.regions[id]!.maxY
      var shifted = area
      shifted.center.y = bottom + 100
      shifted.center = layout.limited(shifted, small)
      precondition(shifted.screen(CGPoint(x: 0, y: bottom), small).y <= small.height - 22)
    }
    for node in g.nodes where node.kind == .branch {
      let camera = layout.fitted(SkillCamera(choice: node.id), size)
      precondition(camera.center.distance(layout.limited(camera, size)) < 0.001)
      for id in (g.children[node.id] ?? []) + [node.id] {
        let p = camera.screen(layout.points[id]!, size)
        precondition(CGRect(origin: .zero, size: size).contains(p.box(44, 44)), id)
      }
    }
    var c = home
    for pos in layout.points.values {
      let p = c.screen(pos, size)
      precondition(p.x >= 30 && p.x <= 410 && p.y >= 53 && p.y <= 573)
      precondition(c.world(p, size).distance(pos) < 0.0001)
    }
    for i in 0..<20 {
      let p = CGPoint(
        x: CGFloat([220, 8, 432, 120, 290][i % 5]), y: CGFloat([313, 15, 607, 175][i % 4]))
      let anchor = c.world(p, size)
      let end = p.moved(8, -21)
      c.pinch(2.4, anchor: anchor, to: end, in: size, minimum: home.z)
      precondition(c.screen(anchor, size).distance(end) < 0.001 && c.choice == nil)
      c.pinch(1 / 2.4, anchor: anchor, to: p, in: size, minimum: home.z)
      precondition(c.center.distance(home.center) < 0.001)
    }
    c.pinch(200, anchor: .zero, to: .zero, in: size, minimum: home.z)
    precondition(c.z == 1.25)
    c.pinch(0.001, anchor: .zero, to: .zero, in: size, minimum: home.z)
    precondition(c.z == home.z && layout.limited(c, size).distance(home.center) < 0.001)
    let fit = SkillLayout.fit(
      CGRect(x: 10, y: 15, width: 100, height: 100), in: CGSize(width: 250, height: 140),
      padding: CGSize(width: 20, height: 20), cap: 3)
    precondition(fit.zoom == 1 && fit.center == CGPoint(x: 60, y: 65))
    for n in g.nodes {
      c.select(n.id)
      c = layout.fitted(c, size)
      precondition(c.presented.id == n.id && c.highlight == n.id)
      if n.kind == .domain {
        let local = g.nodes.filter { $0.domain == n.id }
        for v in local {
          let point = c.screen(layout.points[v.id]!, size)
          precondition(point.x >= 22 && point.x <= 418 && point.y >= 46 && point.y <= 580, v.id)
          for w in local where v.id != w.id {
            precondition(point.distance(c.screen(layout.points[w.id]!, size)) >= 44, v.id)
          }
        }
      } else if n.leaf {
        let p = layout.points[n.id]!
        precondition(c.level == .detail && c.screen(p, size) == c.origin(size))
        let list = layout.neighbours[n.id]!
        precondition(list.first == n.parent && list.allSatisfy { g.related(n.id).contains($0) })
        var boxes = [c.origin(size).moved(0, 16).box(340, 164)]
        for id in list {
          let q = c.screen(layout.context[n.id]![id]!, size)
          let frame = q.moved(0, 14).box(184, 110)
          precondition(
            CGRect(origin: .zero, size: size).contains(frame)
              && !boxes.contains { $0.intersects(frame) }, n.id)
          boxes.append(frame)
        }
        c.z = 0.56
        precondition(c.presented == .region(n.domain) && c.choice == n.id && c.s == 0)
        c.z = home.z
        precondition(c.presented == .overview && c.highlight == n.domain)
      } else {
        precondition(c.presented == .category(n.id))
      }
    }
    c.select("rest")
    c = layout.fitted(c, size)
    precondition(c.presented == .topic("rest") && !layout.neighbours["rest"]!.contains("career"))
    for i in 650...950 {
      var mid = c
      mid.z = CGFloat(i) / 1000
      precondition(max(mid.visibility(linked: true), mid.visibility(linked: false)) > 0.5)
      precondition(mid.choice == "rest")
    }
    c.layers.grid = false
    let restored = SkillCamera.restore(try JSONEncoder().encode(c))
    precondition(c == restored)
    c.choice = "gone"
    let reset = SkillCamera.restore(try JSONEncoder().encode(c))
    precondition(reset.choice == nil && reset.presented == .overview && !reset.layers.grid)
    precondition(SkillCamera.restore(Data()) == SkillCamera())
    let oldState = Data(
      #"{"z":1,"domain":"fitness","selected":"rest","branch":"","last":"rest","layers":{"filter":"Wszystkie kompetencje","domains":["fitness"],"grid":true,"links":true,"progress":false,"labels":false}}"#
        .utf8)
    precondition(SkillCamera.migrate(oldState).presented == .topic("rest"))
    precondition(
      [1, 2, 12, 22].map { atlasCount($0, "temat", "tematy", "tematów") } == [
        "1 temat", "2 tematy", "12 tematów", "22 tematy",
      ])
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
