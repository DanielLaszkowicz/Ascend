import Foundation

enum LocalDay {
    static var calendar:Calendar {
        var c=Calendar(identifier:.gregorian)
        c.timeZone = .current
        c.firstWeekday=2
        return c
    }
    static func key(_ d:Date)->String {ProgressData.key(d)}
    static func date(_ key:String)->Date {
        let v=key.split(separator:"-").compactMap{Int($0)}
        guard v.count==3 else{return Date()}
        return calendar.date(from:DateComponents(year:v[0],month:v[1],day:v[2],hour:12)) ?? Date()
    }
    static func add(_ n:Int,_ key:String)->String {
        let d=date(key)
        return self.key(calendar.date(byAdding:.day,value:n,to:d) ?? d)
    }
    static func weekday(_ key:String)->Int {(calendar.component(.weekday,from:date(key))+5)%7}
    static let names=["Pn","Wt","Śr","Cz","Pt","So","Nd"]
    static func label(_ key:String)->String {
        let s=date(key).formatted(Date.FormatStyle().weekday(.wide).day().month(.wide).locale(Locale(identifier:"pl_PL")))
        return s.prefix(1).uppercased()+s.dropFirst()
    }
    static func time(_ minutes:Int)->String {String(format:"%02d:%02d",minutes/60,minutes%60)}
}
enum DayPart:String,Codable,CaseIterable {case morning="Rano",day="W ciągu dnia",evening="Wieczorem",any="Bez określonej pory"}
enum DayStyle:String,Codable,CaseIterable {case light="Lekki",standard="Standardowy",focus="Skupienie"}
enum Frequency:String,Codable,CaseIterable {
    case once="Jednorazowo",daily="Codziennie",weekdays="Wybrane dni tygodnia",weekly="Kilka razy w tygodniu",interval="Co kilka dni",work="Dni pracy",off="Dni wolne"
}
// Never persisted. A moved routine keeps its original occurrence key.
enum OccurrenceID: Hashable {
    case practice(String), mission(String), task(String)
}

