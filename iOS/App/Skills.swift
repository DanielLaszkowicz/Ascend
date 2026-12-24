import Foundation

enum SkillKind: String { case domain, branch, skill, subskill, milestone }
struct Skill: Identifiable {
  let id: String, parent: String, domain: String, title: String, art: String, symbol: String,
    summary: String
  let kind: SkillKind
  var courses: [String], topics: [Int], links: [String]
  var leaf: Bool { kind != .branch && kind != .domain }
}
struct SkillGraph {
  static let shared = SkillGraph()
  static let domains = ["look", "style", "career", "fitness", "social"]
  static let tracks = [
    "look": "hair", "style": "style", "career": "sales", "fitness": "lift", "social": "talk",
  ]
  let nodes: [Skill], byID: [String: Skill], children: [String: [String]]
  subscript(_ id: String) -> Skill { byID[id]! }
  func related(_ id: String) -> [String] {
    let n = self[id]
    var result = [String]()
    for x in n.links + [n.parent] + nodes.filter({ $0.links.contains(id) }).map(\.id)
    where !x.isEmpty && !result.contains(x) { result.append(x) }
    return result
  }
  func search(_ query: String, _ catalog: Catalog) -> [Skill] {
    func fold(_ s: String) -> String {
      s.lowercased().replacingOccurrences(of: "ł", with: "l").folding(
        options: .diacriticInsensitive, locale: Locale(identifier: "pl_PL"))
    }
    let q = fold(query.trimmingCharacters(in: .whitespaces))
    if q.isEmpty { return nodes }
    var direct = [Skill]()
    var extra = [Skill]()
    for n in nodes {
      if fold(n.title).contains(q) {
        direct.append(n)
        continue
      }
      let synonyms = [
        "price": "cena koszt drogo rabat zastrzeżenia obiekcje", "hair": "fryzura uczesanie włosy",
        "fitness": "siłownia ćwiczenia sport", "sales": "handel sprzedaż sprzedawać klient",
        "negotiate": "negocjowanie targowanie", "nutrition": "dieta jedzenie",
        "social": "związki kontakty znajomi", "career": "praca zawód", "look": "uroda wizerunek",
        "style": "ubrania moda", "listen": "aktywne słuchanie",
      ]
      let words = n.courses.compactMap { id in catalog.courses.first { $0.id == id }?.title }
        .joined(separator: " ")
      if fold(n.summary + " " + n.id + " " + words + " " + (synonyms[n.id] ?? "")).contains(q) {
        extra.append(n)
      }
    }
    return direct + extra
  }
  init() {
    var list = [Skill]()
    var children = [String: [String]]()
    var domain = ""
    var branch = ""
    for line in Self.manifest.split(separator: "\n") {
      let fields = String(line).components(separatedBy: "|") + ["", "", ""]
      let raw = fields[0]
      let id = String(raw.drop(while: { "#>+*".contains($0) }))
      let kind: SkillKind =
        raw.first == "#"
        ? .domain
        : raw.first == ">"
          ? .branch : raw.first == "+" ? .subskill : raw.first == "*" ? .milestone : .skill
      if kind == .domain { domain = id }
      if kind == .branch { branch = id }
      let parent = kind == .domain ? "" : kind == .branch ? domain : branch
      children[parent, default: []].append(id)
      func ids(_ i: Int) -> [String] { fields[i].split(separator: " ").map(String.init) }
      list.append(
        Skill(
          id: id, parent: parent, domain: domain, title: fields[1], art: fields[2],
          symbol: fields[3], summary: fields[4], kind: kind, courses: ids(5),
          topics: ids(6).compactMap { Int($0) }, links: ids(7)))
    }
    for i in list.indices.reversed() where !list[i].leaf {
      let group = list.filter { $0.parent == list[i].id }
      list[i].courses = Array(Set(group.flatMap(\.courses))).sorted()
      list[i].topics = Array(Set(group.flatMap(\.topics))).sorted()
    }
    nodes = list
    byID = Dictionary(uniqueKeysWithValues: list.map { ($0.id, $0) })
    self.children = children
  }
  // ID | label | illustration | symbol | objective | courses | legacy topics | connections in display order
  static let manifest = """
    #career|Kariera|atlas-case|briefcase|Rozwijaj rozmowę z klientem od pierwszego pytania po wspólne ustalenia.
    >sales|Sprzedaż|kariera-mikrofon|mic|Rozpoznaj potrzeby kupującego i przedstaw mu konkretne warianty.|||negotiate listen
    opening|Otwarcie rozmowy|kariera-telefon|phone|Przedstaw się, podaj powód kontaktu i ustal czas rozmowy. Pierwsze wrażenie buduje konkret.|sales2 talk1|12 41|voice needs
    needs|Badanie potrzeb|kariera-notatnik|list.bullet|Ustal, z czego klient korzysta teraz i co chce poprawić.|sales1 sales3 sales4|25 53|spin listen value
    +spin|Pytania SPIN|kariera-ksiazki|questionmark.bubble|Połącz pytania o sytuację, problem, konsekwencje i korzyści.|sales4|26|needs questions
    value|Prezentacja wartości|kariera-laptop|chart.bar|Przelicz różnicę między ofertami na wynik ważny dla klienta.|sales5 sales6|28 42|needs price argue
    price|Obiekcje cenowe|atlas-price|tag|Gdy słyszysz „za drogo”, zapytaj, z czym klient porównuje cenę. Odróżnij limit budżetu od wątpliwości co do wartości oferty.|sales7 sales5 sales6|38|sales negotiate listen social value needs
    close|Domykanie|kariera-negocjacje|checkmark.circle|Sprawdź gotowość do decyzji i ustal kolejny krok bez presji.|sales8 sales10|54|agreement trust
    cross|Cross-selling|kariera-dialog|square.stack|Zanim zaproponujesz produkt uzupełniający, potwierdź drugą potrzebę.|sales9||needs upsell
    upsell|Upselling|kariera-megafon|arrow.up.right|Pokaż, kiedy dopłata do wyższego wariantu daje klientowi korzyść.|sales9||value price
    >negotiate|Negocjacje|atlas-scales|scalemass|Ustal granice, alternatywy i kryteria dobrego porozumienia.|||listen agreement
    prepare|Przygotowanie|kariera-notatnik|pencil|Spisz cel rozmowy, minimum oraz warunki odejścia od stołu.||59 64 65|batna agreement
    batna|BATNA|kariera-strategia|arrow.triangle.branch|Określ najlepszą realną alternatywę, jeśli nie dojdzie do umowy.|||prepare concessions
    anchor|Kotwiczenie|atlas-price|number|Porównaj pierwszą podaną kwotę z niezależnym punktem odniesienia.||63|price batna
    concessions|Ustępstwa|kariera-dialog|arrow.left.arrow.right|Przed zmianą warunków uzgodnij, co otrzymasz w zamian.|||agreement batna
    argue|Argumentacja|kariera-ksiazki|text.quote|Połącz tezę z dowodem i przykładem z życia klienta.|sales5 sales6|57|value story
    agreement|Porozumienie|kariera-negocjacje|checkmark|Podsumuj uzgodnione warunki i potwierdź terminy z drugą stroną.|sales8 talk4||trust close
    >communication|Komunikacja|kariera-sluchawki|headphones|Pracuj nad głosem, precyzją wypowiedzi i prezentacją zawodową.|||listen social
    voice|Modulacja głosu|kariera-mikrofon|waveform|Nagraj wypowiedź i sprawdź akcenty oraz tempo mówienia.|sales2|3|opening paraphrase
    story|Storytelling|kariera-maszyna|text.book.closed|Opowiedz o problemie, swojej decyzji i mierzalnym wyniku.||62 71|argue interview
    network|Networking|kariera-kawa|person.2|Zaproponuj rozmowę o konkretnym projekcie i wróć do ustaleń.||77|social brand
    brand|Marka osobista|kariera-laptop|person.crop.square|Zbuduj spójną wizytówkę na LinkedIn i serię przykładów pracy.||24 31 32 40 43 44 67 69 70 72 73 75|network portrait
    *interview|Rozmowa o pracę|atlas-case|briefcase|Dopasuj przykłady wyników do roli i przygotuj pytania rekrutacyjne.||60 74 78|story prepare
    b2b|Sprzedaż B2B|kariera-telefon|building.2|Rozpoznaj decydenta, użytkownika i proces zakupowy w firmie, także w SaaS i fintech.|sales1||needs negotiate
    #look|Wygląd|wyglad-aparat|camera|Sprawdź, jak codzienna rutyna wpływa na wygląd w ruchu i na zdjęciach.
    >hair|Włosy|wyglad-wlosy|comb|Dopasuj cięcie i sposób suszenia do naturalnego kierunku włosów.
    texture|Struktura włosów|wyglad-grzebien|water.waves|Po wyschnięciu porównaj skręt nad czołem i na karku.|hair1||direction cut
    +direction|Kierunek wzrostu|wyglad-lusterko|arrow.up.forward|Zlokalizuj wir i sprawdź, gdzie naturalnie powstaje przedziałek.|hair1|7|dry cut
    cut|Dobór fryzury|wyglad-nozyczki|scissors|Porównaj długość boków i objętość góry z dwóch perspektyw.|hair2||barber portrait
    dry|Modelowanie|wyglad-suszarka|wind|Wypróbuj dwa kierunki suszenia i porównaj uniesienie u nasady.|hair4|13|cosmetics direction
    cosmetics|Stylizacja|wyglad-pomada|drop|Porównaj mat i połysk przy tej samej ilości produktu.|hair5||dry
    barber|U fryzjera|wyglad-portret|bubble.left|Przygotuj zdjęcia z przodu i z boku oraz określ czas na poranne układanie.|hair3||cut questions
    >care|Pielęgnacja|wyglad-krem|drop|Zbuduj krótką rutynę, którą potrafisz regularnie powtarzać.
    skin|Podstawy pielęgnacji|wyglad-serum|sun.max|Zapisz kolejność oczyszczania, nawilżania i ochrony przeciwsłonecznej.||6|groom light
    groom|Grooming|wyglad-maszynka|scissors|Przygotuj zestaw do zarostu, brwi i higieny dłoni.||8 14 52|skin scent
    smile|Uśmiech|wyglad-zgryz|face.smiling|Zapisz pytania o komfort zgryzu do omówienia ze stomatologiem.||18 36 58|consult voice
    consult|Konsultacja|wyglad-konsultacja|list.clipboard|Przygotuj pytania o wskazania, ryzyko, alternatywy i opiekę po zabiegu.||34 35 55 56 61 66|smile
    >photo|Fotogeniczność|wyglad-obiektyw|camera|Odtwórz warunki zdjęcia i zmieniaj jeden parametr naraz.
    perspective|Perspektywa|wyglad-okulary|viewfinder|Porównaj dwa dystanse od obiektywu po wyrównaniu wielkości twarzy.||19|light portrait
    light|Oświetlenie|kariera-lampa|lightbulb|Przesuń się względem okna i sprawdź położenie cieni.||19|perspective
    *portrait|Kadrowanie|wyglad-aparat|camera|Powtórz portret i porównaj kadr z ujęciem wyjściowym.||1 22 37|posture brand profile
    posture|Postawa|wyglad-portret|figure.stand|Nagraj kilka kroków i obejrzyj ustawienie ramion.||11|mobility portrait
    #style|Styl|styl-sweter|tshirt|Zbuduj garderobę z rzeczy, które pasują do codziennych sytuacji.
    >basics|Fundamenty|styl-wieszak|hanger|Naucz się oceniać krój, kolor i materiał.
    fit|Dopasowanie|styl-koszula|ruler|Sprawdź położenie szwów przy opuszczonych i uniesionych rękach.|style1|10|shirt ratio
    ratio|Proporcje|styl-jeansy|rectangle.split.2x1|Porównaj dwie długości nogawki z tą samą parą butów.|style2||pants shoes
    colors|Kolorystyka|styl-szalik|paintpalette|Zestaw dwa odcienie przy twarzy w dziennym świetle.|style3|33|fabric cut
    fabric|Materiały i faktury|styl-sweter|square.grid.3x3|Porównaj splot i połysk dzianiny z gładką koszulą.|style3||colors knit
    >closet|Garderoba|styl-kurtka|tshirt|Oceń każdą część zestawu również w ruchu.
    shirt|Koszule|styl-koszula|tshirt|Sprawdź kołnierzyk i mankiet pod marynarką.|style1||fit work
    pants|Spodnie|styl-pasek|ruler|Obejrzyj załamanie nogawki z przodu i z boku.|style2||ratio
    knit|Swetry|styl-sweter|square.stack|Załóż płaszcz na sweter i sprawdź zakres ruchu barków.|style5||fabric casual
    shoes|Obuwie|styl-mokasyn|shoe|Dobierz kształt buta do szerokości nogawki.||49|pants casual
    accessories|Dodatki|styl-zegarek|watch.analog|Zbuduj zestaw wokół jednego detalu z własnej szafy.||68|elegance scent
    +scent|Zapach|styl-perfumy|wind|Sprawdź intensywność zapachu przy zwykłym dystansie rozmowy.||15 50|accessories groom
    >outfits|Zestawy|styl-marynarka|suitcase|Przećwicz dopasowanie formalności ubioru do okazji.
    casual|Smart casual|styl-sneakers|shoe|Zmień jeden formalny element zestawu na swobodniejszy.|style5|20|work shoes
    work|Business casual|styl-teczka|briefcase|Dobierz zestaw do spotkania i charakteru pracy.|style4|49|interview shirt
    elegance|Klasyczna elegancja|styl-spinki|diamond|Skoordynuj stopień formalności butów i dodatków.||9|accessories work
    *capsule|Szafa kapsułowa|styl-wieszak|hanger|Zaplanuj tydzień zestawów i policz koszt jednego założenia.|style4|2 51|work casual
    #fitness|Forma|forma-hantel|dumbbell|Połącz plan wysiłku z posiłkami i czasem na odpoczynek.
    >training|Trening|forma-kettlebell|dumbbell|Dobierz technikę i obciążenie do obecnych możliwości.
    strength|Trening siłowy|forma-talerz|dumbbell|Zapisz podstawowe wzorce ruchu w pierwszym tygodniu.|lift1||technique plan
    technique|Technika ćwiczeń|forma-mata|figure.strengthtraining.traditional|Powtórz ruch w kontrolowanym tempie i porównaj powtórzenia.|lift2||mobility load
    plan|Plan treningu|kariera-notatnik|calendar|Wybierz stałe dni i wariant na krótszą sesję.|lift1 lift5|16|rest strength
    *load|Progresja obciążenia|forma-hantel|chart.line.uptrend.xyaxis|Porównaj zapas powtórzeń przed decyzją o dołożeniu ciężaru.|lift3 lift4||fatigue technique
    mobility|Mobilność|forma-skakanka|figure.flexibility|Sprawdź wygodny zakres ruchu przy rozgrzewce.|lift2||posture
    >nutrition|Odżywianie|forma-jablko|fork.knife|Zaplanuj jedzenie na dni pracy i treningu.
    energy|Bilans energii|forma-bidon|bolt|Porównaj tygodniowy rytm posiłków z zapotrzebowaniem energetycznym.||39|mass meals
    protein|Białko|forma-ryz|fork.knife|Wskaż źródło białka w każdym z zaplanowanych posiłków.||27|meals mass
    meals|Plan posiłków|kariera-notatnik|basket|Wybierz dwie przenośne opcje na przerwę w pracy.||5 27|protein energy
    mass|Budowanie masy|forma-hantel|scalemass|Obserwuj trend masy i wyniki treningowe w dłuższym okresie.|||energy load
    >recovery|Regeneracja|forma-sluchawki|moon|Powiąż odpoczynek z tygodniowym obciążeniem.
    sleep|Sen|forma-sen|bed.double|Prześledź porę wstawania i komfort snu przez kilka dni.||4 17|rest fatigue
    rest|Odpoczynek|forma-mata|pause.circle|Uwzględnij czas wolny między trudnymi sesjami.||16|plan sleep
    fatigue|Ocena zmęczenia|kariera-stoper|gauge.medium|Porównaj odczuwany wysiłek przy podobnym obciążeniu.|lift5|39|load sleep
    #social|Relacje|relacje-kawa|person.2|Ćwicz uważną rozmowę i jasne wyrażanie granic.
    >conversation|Rozmowa|relacje-rozmowa|bubble.left|Daj rozmówcy miejsce na odpowiedź i sprawdź, co usłyszałeś.
    listen|Słuchanie|kariera-sluchawki|ear|Aktywne słuchanie zaczyna się od pauzy. Sprawdź własnymi słowami sens wypowiedzi rozmówcy.|sales3 talk2||paraphrase questions negotiate sales communication trust
    +paraphrase|Parafrazowanie|kariera-dialog|quote.bubble|Oddaj sens wypowiedzi i poproś o korektę.|talk2 sales3||listen needs
    questions|Zadawanie pytań|relacje-wiadomosc|questionmark.bubble|Zamień serię zamkniętych pytań na jedno otwarte.|talk2 sales4||listen spin
    smalltalk|Small talk|relacje-kawa|cup.and.saucer|Nawiąż do wspólnej sytuacji i pozwól rozmowie się rozwinąć.|talk1|30 45|opening invite
    opinion|Wyrażanie opinii|relacje-mikrofon|text.bubble|Oddziel obserwację od własnej oceny sytuacji.|talk5||assertive empathy
    >emotion|Emocje|relacje-profil|heart|Zwróć uwagę na reakcję przed udzieleniem odpowiedzi.
    recognize|Rozpoznawanie emocji|wyglad-oko|face.smiling|Nazwij własne odczucie i sprawdź, co je wywołało.|||empathy regulate
    empathy|Empatia|relacje-kawa|heart|Zapytaj, jak druga osoba zrozumiała sytuację.|talk2||listen conflict
    regulate|Samoregulacja|forma-sen|pause|Zaproponuj przerwę i ustal czas powrotu do trudnej rozmowy.|talk4||conflict recognize
    >bonds|Znajomości|relacje-wiadomosc|person.2|Buduj zaufanie przez konkretne ustalenia i ich dotrzymywanie.
    assertive|Asertywność|relacje-mikrofon|hand.raised|Przećwicz krótką odmowę bez wymówek.|talk3||boundaries opinion
    trust|Budowanie zaufania|relacje-rozmowa|checkmark|Wróć do wspólnego ustalenia w umówionym terminie.||48|agreement listen
    conflict|Rozmowa po konflikcie|kariera-dialog|bubble.left.and.bubble.right|Nazwij skutek wydarzenia i zaproponuj sposób naprawy.|talk4 talk5||regulate trust
    boundaries|Granice|relacje-profil|hand.raised|Powiedz, na co masz ochotę, i przyjmij odmowę drugiej osoby.|talk3|21 47|assertive invite
    invite|Zaproszenie|relacje-kawa|paperplane|Zaproponuj konkretny termin i daj przestrzeń na odpowiedź.|talk1|29 46|smalltalk boundaries
    profile|Profil randkowy|relacje-kamera|camera|Wybierz zdjęcia i opis pokazujące rzeczywiste zainteresowania.||23 76|portrait invite
    """
}

