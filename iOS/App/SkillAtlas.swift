import SwiftUI

enum MapSheet: Identifiable, Equatable {
  case search, layers
  case detail(String)
  case list(String)
  case track(String)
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
  @Published var layers = MapLayers() { didSet { refresh() } }
  var recommendations = Set<String>()
  var storage = "ascend.atlas.v1"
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
        if let n = graph.byID[id], n.leaf {
          snapshot = SkillCamera(z: scale, domain: n.domain, selected: id, last: id)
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
    snapshot = SkillCamera.restore(UserDefaults.standard.data(forKey: storage))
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
    matches = ids
    canvas?.setNeedsDisplay()
    save(canvas?.camera ?? snapshot)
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
  @Environment(\.accessibilityReduceMotion) var reduced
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
      ZStack(alignment: .bottom) {
        LiveAtlas(model: model).frame(maxWidth: .infinity, maxHeight: .infinity)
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
            .background(DS.secondary, in: Circle()).overlay(Circle().stroke(.white.opacity(0.23)))
          }.accessibilityLabel("Wycentruj mapę").accessibilityIdentifier("atlas-center")
            .contextMenu {
              Button("Cała mapa") { model.canvas?.home() }
              if let n = model.graph.byID[model.snapshot.last] {
                Button(n.title) { model.focus(n.id) }
              }
            }
          panel.opacity(model.muted ? 0.62 : 1)
        }.padding(.horizontal, 16).padding(.bottom, 5)
          .animation(reduced ? nil : .easeInOut(duration: 0.23), value: model.snapshot.level)
      }
    }.background(DS.rgb(0x08090A)).toolbar(.hidden, for: .navigationBar)
      .onAppear {
        sync()
        if let s = model.initialSheet {
          model.sheet = s
          model.initialSheet = nil
        }
        DispatchQueue.main.async { follow() }
      }
      .onChange(of: player.skillTarget) { _, _ in follow() }
      .onReceive(school.$journal) { model.update($0, player.data, school.catalog) }
      .onReceive(player.$data) { model.update(school.journal, $0, school.catalog) }
      .onDisappear { model.canvas?.settle() }
      .onChange(of: phase) { _, v in if v != .active { model.canvas?.settle() } }
      .sheet(item: $model.sheet) { item in
        NavigationStack {
          Group {
            switch item {
            case .search: SkillSearch(model: model, parent: "")
            case .list(let key): SkillSearch(model: model, parent: key)
            case .layers: AtlasLayers(model: model)
            case .detail(let id): SkillDetail(model: model, n: model.graph[id])
            case .track(let id):
              if let path = school.catalog.tracks.first(where: { $0.id == id }) {
                Curriculum(t: path)
              }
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
  @ViewBuilder private var panel: some View {
    let c = model.snapshot
    let g = model.graph
    let isSkill = c.level == .detail && !c.selected.isEmpty
    let n = g[isSkill ? c.selected : c.branch.isEmpty ? c.domain : c.branch]
    let t = school.catalog.tracks.first { $0.id == SkillGraph.tracks[c.domain] }
    let radius: CGFloat = c.level == .atlas ? 16 : 22
    Group {
      if c.level != .atlas && !model.matches.contains(n.id) {
        Button("Pokaż pasujące obszary") { model.canvas?.home() }.frame(
          maxWidth: .infinity, minHeight: 52)
      } else if c.level == .atlas {
        HStack {
          Text("Cała mapa").font(.headline)
          Spacer()
          Text(areaCount).foregroundStyle(DS.detail)
        }
        .padding(.horizontal, 18).frame(minHeight: 48)
      } else {
        Button {
          if isSkill {
            model.sheet = .detail(n.id)
          } else if let t, c.branch.isEmpty {
            model.sheet = .track(t.id)
          } else {
            model.sheet = .list(n.id)
          }
        } label: {
          HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: isSkill ? 5 : 3) {
              Text(g[c.domain].title.uppercased()).font(.caption.weight(.bold)).tracking(1.7)
                .foregroundStyle(DS.detail)
              Text(isSkill || !c.branch.isEmpty ? n.title : t?.title ?? n.title)
                .font(isSkill ? .title2.bold() : .title3.bold()).fixedSize(
                  horizontal: false, vertical: true)
              if isSkill, let p = model.progress[n.id] {
                if let ratio = p.fraction {
                  Text("\(p.finished) z \(p.count) kursów").font(.subheadline).foregroundStyle(
                    DS.detail)
                  HStack(spacing: 14) {
                    ProgressView(value: ratio).tint(DS.accent)
                    Text(ratio, format: .percent.precision(.fractionLength(0))).font(
                      .subheadline.weight(.semibold))
                  }
                } else {
                  Text(n.topics.isEmpty ? "Mapa wiedzy" : "Misje i praktyka").font(.subheadline)
                    .foregroundStyle(DS.detail)
                }
              }
            }.frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "arrow.right").font(.title3.weight(.semibold)).foregroundStyle(.black)
              .frame(width: 46, height: 46).background(DS.accent, in: Circle())
          }.padding(.horizontal, 18).padding(.vertical, 10).frame(minHeight: isSkill ? 132 : 76)
            .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityIdentifier("atlas-open")
      }
    }.foregroundStyle(DS.text).background(
      DS.rgb(0x141416), in: RoundedRectangle(cornerRadius: radius)
    )
    .overlay(RoundedRectangle(cornerRadius: radius).stroke(.white.opacity(0.16)))
  }
}