struct DayItem:Identifiable,Codable,Equatable {
    var id=UUID().uuidString
    var title=""
    var day:String
    var category="Osobiste"
    var part=DayPart.any
    var clock:Int?
    var minutes=5
    var notes="", goal="", course=""
    var exercise=false
    var priority=false, started=false, skipped=false, reminder=false
    var completed:Date?
    var rule=Frequency.once
    var interval=2
    var weekdays=Set<Int>()
    var series:String?
    var original:String?
    var until:String?
    var mission:String?
    var courseStep:String?
    var skillID:String?
    var occurrenceID: OccurrenceID {
        if let mission { return .mission(mission) }
        if exercise && !course.isEmpty { return .practice(course) }
        return .task(id)
    }
    var suggestion:Bool {id.hasPrefix("study-")}
    var duration:String {minutes>0 ? "\(minutes) min":"Czas nieokreślony"}
    var displayName:String {
        guard mission != nil else{return title}
        switch title {
        case "Sprawdź, co leży źle":return "Sprawdź dopasowanie ubrań"
        case "Nagraj 30 sekund swojej oferty":return "Przećwicz prezentację oferty"
        case "Zrób zdjęcia twarzy z pięciu stron":return "Przygotuj zdjęcia referencyjne"
        default:return title
        }
    }
    var done:Bool {completed != nil}
    var source:String {mission != nil ? "Ascend":exercise ? "Ćwiczenie":series != nil ? "Rutyna":course.isEmpty ? "Własne":"Kurs"}
    var art:String {
        if title.localizedStandardContains("zdję") {return "wyglad-aparat"}
        if title.localizedStandardContains("głos") || title.localizedStandardContains("nagraj"){return "kariera-mikrofon"}
        return ["Forma":"forma-hantel","Wygląd":"wyglad-lusterko","Styl":"styl-wieszak","Relacje":"relacje-rozmowa","Kariera":"kariera-telefon","Zdrowie":"forma-jablko"][category] ?? "kariera-notatnik"
    }
}
struct DayReview:Codable,Equatable {
    var good="", hard="", next="", course="", goal=""
    var edited:Date?
}
struct DayState:Codable,Equatable {
    var mode=DayStyle.standard
    var budget:Int?
    var focus:String?
    var manual=false
    var hidden=Set<String>()
    var order=[String]()
    var insights=[String]()
    var review=DayReview()
    var work:Bool?
    var skill=""
    var zone=TimeZone.current.identifier
}
struct Schedule:Codable,Equatable {
    var morning=5,day=12,evening=18,night=23
    var work=Set(0...4)
    var suggestions=false
    var valid:Bool {
        let offsets=[day,evening,night].map{($0-morning+24)%24}
        return offsets[0]>0 && offsets[1]>offsets[0] && offsets[2]>offsets[1]
    }
    func part(_ hour:Int)->DayPart {
        if !valid {return Schedule().part(hour)}
        let age=(hour-morning+24)%24
        if age >= (evening-morning+24)%24 {return .evening}
        if age >= (day-morning+24)%24 {return .day}
        return .morning
    }
    func greeting(_ hour:Int)->String {
        if !valid {return Schedule().greeting(hour)}
        let age=(hour-morning+24)%24
        if age >= (night-morning+24)%24 {return "Cześć"}
        switch part(hour){case .morning:return "Dzień dobry";case .evening:return "Dobry wieczór";default:return "Cześć"}
    }
}
enum EditRange:String,CaseIterable {case one="Tylko to wystąpienie",future="To i kolejne",all="Cała rutyna"}
struct DayBook:Codable,Equatable {
    var profile="Daniel"
    var schedule=Schedule()
    var days=[String:DayState]()
    var entries=[String:DayItem]()
    var routines=[String:DayItem]()
    var opened=Set<String>()
    var migrated=false
    func working(_ day:String)->Bool {days[day]?.work ?? schedule.work.contains(LocalDay.weekday(day))}
    func occurs(_ r:DayItem,_ d:String)->Bool {
        guard d>=r.day, d < (r.until ?? "9999-12-31") else{return false}
        let wd=LocalDay.weekday(d)
        switch r.rule {
        case .once:return d==r.day
        case .daily:return true
        case .weekdays:return r.weekdays.contains(wd)
        case .weekly:return (0..<min(7,max(1,r.interval))).contains{($0*7/max(1,r.interval)+LocalDay.weekday(r.day))%7==wd}
        case .interval:return (LocalDay.calendar.dateComponents([.day],from:LocalDay.date(r.day),to:LocalDay.date(d)).day ?? 0)%max(1,r.interval)==0
        case .work:return working(d)
        case .off:return !working(d)
        }
    }
    func occurrence(_ r:DayItem,_ d:String)->DayItem {
        var t=r
        t.id=r.id+"@"+d
        t.series=r.id
        t.original=d
        t.day=d
        return t
    }
    func items(_ d:String)->[DayItem] {
        var list = entries.values.filter { item in
            guard item.day == d, !item.skipped else { return false }
            // Prefer the canonical entry even when a legacy alias is on another day.
            if item.exercise, let canonical = entries["practice-"+item.course],
               canonical.exercise, canonical.course == item.course { return item.id == canonical.id }
            return true
        }
        for r in routines.values where occurs(r,d) {
            let item=occurrence(r,d)
            if entries[item.id]==nil {list.append(item)}
        }
        var seen = Set<OccurrenceID>()
        return list.sorted{$0.id < $1.id}.filter{seen.insert($0.occurrenceID).inserted}
    }
    func sorted(_ list:[DayItem],_ d:String)->[DayItem] {
        let order=days[d]?.order ?? []
        return list.sorted{a,b in
            let i=order.firstIndex(of:a.id) ?? Int.max,j=order.firstIndex(of:b.id) ?? Int.max
            if i != j {return i<j}
            if a.priority != b.priority {return a.priority}
            if a.clock != b.clock {return (a.clock ?? 1500)<(b.clock ?? 1500)}
            return a.id<b.id
        }
    }
    mutating func pin(_ id:String,_ d:String){
        days[d,default:DayState()].focus=id
        days[d]?.manual=true
        days[d]?.hidden.remove(id)
    }
    mutating func dismiss(_ id:String,_ d:String){
        days[d,default:DayState()].hidden.insert(id)
        if days[d]?.focus==id {days[d]?.focus=nil;days[d]?.manual=false}
    }
    mutating func put(_ item:DayItem,scope:EditRange = .one){
        var t=item
        let old=entries[t.id]?.day ?? t.original
        if let old,old != t.day,days[old]?.focus==t.id {dismiss(t.id,old)}
        if let id=t.series,let r=routines[id],scope != .one,let start=t.original {
            let boundary=scope == .all ? r.day:start
            if scope == .future {routines[id]?.until=boundary}
            t.id=scope == .all ? id:UUID().uuidString
            t.series=nil;t.original=nil;t.completed=nil;t.started=false;t.day=boundary
            t.until=r.until
            routines[t.id]=t
            if scope == .future {
                for (key,var exception) in entries where exception.series==id && (exception.original ?? "")>=boundary {
                    guard let day=exception.original else{continue}
                    entries.removeValue(forKey:key)
                    exception.series=t.id;exception.id=t.id+"@"+day
                    entries[exception.id]=exception
                    if days[exception.day]?.focus==key {days[exception.day]?.focus=exception.id}
                }
            }
        } else if t.rule != .once && t.series==nil {
            routines[t.id]=t
            entries.removeValue(forKey:t.id)
        } else {
            if t.exercise || t.mission != nil || t.courseStep != nil {t.completed=nil}
            entries[t.id]=t
        }
        if t.priority && !t.skipped {pin(routines[t.id] == nil ? t.id:t.id+"@"+t.day,t.day)}
    }
    mutating func skip(_ item:DayItem){
        var t=item;t.skipped=true;entries[t.id]=t
        dismiss(t.id,t.day)
    }
    mutating func reorder(_ source:String,before target:String,list:[DayItem],day:String) {
        guard let a=list.first(where:{$0.id==source}),let b=list.first(where:{$0.id==target}),a.part==b.part,source != target else{return}
        var ids=list.map(\.id)
        guard let i=ids.firstIndex(of:source),let j=ids.firstIndex(of:target) else{return}
        ids.remove(at:i);ids.insert(source,at:j)
        days[day,default:DayState()].order=ids
    }
}
extension Journal {
    var book:DayBook {
        get {planning ?? DayBook()}
        set {planning=newValue}
    }
    func row(_ t:DayItem,_ progress:ProgressData)->DayItem {
        var t=t
        if t.exercise {
            let r=records[t.course]
            t.completed=r?.practiced == true ? r?.practiceDate ?? LocalDay.date(t.day):nil
        }
        if let step=t.courseStep,let r=records[t.course] {
            if step=="read" {
                t.minutes=max(1,Int(ceil(Double(t.minutes)*(1-r.readingProgress))))
                t.completed=r.readingCompleted ? r.readDate ?? r.finished ?? r.opened:nil
            } else if step=="quiz" {t.completed=r.quizStatus ? r.opened:nil}
            else {t.completed=r.finished}
        }
        if let m=t.mission {t.completed=progress.done[m].map(LocalDay.date)}
        return t
    }
    func rows(_ d:String,_ progress:ProgressData,_ atlas:Atlas)->[DayItem] {
        let b=book
        var rows=b.items(d)
        for id in progress.agenda[d] ?? [] {
            let key="mission-"+d+"-"+id
            if rows.contains(where:{$0.mission==id}) {continue}
            if b.entries.values.contains(where:{$0.mission==id && !$0.skipped && $0.day>d && ($0.original ?? $0.day)<=d}) {continue}
            guard b.entries[key]==nil,let topic=atlas.parent(id),let m=topic.steps.first(where:{$0.id==id}) else{continue}
            let cat=Self.category(topic.area)
            rows.append(DayItem(id:key,title:m.title,day:d,category:cat,minutes:topic.mins,notes:m.body,goal:topic.title,original:d,mission:id))
        }
        return b.sorted(rows.map{row($0,progress)},d)
    }
    static func category(_ area:String)->String {
        ["face":"Wygląd","hard":"Wygląd","body":"Forma","style":"Styl","sales":"Kariera","social":"Relacje","dating":"Relacje"][area] ?? "Osobiste"
    }
    mutating func toggle(_ t:DayItem,now:Date){
        setCompleted(t, value: !t.done, now: now)
    }
    mutating func setCompleted(_ t:DayItem, value:Bool, now:Date){
        guard t.mission == nil, let current = book.items(t.day).first(where:{$0.id == t.id}),
              current.occurrenceID == t.occurrenceID, row(current,ProgressData()).done != value else {return}
        if t.courseStep != nil {return}
        if t.exercise {
            records[t.course,default:Record()].practiced = value
            records[t.course]?.practiceDate=value ? now:nil
        } else if t.mission==nil {
            var changed=current
            changed.completed=value ? now:nil
            book.entries[t.id]=changed
        }
    }
}
extension Academy {
    func exercise(_ c:Course,_ task:Assignment,_ d:String)->DayItem {
        DayItem(id:"practice-"+c.id,title:task.title,day:d,category:catalog.path(c)?.category ?? "Osobiste",minutes:task.minutes,notes:task.instructions,course:c.id,exercise:true)
    }
    func scheduleCourse(_ c:Course,day:String,from:String) {
        let record=journal.records[c.id]
        guard record?.courseCompleted != true else{return}
        var item=c.activity(catalog.path(c),day,journal)
        if record?.readingCompleted==true && record?.practiced != true {
            guard let lesson:Lesson=Catalog.load(c.id) else{return}
            item=exercise(c,lesson.task,day)
        }else{
            let step=record?.readingCompleted != true ? "read":record?.quizStatus==true ? "finish":"quiz"
            item.id="learn-"+step+"-"+c.id
            item.courseStep=step
            if step=="read"{item.minutes=c.minutes}
        }
        var j=journal
        if day != from {j.book.dismiss("study-"+c.id,from)}
        if let existing=j.book.entries[item.id] {
            item=existing
            item.skipped=false
            item.day=day
        }
        if item.exercise { j.records[c.id,default:Record()].assigned=true }
        if day == from, j.book.entries[item.id] == item,
           j.book.days[day]?.focus == item.id, j.book.days[day]?.manual == true,
           j.records[c.id]?.assigned == journal.records[c.id]?.assigned { return }
        j.book.put(item)
        j.book.pin(item.id,day)
        journal=j
    }
    func migrateExercises(_ date:Date) {
        guard !journal.book.migrated,!warning else{return}
        var j=journal
        for c in catalog.courses where j.records[c.id]?.assigned==true {
            guard let l:Lesson=Catalog.load(c.id) else{return}
            let t=exercise(c,l.task,LocalDay.key(date))
            if j.book.entries[t.id]==nil {j.book.put(t)}
        }
        j.book.migrated=true
        journal=j
    }
}
struct DaySnapshot {
    let day:String
    let list:[DayItem]
    let pending:[DayItem]
    let completed:[DayItem]
    let state:DayState
    let part:DayPart
    let now:Bool
    let focus:DayItem?
    let continuation:Course?
    let insights:[Resource]
    let incomplete:Bool
    var allDone:Bool {!incomplete && !list.isEmpty && pending.isEmpty}
    var summary:String {
        if incomplete {return "Plan może być niepełny"}
        let n=pending.count
        if n==0 {return list.isEmpty ? "Zaplanuj swój dzień":"Plan dnia ukończony ✓"}
        let noun=n==1 ? "zadanie":(2...4).contains(n%10) && !(12...14).contains(n%100) ? "zadania":"zadań"
        let known=pending.filter{$0.minutes>0}
        let minutes=known.reduce(0){$0+$1.minutes}
        let time=known.isEmpty ? "czas nieokreślony":(known.count<n ? "min. ":"")+"\(minutes) min"
        if !completed.isEmpty {
            return "\(completed.count) z \(list.count) wykonane · "+(known.isEmpty ? time:"pozostało "+time)
        }
        return "\(n) \(noun) · "+time
    }
    var explanation:String {
        guard let t=focus else{return ""}
        if state.manual {return "Twój wybór na ten dzień."}
        if t.suggestion {return t.started ? "Możesz wrócić do rozpoczętej nauki.":"Propozycja na podstawie celów i ostatnich aktywności."}
        if t.priority {return "To zadanie ma podwyższony priorytet."}
        if t.started {return "Zadanie jest już rozpoczęte."}
        if t.part==part {return "Zadanie zaplanowane na tę porę dnia."}
        if t.exercise {return "Ćwiczenie z kursu dodane do planu."}
        if let limit=state.budget,t.minutes>0,t.minutes<=limit {return "Zadanie mieści się w wybranym czasie."}
        return t.mission != nil ? "Kolejny dostępny krok Twojej ścieżki.":"Zadanie z Twojego planu na ten dzień."
    }
    func featured(_ t:DayItem)->Bool {
        t.priority || t.id==focus?.id || t.clock != nil || t.category=="Zdrowie" || t.started
    }
    func limited()->[DayItem] {
        let eligible=pending.filter{featured($0) || $0.part==part || $0.part == .any}
        let ranked=eligible.filter(featured)+eligible.filter{!featured($0)}
        return Array(ranked.prefix(3))
    }
}
extension Course {
    var exercisePrompt:String {prompt ?? goal}
    func remaining(_ r:Record?)->Int {
        guard let r else{return minutes}
        if !r.readingCompleted {return max(1,Int(ceil(Double(minutes)*(1-r.readingProgress))))}
        if r.courseCompleted {return 0}
        return !r.practiced ? practice:r.quizStatus ? 1:3
    }
    func durationLabel(_ r:Record?)->String {
        guard let r,r.readingProgress>0 else{return "\(minutes) min  ·  \(count) rozdz."}
        if r.courseCompleted {return "Powtórka"}
        if !r.readingCompleted {return "Pozostało \(remaining(r)) min"}
        return !r.practiced ? "Ćwiczenie \(practice) min":r.quizStatus ? "Podsumowanie":"Quiz · ok. 3 min"
    }
    func activity(_ path:Track?,_ d:String,_ journal:Journal)->DayItem {
        let r=journal.records[id]
        let note=r?.readingCompleted==true && r?.practiced != true ? exercisePrompt:goal
        return DayItem(id:"study-"+id,title:title,day:d,category:path?.category ?? "Osobiste",minutes:remaining(r),notes:note,course:id,started:(r?.readingProgress ?? 0)>0,completed:r?.finished)
    }
    func resumeLabel(_ r:Record)->String {
        if r.courseCompleted {return "Ukończono"}
        if !r.readingCompleted {return r.readingProgress>0 ? "Kontynuuj":"Rozpocznij"}
        if !r.practiced {return "Przejdź do ćwiczenia"}
        return r.quizStatus ? "Podsumowanie":"Sprawdź swoją wiedzę"
    }
}
extension Journal {
    func chooseFocus(_ rows:[DayItem],_ d:String,_ catalog:Catalog,part:DayPart = .day)->String? {
        let state=book.days[d] ?? DayState()
        let current=state.focus
        if let current,!state.hidden.contains(current) {
            if let t=rows.first(where:{$0.id==current}),state.manual || t.started && !t.done {return current}
            if state.manual,let c=catalog.courses.first(where:{"study-"+$0.id==current}){
                return rows.first{$0.course==c.id && ($0.courseStep != nil || $0.exercise)}?.id ?? current
            }
        }
        let choices=rows.filter{!$0.done && !state.hidden.contains($0.id)}
        let goalCategories=Set(catalog.tracks.filter{goals.contains($0.id)}.map(\.category))
        let active=latest(catalog.courses)
        let activeCategory=active.flatMap{catalog.path($0)?.category}
        let work=book.working(d)
        func score(_ t:DayItem)->Int {
            var n=t.priority ? 200:0
            if t.started {n+=55}
            if t.mission==nil {n+=25}
            if t.exercise {n+=12}
            if t.part==part {n+=42}
            if t.part == .morning && part == .evening {n-=65}
            if goalCategories.contains(t.category) || state.skill==t.category {n+=34}
            if t.category==activeCategory {n+=9}
            if work && t.category=="Kariera" && part != .evening {n+=6}
            if !work && ["Forma","Relacje"].contains(t.category){n+=6}
            if let limit=state.budget,t.minutes>0 && t.minutes<=limit {n+=32}
            if t.clock != nil {n+=10}
            return n
        }
        if let t=choices.max(by:{score($0)<score($1)}) {return t.id}
        if !rows.isEmpty {return nil}
        func allowed(_ c:Course)->Bool {
            !state.hidden.contains("study-"+c.id) && !complete(c) && (votes[c.id] ?? 0)>=0 &&
            !(part == .evening && c.track=="hair") &&
            c.remaining(records[c.id]) <= (state.budget ?? Int.max)
        }
        if let active,allowed(active) {return "study-"+active.id}
        if book.schedule.suggestions,let previous=book.days[LocalDay.add(-1,d)]?.review,
           let related=match(previous,catalog),allowed(related) {return "study-"+related.id}
        guard !goals.isEmpty || !interests.isEmpty else{return nil}
        return rank(catalog,seed:0).first(where:allowed).map{"study-"+$0.id}
    }
    func match(_ review:DayReview,_ catalog:Catalog)->Course? {
        let key=[review.good,review.hard,review.next,review.goal].joined(separator:" ").lowercased()
        let tags=[("sales7",["zastanowi","drogo","cen","obiekc"]),("sales4",["potrzeb","spin"]),("sales2",["klient","sprzeda"]),("lift4",["ciężar","trening"]),("talk4",["konflikt","kłót"]),("talk2",["słucha","rozmow"]),("style1",["koszul"]),("hair3",["fryz"])]
        let found=tags.first{$0.1.contains(where:key.contains)}?.0
        return catalog.courses.first{$0.id==(review.course.isEmpty ? found:review.course)}
    }
}
extension Academy {
    func prepare(_ d:String,_ progress:ProgressData,_ now:Date){
        let today=LocalDay.key(now)
        guard d>=today,!warning else{return}
        var j=journal
        let rows=j.rows(d,progress,.live)
        let state=j.book.days[d] ?? DayState()
        let chosen=j.chooseFocus(rows,d,catalog,part:j.book.schedule.part(LocalDay.calendar.component(.hour,from:now)))
        var changed=false
        if chosen != state.focus {
            j.book.days[d,default:DayState()].focus=chosen
            j.book.days[d]?.manual=state.manual && state.focus?.hasPrefix("study-")==true && rows.contains{$0.id==chosen && "study-"+$0.course==state.focus}
            changed=true
        }
        if d==today && state.insights.isEmpty {
            let cards=Atlas.live.cards.filter{catalog.insights.contains($0.id)}
            let recent=Set((1...7).flatMap{j.book.days[LocalDay.add(-$0,d)]?.insights ?? []})
            let target=catalog.tracks.first{j.goals.contains($0.id)}?.category ?? rows.first{$0.id==chosen}?.category ?? catalog.courses.first{"study-"+$0.id==chosen}.flatMap{catalog.path($0)?.category}
            let interests=Set(catalog.tracks.filter{j.interests.contains($0.id)}.map(\.category))
            func score(_ r:Resource)->Int {
                let name=Journal.category(r.area ?? "")
                var score=name==target ? 6:0
                if interests.contains(name){score+=4}
                if recent.contains(r.id){score-=15}
                if j.book.opened.contains(r.id){score-=7}
                if j.articlesRead?.contains(r.id)==true {score-=18}
                if j.level=="Rozszerzony" && (r.body ?? "").count>1000 {score+=1}
                return score
            }
            let sorted=cards.sorted{score($0)>score($1)}
            if let first=sorted.first {
                let different=sorted.filter{Journal.category($0.area ?? "") != Journal.category(first.area ?? "")}
                let second=different.first{interests.contains(Journal.category($0.area ?? "")) && !recent.contains($0.id) && j.articlesRead?.contains($0.id) != true} ?? different.first ?? sorted.dropFirst().first
                j.book.days[d,default:DayState()].insights=[first.id,second?.id].compactMap{$0}
                changed=true
            }
        }
        if changed {journal=j}
    }
    func snapshot(_ d:String,_ p:ProgressData,_ date:Date)->DaySnapshot {
        let rows=journal.rows(d,p,.live)
        let state=journal.book.days[d] ?? DayState()
        let isToday=d==LocalDay.key(date)
        let focus=rows.first{$0.id==state.focus} ?? catalog.courses.first{"study-"+$0.id==state.focus}.map{$0.activity(catalog.path($0),d,journal)}
        let planned=Set(rows.filter{!$0.done && ($0.exercise || $0.courseStep != nil)}.map(\.course))
        let course=isToday ? journal.latest(catalog.courses.filter{!planned.contains($0.id)}):nil
        let insights=state.insights.compactMap{id in Atlas.live.cards.first{$0.id==id}}
        return DaySnapshot(day:d,list:rows,pending:rows.filter{!$0.done},completed:rows.filter(\.done),state:state,part:journal.book.schedule.part(LocalDay.calendar.component(.hour,from:date)),now:isToday,focus:focus,continuation:course?.id==focus?.course && focus?.done != true ? nil:course,insights:insights,incomplete:warning || p.hasMissingMissions(d,atlas:.live))
    }
    func suggestions(_ s:DaySnapshot,budget:Int)->[DayItem] {
        func score(_ t:DayItem)->Int {
            var n=t.id==s.state.focus ? 50:0
            if t.started {n+=20}
            if t.priority {n+=25}
            if t.part==s.part {n+=10}
            if s.state.mode == .focus && t.category==s.state.skill {n+=35}
            if s.state.mode == .light {n-=t.minutes}
            else if budget>=30 {n+=min(12,t.minutes/2)}
            return n
        }
        var tasks=s.pending.filter{$0.minutes>0 && $0.minutes<=budget}
        let linked=Set(s.list.map(\.course))
        let courses=journal.rank(catalog,seed:0).filter{c in !linked.contains(c.id)}
        for c in courses {
            let t=c.activity(catalog.path(c),s.day,journal)
            if t.minutes<=budget && !s.state.hidden.contains(t.id) {tasks.append(t)}
        }
        return Array(tasks.sorted{score($0)>score($1)}.prefix(3))
    }
}