struct SkillProgress {
  let count: Int, finished: Int, read: Int, chapters: Int, exercises: Int, attempts: Int
  let best: [String: Int], missions: Int, tasks: Int, last: Date?, started: Bool
  let experiences: [UUID] = []  // reserved for a future experience log
  var fraction: Double? { count > 0 ? Double(finished) / Double(count) : nil }
  init(_ n: Skill, _ j: Journal, _ p: ProgressData, _ a: Atlas = .live) {
    let records = n.courses.compactMap { j.records[$0] }
    count = n.courses.count
    finished = records.filter(\.courseCompleted).count
    read = records.filter(\.readingCompleted).count
    chapters = records.reduce(0) { $0 + $1.chapters.count }
    exercises = records.filter(\.practiced).count
    attempts = records.reduce(0) { $0 + $1.attempts.count }
    best = Dictionary(
      uniqueKeysWithValues: n.courses.compactMap { id in
        j.records[id]?.attempts.max().map { (id, $0) }
      })
    let dates = Set(n.topics.flatMap { a.topic($0)?.steps.map(\.id) ?? [] }).compactMap {
      p.done[$0]
    }.map(LocalDay.date)
    missions = dates.count
    let practice = j.book.entries.values.filter {
      $0.skillID == n.id && $0.course.isEmpty && $0.mission == nil && !$0.skipped
    }.compactMap(\.completed)
    tasks = practice.count
    last =
      (dates + practice
      + records.flatMap {
        [$0.opened, $0.practiceDate, $0.finished, $0.readDate].compactMap { $0 }
      }).max()
    started =
      records.contains {
        $0.readingProgress > 0 || $0.practiced || $0.quizStatus || !$0.chapters.isEmpty
      } || !dates.isEmpty || !practice.isEmpty
  }
}
enum SkillFilter: String, Codable, CaseIterable {
  case all = "Wszystkie kompetencje"
  case begun = "Rozpoczęte"
  case completed = "Ukończone materiały"
  case available = "Dostępne do nauki"
  case recommended = "Rekomendowane"
}
struct MapLayers: Codable, Equatable {
  var domains = Set(SkillGraph.domains)
  var filter = SkillFilter.all
  var grid = true, links = true, progress = false, labels = false
  func includes(_ node: Skill, _ p: SkillProgress, _ picks: Set<String>) -> Bool {
    guard domains.contains(node.domain) else { return false }
    switch filter {
    case .all: return true
    case .begun: return p.started
    case .completed: return p.finished > 0 || p.missions > 0 || p.exercises > 0 || p.tasks > 0
    case .available: return p.count > p.finished
    case .recommended: return !picks.isDisjoint(with: node.courses)
    }
  }
}
