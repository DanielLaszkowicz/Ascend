import Foundation
import Combine

struct Track: Codable, Identifiable {
    let id, title, category, goal, art: String
    let skills: [String]
}
struct Course: Codable, Identifiable, Hashable {
    let id, title, goal, track, art, version: String
    let words, minutes, count, practice: Int
    var prompt:String?
    let headings:[String]
    var deep: Bool { words >= 2200 }
    var level: String { deep ? "Rozszerzony" : "Podstawowy" }
}
struct Passage: Codable, Identifiable {
    let id, kind, text: String
}
struct Chapter: Codable, Identifiable {
    let id, title: String
    let blocks: [Passage]
}
struct Checkpoint: Codable {
    let prompt, explanation: String
    let options: [String]
    let correct: Set<Int>
    let chapter: Int
    func matches(_ selection:Set<Int>)->Bool {selection == correct}
}
struct Assignment: Codable {
    let title, instructions, criteria: String
    let minutes: Int
}
struct ReadingSource: Codable, Identifiable {
    let id, author, title, year, url, kind, checked: String
    let chapters: [String]
}
struct Lesson: Codable {
    let chapters: [Chapter]
    let summary: [String]
    let quiz: [Checkpoint]
    let task: Assignment
    let sources: [ReadingSource]
}
struct Catalog: Codable {
    let tracks: [Track]
    let courses: [Course]
    let insights: [String]
    static func load<T: Decodable>(_ name: String) -> T? {
        guard let url = Bundle.main.url(forResource:name,withExtension:"json",subdirectory:"Academy"),
              let data = try? Data(contentsOf:url) else { return nil }
        return try? JSONDecoder().decode(T.self,from:data)
    }
    func list(_ id:String) -> [Course] { courses.filter{$0.track == id} }
    func path(_ c:Course) -> Track? { tracks.first{$0.id == c.track} }
}
struct BookmarkPosition: Codable, Equatable {
    var chapter = "", block = ""
    var fraction = 0.0, progress = 0.0
}
struct Record: Codable, Equatable {
    var version = ""
    var start = Date(), opened = Date()
    var location = BookmarkPosition()
    var chapters = Set<String>()
    var seen: Set<String>?
    var previousScores: [String:[Int]]?
    mutating func migrate(to c:Course){
        if version != c.version && !version.isEmpty {
            var archive=previousScores ?? [:]
            archive[version]=attempts
            previousScores=archive
            attempts=archive[c.version] ?? []
        }
        version=c.version
    }
    // Older journals only held the cursor and read flag.
    var furthest:Double?
    var readDate:Date?
    var read = false
    var courseCompleted:Bool {finished != nil}
    var lastReadingPosition:BookmarkPosition {location}
    var readingCompleted:Bool {read || courseCompleted || (furthest ?? location.progress) >= 1}
    var readingProgress:Double {readingCompleted ? 1:max(0,min(0.99,furthest ?? location.progress))}
    var quizStatus:Bool {!attempts.isEmpty}
    mutating func remember(_ cursor:BookmarkPosition, completed:Bool) {
        let wasRead=readingCompleted
        let peak=readingProgress
        location=cursor
        read=wasRead || completed
        if read && readDate==nil && !wasRead {readDate=Date()}
        furthest=read ? 1:max(peak,min(0.99,cursor.progress))
    }
    mutating func restart(){
        location=BookmarkPosition();chapters=[];seen=[];furthest=0;read=false;readDate=nil;finished=nil
    }
    var finished: Date?
    var attempts = [Int]()
    var assigned = false, practiced = false
    var practiceDate:Date?
    var notes = ""
    var status: String {
        if courseCompleted {return "Ukończono"}
        if readingCompleted {return "Przeczytano"}
        return readingProgress>0 ? "W trakcie":"Rozpocznij"
    }
}
struct RecommendationWeights {
    var goal=30, active=25, interest=20, history=10, fit=10, explore=5, feedback=20
}
struct Journal: Codable, Equatable {
    var planning:DayBook?
    var impressions:[String:[Date]]?
    var articlesRead:Set<String>?
    enum ExerciseStatus {case available, planned, done}
    func exerciseStatus(_ id:String)->ExerciseStatus {
        if records[id]?.practiced==true {return .done}
        return planning?.entries["practice-"+id]?.skipped==false ? .planned:.available
    }
    func eligible(_ c:Course)->Bool {
        records[c.id]?.readingCompleted != true && (votes[c.id] ?? 0)>=0
    }
    var records = [String:Record]()
    var saved = Set<String>(), interests = Set<String>(), goals = Set<String>()
    var votes = [String:Int]()
    var level = "Dowolny"
    var maxMinutes = 20
    func complete(_ c:Course) -> Bool { records[c.id]?.finished != nil }
    func latest(_ list:[Course]) -> Course? {
        list.filter{(records[$0.id]?.readingProgress ?? 0)>0 && !complete($0) && (votes[$0.id] ?? 0) > -2}.max{records[$0.id]!.opened < records[$1.id]!.opened}
    }
    func rank(_ catalog:Catalog, seed:Int, weights w:RecommendationWeights = .init()) -> [Course] {
        let current=latest(catalog.courses)
        let active=current?.track
        let cutoff=Date().addingTimeInterval(-3*86400)
        let practicing=Set((planning?.entries.values.filter{$0.exercise && !$0.skipped && records[$0.course]?.practiced != true}.map(\.course) ?? []).compactMap{id in catalog.courses.first{$0.id==id}?.track})
        let recent = Set(catalog.courses.filter{saved.contains($0.id) || records[$0.id] != nil}.map(\.track))
        var firstByPath=[String:Course]()
        for course in catalog.courses where firstByPath[course.track]==nil && eligible(course) && course != current {
            firstByPath[course.track]=course
        }
        var ranked = [(Course,Int)]()
        for (i,c) in catalog.courses.enumerated() where eligible(c) && c != current {
            if (impressions?[c.id]?.filter{$0>cutoff}.count ?? 0)>=3 {continue}
            var score = goals.contains(c.track) ? w.goal:0
            if active == c.track { score += w.active }
            if practicing.contains(c.track) {score+=w.interest}
            if goals.contains(c.track) {score+=60}
            if interests.contains(c.track) { score += w.interest }
            if recent.contains(c.track) { score += w.history }
            if (level == "Dowolny" || c.level == level) && c.minutes <= maxMinutes { score += w.fit }
            let first = firstByPath[c.track]
            let exploration = (i*5 + seed*7 + i*seed) % max(1,w.explore+1)
            score += seed == 0 && first == c ? w.explore : exploration
            if c.track == active && first == c {score+=w.explore}
            score += (votes[c.id] ?? 0)*w.feedback
            ranked.append((c,score))
        }
        var pool = ranked.sorted{$0.1 > $1.1}.map(\.0), output = [Course]()
        while !pool.isEmpty {
            let index = pool.firstIndex{item in !output.suffix(2).contains{$0.track == item.track || $0.art == item.art}} ?? 0
            output.append(pool.remove(at:index))
        }
        return output
    }
}
@MainActor final class Academy: ObservableObject {
    let catalog: Catalog

