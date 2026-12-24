import SwiftUI

struct SkillSearch: View {
  @ObservedObject var model: AtlasController
  @EnvironmentObject var school: Academy
  let parent: String
  @State private var query = ""
  private var results: [Skill] {
    let g = model.graph
    return g.search(query, school.catalog).filter { n in
      parent.isEmpty || n.parent == parent || n.domain == parent && n.id != parent
    }
  }
  var body: some View {
    List {
      if query.isEmpty,
        let track = school.catalog.tracks.first(where: { $0.id == SkillGraph.tracks[parent] })
      {
        NavigationLink {
          Curriculum(t: track)
        } label: {
          Label(track.title, systemImage: "books.vertical")
        }
      }
      ForEach(results) { n in
        Button {
          model.focus(n.id)
        } label: {
          HStack(spacing: 14) {
            if let img = skillArt(n.art) { EditorialIllustration(image: img, size: 54) }
            VStack(alignment: .leading, spacing: 4) {
              Text(n.title).font(.headline).foregroundStyle(DS.text)
              Text(
                n.kind == .domain
                  ? "Obszar"
                  : model.graph[n.parent].title
                    + (n.leaf && n.courses.isEmpty
                      ? n.topics.isEmpty ? " · mapa wiedzy" : " · misje" : "")
              )
              .font(.subheadline).foregroundStyle(DS.detail)
            }
            Spacer()
            Image(systemName: "arrow.up.right").font(.footnote)
          }
        }.accessibilityIdentifier("find-" + n.id)
      }
    }.overlay { if results.isEmpty { ContentUnavailableView.search(text: query) } }
      .navigationTitle(model.graph.byID[parent]?.title ?? "Kompetencje")
      .searchable(
        text: $query, placement: .navigationBarDrawer(displayMode: .always),
        prompt: "Nazwa, kurs lub słowo kluczowe")
  }
}
struct AtlasLayers: View {
  @ObservedObject var model: AtlasController
  var body: some View {
    Form {
      Section {
        Picker("Widoczność", selection: $model.layers.filter) {
          ForEach(SkillFilter.allCases, id: \.self) { f in Text(f.rawValue).tag(f) }
        }.pickerStyle(.inline)
      }
      Section("Obszary") {
        ForEach(SkillGraph.domains, id: \.self) { key in
          Toggle(
            model.graph[key].title,
            isOn: Binding(
              get: { model.layers.domains.contains(key) },
              set: { yes in
                if yes {
                  model.layers.domains.insert(key)
                } else {
                  model.layers.domains.remove(key)
                }
              }))
        }
      }
      Section("Na mapie") {
        Toggle("Powiązania między obszarami", isOn: $model.layers.links)
        Toggle("Postęp materiałów", isOn: $model.layers.progress)
        Toggle("Siatka techniczna", isOn: $model.layers.grid)
        Toggle("Dodatkowe etykiety", isOn: $model.layers.labels)
      }
      Section {
        Button("Cała mapa") {
          model.sheet = nil
          model.canvas?.home()
        }
        NavigationLink("Lista kompetencji") { SkillSearch(model: model, parent: "") }
        NavigationLink("Wszystkie tematy") {
          World().navigationDestination(for: Int.self) { i in
            if let topic = Atlas.live.topic(i) { TopicScreen(topic: topic) }
          }
        }
        NavigationLink("Postęp nauki") { StudyHistory() }
        Button("Przywróć ustawienia") { model.layers = MapLayers() }
      }
      #if DEBUG
        Section("Diagnostyka") {
          if let map = model.canvas {
            let c = map.camera
            Text(String(format: "%.2f ×   x %.1f   y %.1f", c.z, c.center.x, c.center.y))
            Text(
              "Poziom \(c.level.rawValue+1) · \(map.visible) / \(model.graph.nodes.count) węzłów · \(map.wires) linii"
            )
            Text(String(format: "Ostatnie rysowanie %.2f ms", map.drawMS))
            Toggle("Obwiednie", isOn: $model.boxes)
            Toggle("Punkty połączeń", isOn: $model.ports)
            Button("Cała mapa") {
              model.sheet = nil
              map.home()
            }
            Button("Kariera") { model.focus("career") }
            Button("Obiekcje cenowe") { model.focus("price") }
            Button("Reset kamery") {
              model.sheet = nil
              map.reset()
            }
          }
        }
      #endif
    }.navigationTitle("Warstwy").navigationBarTitleDisplayMode(.inline)
  }
}

