import Security
import Foundation

struct Mission: Codable, Identifiable {
    let id: String
    let title: String
    let body: String
}
struct Topic: Codable, Identifiable {
    let id: Int
    let area: String
    let title: String
    let requires: [Int]
    let week: Int
    let mins: Int
    let steps: [Mission]
    let cards, products: [String]
}
struct Resource: Decodable, Identifiable {
    let id: String
    let area:String?
    let title, name, brand, body, summary, why, test, action, caution, url: String?
    let blockTitle, teaser, layout:String?
    let illustrationId, category, subcategory: String?
    let tags: [String]?
    let sources: [String]?
    var label: String { title ?? [brand,name].compactMap{$0}.joined(separator:" ") }
}
struct Atlas: Decodable {
    let topics: [Topic]
    let products, cards, sources: [Resource]
    static let live: Atlas = {
        guard let url = Bundle.main.url(forResource:"base",withExtension:"json"),
              let data = try? Data(contentsOf:url), let atlas = try? JSONDecoder().decode(Atlas.self,from:data)
        else { return Atlas(topics:[],products:[],cards:[],sources:[]) }
        return atlas
    }()
    func topic(_ id:Int) -> Topic? { topics.first{$0.id == id} }
    func parent(_ id:String) -> Topic? { topics.first{$0.steps.contains(where:{$0.id == id})} }
}
struct ProgressData: Codable {
    var start = key(Date())
    var done: [String:String] = [:]
    var agenda: [String:[String]] = [:]
    var target: Int?
    var notes: [String:String] = [:]
    static func key(_ date:Date) -> String {
        let c = Calendar(identifier:.gregorian).dateComponents(in:.current,from:date)
        return String(format:"%04d-%02d-%02d",c.year!,c.month!,c.day!)
    }
    func week(_ date:Date) -> Int {
        let cal = Calendar(identifier:.gregorian)
        let d = start.split(separator:"-").compactMap{Int($0)}
        guard d.count==3, let first=cal.date(from:DateComponents(year:d[0],month:d[1],day:d[2])) else{return 1}
        return min(26,max(1,(cal.dateComponents([.day],from:first,to:cal.startOfDay(for:date)).day ?? 0)/7+1))
    }
    var xp: Int { done.count*10 }
    func completed(_ t:Topic)->Bool { t.steps.allSatisfy{done[$0.id] != nil} }
    func ready(_ t:Topic,_ a:Atlas)->Bool { t.requires.allSatisfy{a.topic($0).map(completed) == true} }
    func route(_ a:Atlas)->[Topic] {
        var path=[Topic](),seen=Set<Int>()
        func visit(_ id:Int) {
            guard seen.insert(id).inserted,let t=a.topic(id), !completed(t) else{return}
            t.requires.forEach(visit)
            path.append(t)
        }
        if let target { visit(target) }
        return path
    }
    func hasMissingMissions(_ day:String, atlas:Atlas) -> Bool {
        agenda[day]?.contains { atlas.parent($0) == nil } == true
    }
    func tasks(_ a:Atlas,_ date:Date)->[Mission] {
        if let ids=agenda[Self.key(date)] {
            var seen=Set<String>()
            return ids.filter{seen.insert($0).inserted}.compactMap{id in a.parent(id)?.steps.first{$0.id==id}}
        }
        let w=week(date)
        let pool=a.topics.filter{!completed($0) && ready($0,a)}
        let ordered=pool.filter{$0.week==w}+pool.filter{$0.week<w}
        var todo=ordered.isEmpty ? Array(pool.prefix(1)) : ordered
        // Rotate unfinished steps when another unlocked topic is available.
        // Already frozen agendas and the explicit target keep precedence.
        if let yesterday=Calendar.current.date(byAdding:.day,value:-1,to:date),
           let ids=agenda[Self.key(yesterday)],!ids.isEmpty {
            let recent=Set(ids)
            let repeated=Set(todo.filter{topic in topic.steps.contains{recent.contains($0.id) && done[$0.id]==nil}}.map(\.id))
            let fresh=todo.filter{!repeated.contains($0.id)}
            if fresh.isEmpty,let last=ids.first,let pos=todo.firstIndex(where:{topic in topic.steps.contains{$0.id==last}}) {
                // A stalled week gets one rotating step instead of the same three obligations.
                todo=[todo[(pos+1)%todo.count]]
            } else {
                todo=fresh+todo.filter{repeated.contains($0.id)}
            }
        }
        if let t=route(a).first { todo.removeAll{$0.id==t.id};todo.insert(t,at:0) }
        return todo.prefix(3).compactMap{t in t.steps.first{done[$0.id]==nil}}
    }
    mutating func freeze(_ atlas:Atlas,_ date:Date) {
        let today=Self.key(date)
        if agenda[today]==nil { agenda[today]=tasks(atlas,date).map{$0.id} }
    }
    mutating func mark(_ id:String, _ value:Bool,_ a:Atlas,_ date:Date){
        guard let topic=a.parent(id), (done[id] != nil) != value else{return}
        freeze(a,date)
        if value {
            guard ready(topic,a),topic.steps.first(where:{done[$0.id]==nil})?.id==id else{return}
            done[id]=Self.key(date)
        } else {done.removeValue(forKey:id)}
    }
    mutating func loadWeb(_ data:Data,_ a:Atlas) throws {
        struct Export: Decodable { let done:[String:String]; let start:String;let targetSkill:Int? }
        let web=try JSONDecoder().decode(Export.self,from:data)
        for (id,stamp) in web.done where a.parent(id) != nil { done[id]=stamp }
        if target==nil {target=web.targetSkill.flatMap{a.topic($0)?.id}}
        if web.start.count==10 {start=min(web.start,start)}
        agenda=[:]
    }
}
enum Disk {
    static func edit(at folder:URL, _ update:(inout ProgressData)throws->Void)throws->ProgressData {
        let lockURL=folder.appendingPathComponent("ascend.lock")
        let fd=open(lockURL.path,O_CREAT | O_RDWR,0o600)
        guard fd>=0 else{throw CocoaError(.fileWriteUnknown)}
        defer{close(fd)}
        guard flock(fd,LOCK_EX)==0 else{throw CocoaError(.fileWriteUnknown)}
        defer{flock(fd,LOCK_UN)}
        let file=folder.appendingPathComponent("progress-v1.json")
        let previous=FileManager.default.fileExists(atPath:file.path) ? try Data(contentsOf:file):nil
        var state=try previous.map{try JSONDecoder().decode(ProgressData.self,from:$0)} ?? ProgressData()
        try update(&state)
        let encoder=JSONEncoder()
        encoder.outputFormatting=[.sortedKeys]
        let bytes=try encoder.encode(state)
        if bytes != previous {try bytes.write(to:file,options:.atomic)}
        return state
    }
    #if os(iOS)
    static func run(_ update:(inout ProgressData)throws->Void = {_ in})throws->ProgressData{
        var account="local-v1"
        #if DEBUG && targetEnvironment(simulator)
        if let session = ProcessInfo.processInfo.environment["ASCEND_TEST_SESSION"] {
            account += ".test."+session
        }
        #endif
        let query:[String:Any] = [
            kSecClass as String:kSecClassGenericPassword,
            kSecAttrService as String:"pl.danny.ascending947.progress",
            kSecAttrAccount as String:account,
            kSecAttrAccessGroup as String:"7SZL2RW8J2.pl.danny.ascending947.shared"
        ]
        return try retryRevision {
            var read=query
            read[kSecReturnData as String]=true
            read[kSecReturnAttributes as String]=true
            var result:CFTypeRef?
            let status=SecItemCopyMatching(read as CFDictionary,&result)
            guard status==errSecSuccess || status==errSecItemNotFound else {
                throw NSError(domain:NSOSStatusErrorDomain,code:Int(status))
            }
            let record=result as? [String:Any]
            let previous=record?[kSecValueData as String] as? Data
            let revision=record?[kSecAttrGeneric as String] as? Data
            if status==errSecSuccess && (previous==nil || revision==nil) {throw CocoaError(.fileReadCorruptFile)}
            var data=try previous.map{try JSONDecoder().decode(ProgressData.self,from:$0)} ?? ProgressData()
            try update(&data)
            data.freeze(.live,Date())
            let encoder=JSONEncoder()
            encoder.outputFormatting=[.sortedKeys]
            let bytes=try encoder.encode(data)
            if bytes==previous {return data}
            let changes:[String:Any]=[kSecValueData as String:bytes,kSecAttrGeneric as String:Data(UUID().uuidString.utf8)]
            let saved:OSStatus
            if let revision {
                var match=query
                match[kSecAttrGeneric as String]=revision
                saved=SecItemUpdate(match as CFDictionary,changes as CFDictionary)
            } else {
                var add=query.merging(changes){_,value in value}
                add[kSecAttrAccessible as String]=kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
                saved=SecItemAdd(add as CFDictionary,nil)
            }
            if saved==errSecSuccess {return data}
            if saved != errSecDuplicateItem && saved != errSecItemNotFound {
                throw NSError(domain:NSOSStatusErrorDomain,code:Int(saved))
            }
            return nil
        }
    }
    #endif