    private var shown=Set<String>()
    func impression(_ id:String){
        guard !warning, !shown.contains(id) else{return}
        var history=journal.impressions ?? [:]
        history[id]=Array(((history[id] ?? [])+[Date()]).suffix(3))
        if mutate({$0.impressions=history}) { shown.insert(id) }
    }
    let related: [String:String] = Catalog.load("links") ?? [:]
    private var key = "ascend.learning.v1"
    enum StorageState { case missing, loaded, unreadable, unavailable, encodingFailed, writeFailed }
    @Published private(set) var storage: StorageState = .missing
    @Published private(set) var committed = Journal()
    private var original: Data?
    private var sawObject=false
    private let encode: (Journal) throws -> Data
    private let write: (Data, String) throws -> Void
    private let read: (String) throws -> Any?

    var warning: Bool { storage == .unreadable || storage == .unavailable }
    var message: String? {
        switch storage {
        case .unreadable: return "Nie udało się odczytać historii. Zapis nauki i planu jest wstrzymany."
        case .unavailable: return "Historia jest niedostępna. Ponów odczyt przed zapisem."
        case .encodingFailed, .writeFailed: return "Nie zapisano zmiany. Spróbuj ponownie."
        case .loaded, .missing: return nil
        }
    }

    // Existing SwiftUI key-path bindings also go through the commit boundary.
    var journal: Journal {
        get { committed }
        set { commit(newValue) }
    }

