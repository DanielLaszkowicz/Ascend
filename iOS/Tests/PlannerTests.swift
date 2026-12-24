import Foundation
@main struct PlannerTests {
 @MainActor static func main() throws {
    let a=try JSONDecoder().decode(Atlas.self,from:Data(contentsOf:URL(fileURLWithPath:"Shared/base.json")))
    let catalog=try JSONDecoder().decode(Catalog.self,from:Data(contentsOf:URL(fileURLWithPath:"App/Academy/index.json")))
    let d="2026-03-28",tomorrow=LocalDay.add(1,d)
    precondition(LocalDay.add(1,"2026-12-31")=="2027-01-01")
    precondition(LocalDay.add(2,d)=="2026-03-30" && LocalDay.add(2,"2026-10-24")=="2026-10-26")
    precondition(LocalDay.weekday("2026-03-30")==0)
    var p=ProgressData()
    p.freeze(a,LocalDay.date(d))
    var j=Journal()
    precondition(j.rows(d,p,a).count==3 && j.rows(tomorrow,p,a).isEmpty)
    var r=DayItem(title:"Trening",day:d,category:"Forma",part:.morning,minutes:25,rule:.daily)
    j.book.put(r)
    var occurrence=j.book.items(d)[0]
    occurrence.day=tomorrow
    j.book.put(occurrence)
    precondition(j.book.items(d).isEmpty && j.book.items(tomorrow).count==2 && j.book.items(LocalDay.add(2,d)).count==1)
    j.toggle(occurrence,now:Date())
    let data=try JSONEncoder().encode(j)
    j=try JSONDecoder().decode(Journal.self,from:data)
    precondition(j.book.items(tomorrow).filter(\.done).count==1)
    j.book.skip(occurrence)
    precondition(j.book.items(tomorrow).count==1)
    j.book.put(occurrence)
    var split=j.book.items(LocalDay.add(3,d))[0]
    split.title="Nowy trening"
    j.book.put(split,scope:.future)
    precondition(j.book.items(LocalDay.add(4,d)).map(\.title)==["Nowy trening"])
    precondition(j.book.items(LocalDay.add(2,d)).map(\.title)==["Trening"])
    for freq in Frequency.allCases {
        r.rule=freq;r.weekdays=[0,5]
        let n=(0..<7).filter{j.book.occurs(r,LocalDay.add($0,d))}.count
        let expected:[Frequency:Int]=[.daily:7,.once:1,.weekly:2,.interval:4,.weekdays:2,.work:5,.off:2]
        precondition(n==expected[freq])
    }
    let c=catalog.courses.first{$0.id=="sales1"}!
    let exercise=DayItem(id:"practice-"+c.id,title:"Próba",day:d,category:"Kariera",course:c.id,exercise:true)
    j.book.put(exercise);j.book.put(exercise)
    precondition(j.rows(d,p,a).filter(\.exercise).count==1)
    precondition(j.chooseFocus(j.rows(d,p,a),d,catalog)==exercise.id)
    j.toggle(exercise,now:Date())
    precondition(j.records[c.id]?.practiced==true && j.row(exercise,p).done)
    j.toggle(j.row(exercise,p),now:Date())
    precondition(!j.row(exercise,p).done)
    j.records[c.id]?.practiced=true
    precondition(j.row(exercise,p).done)
    j.book.pin(exercise.id,d)
    precondition(j.chooseFocus(j.rows(d,p,a),d,catalog)==exercise.id)
    let suite="test.planner."+UUID().uuidString
    let ud=UserDefaults(suiteName:suite)!
    defer {ud.removePersistentDomain(forName:suite)}
    let school=Academy(defaults:ud,catalog:catalog)
    school.journal=j
    let snapshot=school.snapshot(d,p,LocalDay.date(d))
    let small=school.suggestions(snapshot,budget:5)
    precondition(!small.isEmpty && small.count<=3 && small.allSatisfy{$0.minutes<=5})
    school.journal.book.days[d]?.mode = .light
    precondition(school.snapshot(d,p,LocalDay.date(d)).limited().count<=3)
    school.journal.book.days[d]?.mode = .standard
    precondition(school.snapshot(d,p,LocalDay.date(d)).list==snapshot.list)
    let review=DayReview(hard:"Klienci muszą się zastanowić")
    school.journal.book.days[d]?.review=review
    let reload=Academy(defaults:ud,catalog:catalog)
    precondition(reload.journal.book.days[d]?.review.hard==review.hard)
    precondition(j.match(review,catalog)?.id=="sales7")
    precondition(j.book.schedule.greeting(20)=="Dobry wieczór")
    var old=Journal()
    old.records[c.id]=Record()
    old.records[c.id]?.assigned=true
    var raw=try JSONSerialization.jsonObject(with:JSONEncoder().encode(old)) as! [String:Any]
    raw.removeValue(forKey:"planning")
    let prior=try JSONSerialization.data(withJSONObject:raw)
    ud.set(prior,forKey:"ascend.learning.v1")
    let migrated=Academy(defaults:ud,catalog:catalog)
    migrated.migrateExercises(LocalDay.date(d))
    migrated.migrateExercises(LocalDay.date(tomorrow))
    precondition(migrated.journal.book.migrated && migrated.journal.book.items(d).count==1)
    precondition(migrated.journal.book.items(tomorrow).isEmpty)
    var moved=j.rows(d,p,a).first{$0.mission != nil}!
    let originalID=moved.id
    moved.day=tomorrow
    j.book.put(moved)
    precondition(!j.rows(d,p,a).contains{$0.id==originalID})
    precondition(j.rows(tomorrow,p,a).contains{$0.id==originalID})
    p.freeze(a,LocalDay.date(tomorrow))
    precondition(j.rows(tomorrow,p,a).filter{$0.mission==moved.mission}.count==1)
    var shift=Schedule()
    shift.morning=16;shift.day=20;shift.evening=1;shift.night=5
    precondition(shift.valid && shift.greeting(1)=="Dobry wieczór" && shift.part(17) == .morning)
    let preview=Academy(defaults:ud,catalog:catalog)
    preview.journal=Journal()
    preview.journal.book.put(r)
    preview.prepare(d,p,LocalDay.date(d))
    let state=preview.journal.book.days[d]!
    preview.prepare(d,p,LocalDay.date(d))
    precondition(state.focus==preview.journal.book.days[d]?.focus)
    precondition(state.insights==preview.journal.book.days[d]?.insights && state.insights.count==2)
    for budget in [5,15,30,60] {
        let q=preview.suggestions(preview.snapshot(d,p,LocalDay.date(d)),budget:budget)
        precondition(q.count<=3 && q.allSatisfy{$0.minutes<=budget})
    }
    let quick=DayItem(title:"Próba rozmowy",day:d,minutes:5,priority:true)
    preview.journal.book.put(quick)
    preview.journal.book.pin(quick.id,d)
    let before=preview.snapshot(d,p,LocalDay.date(d))
    let choice=preview.suggestions(before,budget:5).first!
    precondition(choice.id==quick.id)
    preview.journal.toggle(choice,now:LocalDay.date(d))
    let after=preview.snapshot(d,p,LocalDay.date(d))
    precondition(after.list.first{$0.id==quick.id}?.done==true)
    precondition(before.list.filter{$0.id != quick.id}==after.list.filter{$0.id != quick.id})
    precondition(!preview.suggestions(after,budget:5).contains{$0.id==quick.id})
    print("OK · ukończenie propozycji na 5 minut nie zmienia pozostałych zadań")
    var record=Record()
    record.read=true
    record.location=BookmarkPosition()
    precondition(record.readingProgress==1 && record.status=="Przeczytano")
    record.remember(BookmarkPosition(chapter:"x",progress:0.1),completed:false)
    precondition(record.readingProgress==1 && record.location.progress==0.1)
    record.restart()
    precondition(record.readingProgress==0 && !record.readingCompleted && c.resumeLabel(record)=="Rozpocznij")
    record.remember(BookmarkPosition(chapter:"3",progress:0.65),completed:false)
    record.remember(BookmarkPosition(chapter:"1",progress:0.2),completed:false)
    precondition(record.readingProgress==0.65 && record.lastReadingPosition.chapter=="1")
    preview.journal=Journal()
    preview.journal.records[c.id]=record
    preview.prepare(d,ProgressData(),LocalDay.date(d))
    let proposal=preview.snapshot(d,ProgressData(),LocalDay.date(d))
    precondition(proposal.focus?.suggestion==true && proposal.summary=="Zaplanuj swój dzień")
    precondition(!preview.journal.rank(catalog,seed:0).contains(c))
    preview.scheduleCourse(c,day:d,from:d)
    preview.scheduleCourse(c,day:d,from:d)
    let added=preview.snapshot(d,ProgressData(),LocalDay.date(d))
    precondition(added.list.count==1 && added.focus?.id==added.list.first?.id && added.pending.first?.minutes==c.remaining(record))
    preview.update(c){$0.remember(BookmarkPosition(progress:1),completed:true)}
    precondition(preview.snapshot(d,ProgressData(),LocalDay.date(d)).allDone)
    preview.scheduleCourse(c,day:d,from:d)
    preview.scheduleCourse(c,day:d,from:d)
    let withPractice=preview.snapshot(d,ProgressData(),LocalDay.date(d))
    precondition(withPractice.pending.count==1 && withPractice.summary=="1 z 2 wykonane · pozostało \(c.practice) min")
    precondition(preview.journal.exerciseStatus(c.id) == .planned)
    preview.journal.toggle(withPractice.pending[0],now:LocalDay.date(d))
    preview.update(c){$0.attempts=[1];$0.finished=LocalDay.date(d)}
    let reloaded=Academy(defaults:ud,catalog:catalog)
    precondition(reloaded.done(catalog.path(c)!)==1 && reloaded.journal.exerciseStatus(c.id) == .done)
    precondition(reloaded.snapshot(d,ProgressData(),LocalDay.date(d)).summary=="Plan dnia ukończony ✓")
    var feed=Journal()
    feed.records[c.id]=Record();feed.records[c.id]?.read=true
    feed.impressions=["hair1":[Date(),Date(),Date()]]
    feed.votes["style1"] = -1
    let ids=feed.rank(catalog,seed:0).map(\.id)
    precondition(Set(ids).isDisjoint(with:[c.id,"hair1","style1"]))
    for course in catalog.courses {feed.records[course.id,default:Record()].finished=Date()}
    precondition(feed.rank(catalog,seed:0).isEmpty)
    var context=Journal()
    let am=DayItem(title:"Rano",day:d,part:.morning)
    let pm=DayItem(title:"Wieczór",day:d,part:.evening)
    precondition(context.chooseFocus([am,pm],d,catalog,part:.evening)==pm.id)
    context.book.pin(am.id,d)
    precondition(context.chooseFocus([am,pm],d,catalog,part:.evening)==am.id)
    let custom=DayItem(title:"Sprawdź, co leży źle",day:d,minutes:-5)
    precondition(custom.displayName==custom.title)
    preview.journal=Journal();preview.journal.book.put(custom)
    precondition(preview.snapshot(d,ProgressData(),LocalDay.date(d)).summary=="1 zadanie · czas nieokreślony")
    precondition(LocalDay.add(7,"2026-01-30")=="2026-02-06")
    print("OK 2.1.1 · pozycja i postęp, restart, rekomendacje, propozycja, liczniki, plan, praktyka, quiz, ścieżka, priorytet")
    preview.journal=Journal()
    preview.journal.goals=["sales"]
    preview.journal.interests=["style"]
    preview.prepare(d,ProgressData(),LocalDay.date(d))
    let reads=preview.snapshot(d,ProgressData(),LocalDay.date(d)).insights
    precondition(reads.map{$0.area ?? ""}==["sales","style"])
    preview.journal.articlesRead=[reads[0].id]
    preview.prepare(d,ProgressData(),LocalDay.date(d))
    precondition(preview.snapshot(d,ProgressData(),LocalDay.date(d)).insights.map(\.id)==reads.map(\.id))
    preview.prepare(tomorrow,ProgressData(),LocalDay.date(tomorrow))
    precondition(!preview.snapshot(tomorrow,ProgressData(),LocalDay.date(tomorrow)).insights.map(\.id).contains(reads[0].id))
    var rotation=ProgressData()
    rotation.start=d
    rotation.freeze(a,LocalDay.date(d))
    rotation.freeze(a,LocalDay.date(tomorrow))
    precondition(rotation.agenda[d] != rotation.agenda[tomorrow])
    print("OK 2.1.1 · cele, zainteresowania, stałe materiały dnia, rotacja misji i artykułów")
    var read=Record()
    read.location.progress=1
    precondition(c.resumeLabel(read)=="Przejdź do ćwiczenia")
    read.practiced=true
    precondition(c.resumeLabel(read)=="Sprawdź swoją wiedzę")
    read.finished=Date()
    precondition(c.resumeLabel(read)=="Ukończono")
    print("OK · migracja 2.0, zmiana nocna, wyjątkowe terminy misji, Na dziś, limity 5/15/30/60 i stany po lekturze")
    print("OK · daty, DST, kalendarz, 6 reguł, wyjątki, zakres edycji, zapis, ćwiczenia, priorytet, czas, tryby, refleksje")
 }
}