#if DEBUG && targetEnvironment(simulator)
extension Journal {
    static func preview(_ scenario:String)->Journal {
        var j=Journal()
        let d=LocalDay.key(Date())
        if scenario=="Empty" {return j}
        if scenario=="AllDone",let catalog:Catalog=Catalog.load("index"){
            for c in catalog.courses {j.records[c.id,default:Record()].finished=Date()}
            return j
        }
        if ["Reading","Read","Finished","Suggested"].contains(scenario) {
            var r=Record()
            r.location=BookmarkPosition(chapter:"style1-3",progress:0.65)
            if scenario=="Read" {r.read=true;r.location=BookmarkPosition()}
            if scenario=="Finished"{r.finished=Date()}
            j.records["style1"]=r
            return j
        }
        j.book.days[d]=DayState(mode:scenario=="Light" ? .light:scenario=="Focus" ? .focus:.standard)
        var first=DayItem(id:"warmup",title:"Rozgrzewka sprzedażowa",day:d,category:"Kariera",part:.morning,minutes:5,notes:"Przećwicz otwarcie rozmowy z klientem.",priority:true,rule:.daily)
        if scenario=="Long" {first.title="Przygotuj trzy odpowiedzi na pytania klienta o cenę i termin realizacji zamówienia"}
        j.book.put(first)
        j.book.put(DayItem(id:"call",title:"Oddzwoń do klienta",day:d,category:"Kariera",part:.day,clock:850,minutes:10))
        j.book.put(DayItem(id:"run",title:"Trening siłowy",day:d,category:"Forma",part:.evening,minutes:45))
        if scenario=="Many" || scenario=="Light" {
            for i in 1...12 {j.book.put(DayItem(title:"Powtórka · rozdział \(i)",day:d,minutes:5))}
        }
        if scenario=="InProgress" {
            j.records["sales7"]=Record()
            j.records["sales7"]?.location.progress=0.36
            j.book.pin("study-sales7",d)
        }
        if scenario=="Partial",let first=j.book.items(d).first(where:{$0.series != nil}) {j.toggle(first,now:Date())}
        if scenario=="Completed" || scenario=="FocusDone" {
            for t in j.book.items(d) where scenario=="Completed" || t.priority {j.toggle(t,now:Date())}
        }
        return j
    }
}
#endif