    init(defaults: UserDefaults = .standard, catalog: Catalog? = nil,
         encode: @escaping (Journal) throws -> Data = { try JSONEncoder().encode($0) },
         read: ((String) throws -> Any?)? = nil,
         write: ((Data, String) throws -> Void)? = nil) {
        self.encode = encode
        self.read = read ?? { defaults.object(forKey:$0) }
        self.write = write ?? { defaults.set($0,forKey:$1) }
        self.catalog = catalog ?? Catalog.load("index") ?? Catalog(tracks:[],courses:[],insights:[])
        #if DEBUG && targetEnvironment(simulator)
        let env = ProcessInfo.processInfo.environment
        if let scenario = env["ASCEND_DAY_PREVIEW"] {
            key += ".preview." + (env["ASCEND_TEST_SESSION"] ?? "isolated")
            if defaults.object(forKey:key) == nil {
                committed = Journal.preview(scenario)
                return
            }
        } else if let suite = env["ASCEND_TEST_SESSION"] { key += "." + suite }
        #endif
        reload()
    }

    func reload() {
        let object: Any?
        do { object = try read(key) }
        catch { storage = .unavailable; return }
        guard let object else {
            if sawObject { storage = .unavailable }
            else { storage = .missing }
            return
        }
        sawObject=true
        guard let data = object as? Data else { storage = .unreadable; return }
        do {
            let value = try JSONDecoder().decode(Journal.self,from:data)
            original = data
            storage = .loaded
            committed = value
        } catch { storage = .unreadable }
    }

    @discardableResult
    func commit(_ candidate: Journal) -> Bool {
        guard !warning else { return false }
        do {
            let current = try read(key)
            guard current == nil ? original == nil : (current is Data && current as? Data == original) else {
                storage = .unavailable
                return false
            }
        } catch { storage = .unavailable; return false }
        if storage == .loaded && candidate == committed {return true}
        let bytes: Data
        do { bytes = try encode(candidate) }
        catch { storage = .encodingFailed; return false }
        do {
            try write(bytes,key)
            // Detect observable refusal only. Defaults caches writes asynchronously.
            guard try read(key) as? Data == bytes else { storage = .writeFailed; return false }
        } catch { storage = .writeFailed; return false }
        sawObject=true
        original = bytes
        if storage != .loaded { storage = .loaded }
        committed = candidate
        return true
    }

    @discardableResult
    func mutate(_ edit: (inout Journal) -> Void) -> Bool {
        guard !warning else { return false }
        var candidate = committed
        edit(&candidate)
        return commit(candidate)
    }

    @discardableResult
    func update(_ c: Course, _ edit: (inout Record)->Void) -> Bool {
        mutate { candidate in
            var record = candidate.records[c.id] ?? Record()
            record.migrate(to:c)
            edit(&record)
            candidate.records[c.id] = record
        }
    }
    @Published var answerDrafts = [String:String]()
    @discardableResult
    func setPractice(_ value:Bool, for course:Course, now:Date) -> Bool {
        guard journal.records[course.id]?.practiced != value else {return false}
        return update(course) {
            $0.practiced=value
            $0.practiceDate=value ? now:nil
        }
    }

    func saveAnswer(_ text:String, for course:Course) {
        if update(course, {$0.notes=text}) {
            if answerDrafts[course.id] != nil {answerDrafts[course.id]=nil}
        } else { answerDrafts[course.id]=text }
    }
    func done(_ t:Track) -> Int { catalog.list(t.id).filter(journal.complete).count }
    func next(_ c:Course) -> Course? {
        let list = catalog.list(c.track)
        let rest = list.drop{ $0.id != c.id }.dropFirst()
        return (Array(rest)+list).first{$0.id != c.id && !journal.complete($0)}
    }
}