struct SkillDetail: View {
  @ObservedObject var model: AtlasController
  @EnvironmentObject var school: Academy
  @EnvironmentObject var player: Player
  @State private var draft: DayItem?
  let n: Skill
  private var g: SkillGraph { model.graph }
  private var courses: [Course] {
    n.courses.compactMap { id in school.catalog.courses.first { $0.id == id } }
  }
  private var day: String { LocalDay.key(Date()) }
  private func edit(_ item: DayItem) {
    let existing = school.journal.book.entries[item.id]
    var row = item
    if let existing, !existing.skipped { row = school.journal.row(existing, player.data) }
    row.skillID = n.id
    draft = row
  }
  private func study(_ c: Course) {
    let r = school.journal.records[c.id]
    let step = r?.readingCompleted != true ? "read" : r?.quizStatus == true ? "finish" : "quiz"
    var item = c.activity(school.catalog.path(c), day, school.journal)
    item.id = "learn-" + step + "-" + c.id
    item.courseStep = step
    if step == "read" { item.minutes = c.minutes }
    edit(item)
  }
  private var next: Course? { courses.first { !school.journal.complete($0) } }
  private var progress: SkillProgress { SkillProgress(n, school.journal, player.data) }
  var body: some View {
    List {
      Section {
        VStack(alignment: .leading, spacing: 12) {
          if let image = skillArt(n.art) {
            EditorialIllustration(image: image, size: 140).frame(maxWidth: .infinity)
          }
          Text(n.title).font(.largeTitle.bold())
          Text(n.summary).lineSpacing(4).foregroundStyle(DS.detail)
        }
      }.listRowBackground(Color.clear).listRowInsets(EdgeInsets())
      if let c = next {
        Section("Następny krok") {
          NavigationLink {
            CourseReader(c: c, resume: true)
          } label: {
            VStack(alignment: .leading, spacing: 6) {
              Text(
                (school.journal.records[c.id]?.readingProgress ?? 0) > 0
                  ? "Kontynuuj" : "Rozpocznij naukę"
              ).font(DS.meta).foregroundStyle(DS.accent)
              Text(c.title).font(.headline)
            }
          }.accessibilityIdentifier("atlas-learn")
          Button("Dodaj kurs do Dzisiaj") { study(c) }
        }
      }
      stats
      if !courses.isEmpty {
        Section("Materiały") {
          ForEach(courses) { c in
            NavigationLink {
              CourseReader(c: c, resume: true)
            } label: {
              VStack(alignment: .leading, spacing: 5) {
                Text(c.title)
                Text((school.journal.records[c.id]?.status ?? "Rozpocznij") + " · \(c.minutes) min")
                  .font(.caption).foregroundStyle(DS.detail)
              }
            }.swipeActions {
              if !school.journal.complete(c) { Button("Zaplanuj") { study(c) }.tint(DS.accent) }
            }
          }
        }
      }
      practice
      Section("Powiązane umiejętności") {
        ForEach(g.related(n.id), id: \.self) { key in
          Button {
            model.focus(key)
          } label: {
            Label(g[key].title, systemImage: g[key].symbol)
          }
        }
      }
      Button("Pokaż na mapie") { model.focus(n.id) }
    }.navigationTitle(g[n.domain].title + " · " + g[n.parent].title).navigationBarTitleDisplayMode(
      .inline
    )
    .sheet(item: $draft) { item in
      TaskEditor(item: item, existing: school.journal.book.entries[item.id]?.skipped == false)
    }
  }
  @ViewBuilder private var stats: some View {
    let p = progress
    Section("Twój postęp") {
      if p.count > 0 {
        LabeledContent("Ukończone kursy", value: "\(p.finished) z \(p.count)")
        LabeledContent("Przeczytane materiały", value: "\(p.read)")
        LabeledContent("Ukończone rozdziały", value: "\(p.chapters)")
        LabeledContent("Podejścia do quizów", value: "\(p.attempts)")
        ForEach(courses) { c in
          if let score = p.best[c.id], let lesson: Lesson = Catalog.load(c.id) {
            LabeledContent("Najlepszy wynik · " + c.title, value: "\(score) / \(lesson.quiz.count)")
          }
        }
        LabeledContent("Wykonane ćwiczenia", value: "\(p.exercises)")
      } else {
        Text(
          n.topics.isEmpty
            ? "Temat na mapie wiedzy. Możesz zaplanować własną praktykę."
            : "Dostępne są misje programu."
        ).foregroundStyle(DS.detail)
      }
      if !n.topics.isEmpty { LabeledContent("Ukończone misje", value: "\(p.missions)") }
      if p.tasks > 0 { LabeledContent("Własna praktyka", value: "\(p.tasks)") }
      if let date = p.last {
        LabeledContent(
          "Ostatnia aktywność", value: date.formatted(date: .abbreviated, time: .omitted))
      }
    }
  }
  private var practice: some View {
    Section("Praktyka") {
      ForEach(courses) { c in
        if let lesson: Lesson = Catalog.load(c.id) {
          NavigationLink {
            ScrollView { PracticePanel(c: c, task: lesson.task).padding() }.navigationTitle(
              "Ćwiczenie")
          } label: {
            Label(
              lesson.task.title,
              systemImage: school.journal.records[c.id]?.practiced == true
                ? "checkmark.circle.fill" : "pencil")
          }
          if school.journal.records[c.id]?.practiced != true {
            Button(
              school.journal.exerciseStatus(c.id) == .planned
                ? "Zmień termin" : "Dodaj ćwiczenie do Dzisiaj"
            ) {
              edit(school.exercise(c, lesson.task, day))
            }.accessibilityIdentifier("plan-" + c.id)
          }
        }
      }
      ForEach(n.topics, id: \.self) { id in
        if let topic = Atlas.live.topic(id) {
          Button {
            model.sheet = nil
            player.show(id)
          } label: {
            Label(
              "Misja · " + topic.title,
              systemImage: player.data.completed(topic)
                ? "checkmark.circle" : player.data.ready(topic, .live) ? "flag" : "lock")
          }
        }
      }
      Button("Zaplanuj własną praktykę") {
        edit(DayItem(title: n.title, day: day, category: g[n.domain].title, notes: n.summary))
      }
    }
  }
}