enum AppRoute: Equatable {
    case today, topic(Int), course(String), practice(String)

    init?(_ url: URL) {
        guard url.absoluteString.utf8.count <= 512,
              let parts = URLComponents(url:url,resolvingAgainstBaseURL:false),
              parts.scheme?.lowercased() == "ascend", let host = parts.host?.lowercased(),
              parts.user == nil, parts.password == nil, parts.port == nil,
              parts.query == nil, parts.fragment == nil,
              url.absoluteString.lowercased() == "ascend://" + host + parts.percentEncodedPath.lowercased()
        else { return nil }
        let path = parts.percentEncodedPath
        if host == "today", path.isEmpty || path == "/" {self = .today; return}
        guard path.hasPrefix("/"), let id = String(path.dropFirst()).removingPercentEncoding,
              !id.isEmpty, id.utf8.count <= 128,
              id.allSatisfy({$0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_")})
        else { return nil }
        switch host {
        case "topic":
            guard let number=Int(id), number > 0 else {return nil}
            self = .topic(number)
        case "course": self = .course(id)
        case "practice": self = .practice(id)
        default: return nil
        }
    }

    enum Destination {
        case today, topic(Int), course(Course), practice(DayItem)
        case unavailable(library:Bool)
    }
    func resolve(atlas:Atlas, catalog:Catalog, journal:Journal) -> Destination {
        switch self {
        case .today: return .today
        case .topic(let id):
            return atlas.topic(id) == nil ? .unavailable(library:false) : .topic(id)
        case .course(let id):
            guard let course=catalog.courses.first(where:{$0.id==id}) else {return .unavailable(library:true)}
            return .course(course)
        case .practice(let id):
            guard let item=journal.book.entries[id], item.id == id, item.exercise,
                  !item.skipped, id == "practice-"+item.course, !item.course.isEmpty,
                  LocalDay.key(LocalDay.date(item.day)) == item.day else {return .unavailable(library:false)}
            return .practice(item)
        }
    }
}