    // Only a revision conflict permits another full read, edit and conditional save.
    static func retryRevision(_ attempt: () throws -> ProgressData?) throws -> ProgressData {
        for _ in 0..<4 {
            if let result=try attempt() {return result}
        }
        throw CocoaError(.fileWriteUnknown)
    }
}

struct Activity {
    let counts: [Int]
    let streak: Int
    var weeklyXP: Int { counts.reduce(0,+)*10 }
    init(_ progress: ProgressData, at date: Date) {
        let calendar = Calendar(identifier: .gregorian)
        let history = Dictionary(grouping: progress.done.values, by: { $0 })
        func count(_ ago: Int) -> Int {
            guard let day = calendar.date(byAdding: .day, value: -ago, to: date) else { return 0 }
            return history[ProgressData.key(day)]?.count ?? 0
        }
        counts = (0...6).reversed().map(count)
        let start = count(0) == 0 ? 1 : 0
        var n = 0
        while n < history.count && count(start+n) > 0 { n += 1 }
        streak = n
    }
}
extension ProgressData {
    @discardableResult
    mutating func checkFromWidget(_ id:String, value:Bool, day:String, atlas:Atlas, now:Date) -> Bool {
        guard day == Self.key(now), tasks(atlas,now).contains(where:{$0.id == id}),
              done[id] == nil || done[id] == day else {return false}
        mark(id,value,atlas,now)
        return (done[id] != nil) == value
    }
}

