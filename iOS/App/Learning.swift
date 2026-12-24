import Foundation
import Combine

struct Track: Codable, Identifiable {
    let id, title, category, goal, art: String
    let skills: [String]
}
struct Course: Codable, Identifiable, Hashable {
    let id, title, goal, track, art, version: String
    let words, minutes, count, practice: Int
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
struct Record: Codable {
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
    var read = false
    var finished: Date?
    var attempts = [Int]()
    var assigned = false, practiced = false
    var practiceDate:Date?
    var notes = ""
    var status: String {
        if finished != nil { return attempts.isEmpty ? "Ukończono" : "Ukończono · sprawdzono wiedzę" }
        return read ? "Przeczytano" : "W trakcie"
    }
}
struct RecommendationWeights {
    var goal=30, active=25, interest=20, history=10, fit=10, explore=5, feedback=20
}
struct Journal: Codable {
    var planning:DayBook?
    var records = [String:Record]()
    var saved = Set<String>(), interests = Set<String>(), goals = Set<String>()
    var votes = [String:Int]()
    var level = "Dowolny"
    var maxMinutes = 20
    func complete(_ c:Course) -> Bool { records[c.id]?.finished != nil }
    func latest(_ list:[Course]) -> Course? {
        list.filter{records[$0.id] != nil && !complete($0)}.max{records[$0.id]!.opened < records[$1.id]!.opened}
    }
    func rank(_ catalog:Catalog, seed:Int, weights w:RecommendationWeights = .init()) -> [Course] {
        let active = latest(catalog.courses)?.track
        let recent = Set(catalog.courses.filter{saved.contains($0.id) || records[$0.id] != nil}.map(\.track))
        var firstByPath=[String:Course]()
        for course in catalog.courses where firstByPath[course.track]==nil && !complete(course) {
            firstByPath[course.track]=course
        }
        var ranked = [(Course,Int)]()
        for (i,c) in catalog.courses.enumerated() where !complete(c) && (votes[c.id] ?? 0) > -2 {
            var score = goals.contains(c.track) ? w.goal:0
            if active == c.track { score += w.active }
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
    private let defaults: UserDefaults
    let related: [String:String] = Catalog.load("links") ?? [:]
    private var key = "ascend.learning.v1"
    @Published var warning = false
    @Published var journal = Journal() {
        didSet {
            guard !warning, let bytes = try? JSONEncoder().encode(journal) else {return}
            defaults.set(bytes,forKey:key)
        }
    }
    init(defaults:UserDefaults = .standard, catalog:Catalog? = nil){
        self.defaults=defaults
        self.catalog=catalog ?? Catalog.load("index") ?? Catalog(tracks:[],courses:[],insights:[])
        #if DEBUG && targetEnvironment(simulator)
        if let scenario=ProcessInfo.processInfo.environment["ASCEND_DAY_PREVIEW"] {
            key+=".preview."+(ProcessInfo.processInfo.environment["ASCEND_TEST_SESSION"] ?? "isolated")
            if ProcessInfo.processInfo.environment["ASCEND_TEST_SESSION"]==nil || defaults.data(forKey:key)==nil {
                journal=Journal.preview(scenario)
                return
            }
        }
        else if let suite=ProcessInfo.processInfo.environment["ASCEND_TEST_SESSION"] {key+="."+suite}
        #endif
        if let bytes = defaults.data(forKey:key) {
            if let value = try? JSONDecoder().decode(Journal.self,from:bytes){journal = value}
            else {warning = true}
        }
    }
    func update(_ c: Course, _ edit: (inout Record)->Void) {
        var record = journal.records[c.id] ?? Record()
        record.migrate(to:c)
        edit(&record)
        journal.records[c.id] = record
    }
    func done(_ t:Track) -> Int { catalog.list(t.id).filter(journal.complete).count }
    func next(_ c:Course) -> Course? {
        let list = catalog.list(c.track)
        let rest = list.drop{ $0.id != c.id }.dropFirst()
        return (Array(rest)+list).first{$0.id != c.id && !journal.complete($0)}
    }
}
