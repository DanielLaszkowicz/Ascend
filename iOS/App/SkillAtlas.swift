import SwiftUI

enum MapSheet: Identifiable, Equatable {
  case search, layers
  case detail(String)
  case list(String)
  var id: String { String(describing: self) }
}
@MainActor final class AtlasController: ObservableObject {
  let graph = SkillGraph.shared
  weak var canvas: SkillMap?
  @Published var snapshot = SkillCamera()
  @Published var sheet: MapSheet?
  @Published var muted = false
  @Published var matches = Set<String>()
  @Published var progress = [String: SkillProgress]()
  @Published var layers = MapLayers() {
    didSet {
      if visible {
        refresh()
        save(canvas?.camera ?? snapshot)
      }
    }
  }
  var recommendations = Set<String>()
  var visible = false
  var needsFit = true
  var storage = "ascend.atlas.v2"
  var initialSheet: MapSheet?
  #if DEBUG
    @Published var boxes = false { didSet { canvas?.setNeedsDisplay() } }
    @Published var ports = false { didSet { canvas?.setNeedsDisplay() } }
  #endif
  init() {
    #if DEBUG && targetEnvironment(simulator)
      let env = ProcessInfo.processInfo.environment
      if let key = env["ASCEND_TEST_SESSION"] {
        storage += ".test." + key
      } else if env["ASCEND_DAY_PREVIEW"] != nil {
        storage += ".preview"
      }
      if env["ASCEND_DAY_PREVIEW"] != nil, let scale = env["ATLAS_ZOOM"].flatMap(Double.init) {
        let id = env["ATLAS_NODE"] ?? "price"
        if let n = graph.byID[id] {
          snapshot.select(scale < 0.37 ? nil : scale < 0.70 ? n.domain : id)
          snapshot.z = scale
          switch env["ATLAS_SHEET"] {
          case "detail": initialSheet = .detail(id)
          case "layers": initialSheet = .layers
          case "search": initialSheet = .search
          case "progress": layers.progress = true
          case "filter": layers.filter = .available
          default: break
          }
          return
        }
      }
    #endif
    if let data = UserDefaults.standard.data(forKey: storage) {
      snapshot = SkillCamera.restore(data)
      needsFit = snapshot == SkillCamera()
    } else {
      snapshot = SkillCamera.migrate(
        UserDefaults.standard.data(
          forKey: storage.replacingOccurrences(of: "atlas.v2", with: "atlas.v1")))
    }
    layers = snapshot.layers
  }
  func update(_ j: Journal, _ p: ProgressData, _ catalog: Catalog) {
    recommendations = Set(j.rank(catalog, seed: 0).prefix(4).map(\.id))
    progress = Dictionary(
      uniqueKeysWithValues: graph.nodes.map { ($0.id, SkillProgress($0, j, p)) })
    refresh()
  }
  func refresh() {
    var ids = Set<String>()
    for n in graph.nodes where n.leaf {
      if let p = progress[n.id], layers.includes(n, p, recommendations) {
        ids.formUnion([n.id, n.parent, n.domain])
      }
    }
    if matches != ids { matches = ids }
    if let map = canvas, let id = map.camera.choice, !ids.contains(id) {
      map.home()
    }
    canvas?.setNeedsDisplay()
  }
  func save(_ c: SkillCamera) {
    var value = c
    value.layers = layers
    if value != snapshot { snapshot = value }
    if let data = try? JSONEncoder().encode(value) {
      UserDefaults.standard.set(data, forKey: storage)
    }
  }
  func focus(_ id: String) {
    guard let n = graph.byID[id] else { return }
    if !matches.contains(id) {
      layers.filter = .all
      layers.domains.insert(n.domain)
    }
    sheet = nil
    muted = false
    canvas?.visit(id)
  }
}
private struct LiveAtlas: UIViewRepresentable {
  let model: AtlasController
  func makeUIView(context: Context) -> SkillMap { SkillMap(model) }
  func updateUIView(_ uiView: SkillMap, context: Context) {}
  static func dismantleUIView(_ uiView: SkillMap, coordinator: ()) { uiView.stop() }
}