extension ProgressData {
    func focus(_ atlas: Atlas, _ date: Date) -> Topic? {
        if let next = route(atlas).first { return next }
        guard let item = tasks(atlas,date).first(where:{done[$0.id] == nil}) else { return nil }
        return atlas.parent(item.id)
    }
}

extension Atlas {
    func tiers(in area:String) -> [[Topic]] {
        let local = topics.filter{$0.area == area}
        var remaining = Set(local.map(\.id))
        var rows = [[Topic]]()
        while !remaining.isEmpty {
            let ready = local.filter{remaining.contains($0.id) && remaining.isDisjoint(with:$0.requires)}
            if ready.isEmpty { break }
            rows.append(ready)
            remaining.subtract(ready.map(\.id))
        }
        return rows
    }
}

// A widget sees Atlas progress only. Journal entries never participate in these counts.
struct MissionSummary {
    enum State { case unavailable, empty, active, complete }
    let state: State
    let rows: [Mission]
    let next: Mission?
    let goal: Topic?
    let goalStep: Mission?
    let lockTopic: Int?

    init(_ progress: ProgressData, _ atlas: Atlas, _ date: Date, error: Bool = false) {
        let invalid = error || atlas.topics.isEmpty || progress.hasMissingMissions(ProgressData.key(date),atlas:atlas)
        rows = invalid ? [] : progress.tasks(atlas,date)
        next = rows.first { progress.done[$0.id] == nil }
        state = invalid ? .unavailable : rows.isEmpty ? .empty : next == nil ? .complete : .active
        goal = invalid ? nil : progress.focus(atlas,date)
        goalStep = goal?.steps.first { progress.done[$0.id] == nil }
        lockTopic = next.flatMap { atlas.parent($0.id)?.id }
    }

    var title: String {
        switch state {
        case .unavailable: return "Otwórz Ascend i sprawdź dostęp do danych."
        case .empty: return "Brak misji na dziś"
        case .active: return "Misje na dziś"
        case .complete: return "Misje na dziś wykonane"
        }
    }
    var goalAction: String { goalStep?.title ?? "Otwórz Dzisiaj" }
    func destination(goalPanel: Bool, rectangular: Bool) -> String {
        if let id = goalPanel ? goal?.id : rectangular ? lockTopic : nil { return "ascend://topic/\(id)" }
        return "ascend://today"
    }
}
