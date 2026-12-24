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