struct SkillAtlasView: View {
  @StateObject private var model = AtlasController()
  @EnvironmentObject var school: Academy
  @EnvironmentObject var player: Player
  @Environment(\.scenePhase) var phase
  private func sync() { model.update(school.journal, player.data, school.catalog) }
  private func follow() {
    guard let id = player.skillTarget, model.canvas != nil else { return }
    player.skillTarget = nil
    model.focus(id)
  }
  var body: some View {
    VStack(spacing: 0) {
      PageHeader(title: "Mapa rozwoju", magazine: true) {
        Button {
          model.sheet = .search
        } label: {
          Image(systemName: "magnifyingglass").headerIcon()
        }
        .accessibilityLabel("Szukaj kompetencji").accessibilityIdentifier("atlas-search")
        Button {
          model.sheet = .layers
        } label: {
          Image(systemName: "square.3.layers.3d").headerIcon()
        }
        .accessibilityLabel("Warstwy mapy").accessibilityIdentifier("atlas-layers")
      }
      LiveAtlas(model: model).frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay {
          GeometryReader { proxy in
            VStack(alignment: .trailing, spacing: 9) {
              if model.matches.isEmpty {
                Button("Brak wyników · Wyczyść filtry") { model.layers = MapLayers() }.buttonStyle(
                  .bordered)
              }
              Button {
                model.canvas?.recenter()
              } label: {
                Image(systemName: "scope").font(.title3).foregroundStyle(.white).frame(
                  width: 44, height: 44
                )
                .background(DS.secondary, in: Circle()).overlay(
                  Circle().stroke(.white.opacity(0.23)))
              }.accessibilityLabel("Wycentruj mapę").accessibilityIdentifier("atlas-center")
                .contextMenu {
                  Button("Cała mapa") { model.canvas?.home() }
                  if let n = model.graph.byID[model.snapshot.last] {
                    Button(n.title) { model.focus(n.id) }
                  }
                }

            }.padding(.horizontal, 16).padding(.bottom, 5)
              .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
              .offset(y: SkillLayout.scopeShift(proxy.size))
          }
        }
      panel.opacity(model.muted ? 0.7 : 1).padding(.horizontal, 16).padding(.vertical, 6)
    }.background(DS.rgb(0x08090A)).toolbar(.hidden, for: .navigationBar)
      .onAppear {
        model.visible = true
        sync()
        if let s = model.initialSheet {
          model.sheet = s
          model.initialSheet = nil
        }
        DispatchQueue.main.async { follow() }
      }
      .onChange(of: player.skillTarget) { _, _ in follow() }
      .onReceive(school.$journal) {
        if model.visible { model.update($0, player.data, school.catalog) }
      }
      .onReceive(player.$data) {
        if model.visible { model.update(school.journal, $0, school.catalog) }
      }
      .onDisappear {
        model.visible = false
        model.canvas?.stop()
      }
      .onChange(of: phase) { _, v in if v != .active { model.canvas?.settle() } }
      .sheet(item: $model.sheet) { item in
        NavigationStack {
          Group {
            switch item {
            case .search: SkillSearch(model: model, parent: "")
            case .list(let key): SkillSearch(model: model, parent: key)
            case .layers: AtlasLayers(model: model)
            case .detail(let id): SkillDetail(model: model, n: model.graph[id])
            }
          }.toolbar {
            ToolbarItem(placement: .confirmationAction) {
              Button("Gotowe") { model.sheet = nil }.accessibilityIdentifier("atlas-close")
            }
          }
        }.presentationDragIndicator(.visible)
          .onChange(of: player.path) { _, path in if !path.isEmpty { model.sheet = nil } }
      }
  }
  private var areaCount: String {
    let total = SkillGraph.domains.filter { model.matches.contains($0) }.count
    return String(total)
      + (total == 1 ? " obszar" : (2...4).contains(total) ? " obszary" : " obszarów")
  }
  private func status(_ n: Skill) -> String {
    if !n.leaf {
      let count = model.graph.nodes.filter { $0.leaf && ($0.domain == n.id || $0.parent == n.id) }
        .count
      let topics = atlasCount(count, "temat", "tematy", "tematów")
      guard n.kind == .domain else { return topics }
      return atlasCount(
        model.graph.children[n.id]?.count ?? 0, "podkategoria", "podkategorie", "podkategorii")
        + " · " + topics
    }
    guard let p = model.progress[n.id], p.count > 0 else {
      return n.topics.isEmpty ? "Mapa wiedzy" : "Misje i praktyka"
    }
    let minutes = school.catalog.courses.filter { n.courses.contains($0.id) }.reduce(0) {
      $0 + $1.minutes
    }
    return "Ukończone kursy \(p.finished)/\(p.count)" + (minutes > 0 ? " · \(minutes) min" : "")
  }
  @ViewBuilder private var panel: some View {
    let g = model.graph
    Group {
      if let id = model.snapshot.presented.id, let n = g.byID[id] {
        if model.matches.contains(id) {
          Button {
            model.sheet = n.leaf ? .detail(id) : .list(id)
          } label: {
            HStack(spacing: 14) {
              VStack(alignment: .leading, spacing: 4) {
                if n.kind != .domain {
                  Text((g[n.domain].title + (n.leaf ? " · " + g[n.parent].title : "")).uppercased())
                    .font(.caption.weight(.bold)).tracking(1.3).foregroundStyle(DS.detail)
                }
                Text(n.title).font(.title3.bold()).fixedSize(horizontal: false, vertical: true)
                Text(status(n)).font(.subheadline).foregroundStyle(DS.detail)
                if n.leaf, let ratio = model.progress[id]?.fraction {
                  ProgressView(value: ratio).tint(DS.accent).padding(.top, 3)
                }
              }.frame(maxWidth: .infinity, alignment: .leading)
              Image(systemName: "arrow.right").font(.title3.weight(.semibold)).foregroundStyle(
                .black
              )
              .frame(width: 46, height: 46).background(DS.accent, in: Circle())
            }.padding(.horizontal, 18).padding(.vertical, 10).frame(minHeight: n.leaf ? 104 : 80)
              .contentShape(Rectangle())
          }.buttonStyle(.plain).accessibilityIdentifier("atlas-open")
        } else {
          Button("Pokaż pasujące obszary") { model.canvas?.home() }.frame(
            maxWidth: .infinity, minHeight: 52)
        }
      } else {
        HStack {
          Text("Cała mapa").font(.headline)
          Spacer()
          Text(areaCount).foregroundStyle(DS.detail)
        }.padding(.horizontal, 18).frame(minHeight: 48)
      }
    }.foregroundStyle(DS.text).background(DS.secondary, in: RoundedRectangle(cornerRadius: 20))
      .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.16)))
  }
}
