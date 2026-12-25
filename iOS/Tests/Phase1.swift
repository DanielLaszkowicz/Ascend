import Foundation

// Fixed JSON from the v2.2.1 schema. No current Codable encoder creates the inputs.
@main struct Phase1 {
    static let key = "ascend.learning.v1"
    static let day = "2026-03-28"
    static let legacy = Data(#"""
    {"records":{
      "sales3":{"version":"a48b9d516f76","start":41,"opened":42,
        "location":{"chapter":"sales3-1","block":"sales3-2eab8a00f27b","fraction":0.2,"progress":0.4},
        "chapters":["sales3-1"],"read":false,"attempts":[1],"assigned":true,"practiced":false,"notes":"Odpowiedź"},
      "sales1":{"version":"legacy","start":1,"opened":2,"finished":4,
        "location":{"chapter":"a","block":"b","fraction":1,"progress":1},
        "chapters":["a"],"read":true,"attempts":[1,3],"assigned":true,"practiced":true,"practiceDate":3,"notes":"Historia"},
      "retired":{"version":"old","start":1,"opened":2,
        "location":{"chapter":"","block":"","fraction":0,"progress":0},
        "chapters":[],"read":false,"attempts":[],"assigned":false,"practiced":false,"notes":"Archiwum"}},
      "saved":["retired"],"interests":["sales"],"goals":["sales"],"votes":{"retired":1},"level":"Dowolny","maxMinutes":20,
      "planning":{"profile":"Test","schedule":{"morning":5,"day":12,"evening":18,"night":23,"work":[1],"suggestions":false},
        "days":{},"opened":[],"migrated":true,
        "entries":{"manual":{"id":"manual","day":"2026-03-28","title":"Test","category":"Forma","part":"Rano","minutes":5,"notes":"A","goal":"","course":"","exercise":false,"priority":false,"started":false,"skipped":false,"reminder":false,"rule":"Jednorazowo","interval":2,"weekdays":[],"completed":4},
          "practice-sales3":{"id":"practice-sales3","day":"2026-03-29","title":"Test","category":"Kariera","part":"Rano","minutes":5,"notes":"B","goal":"","course":"sales3","exercise":true,"priority":false,"started":false,"skipped":false,"reminder":false,"rule":"Jednorazowo","interval":2,"weekdays":[]}},
        "routines":{"run":{"id":"run","day":"2026-03-28","title":"Test","category":"Forma","part":"Rano","minutes":5,"notes":"","goal":"","course":"","exercise":false,"priority":false,"started":false,"skipped":false,"reminder":false,"rule":"Codziennie","interval":2,"weekdays":[]}}}}
    """#.utf8)
    static let progress = Data(#"{"start":"2026-03-28","done":{},"agenda":{"2026-03-28":["1-0"]},"target":99999,"notes":{"old":"A"}}"#.utf8)
    static let bad = [Data(), Data("not json".utf8), Data(legacy.dropLast()), Data(String(decoding:legacy,as:UTF8.self).replacingOccurrences(of:"\"maxMinutes\":20",with:"\"maxMinutes\":false").utf8)]

    @MainActor static func main() throws {
        // Run the two writes and their checks in separate processes to avoid
        // mistaking the current instance's in-memory cache for a durable reload.
        if CommandLine.arguments.count == 3 {
            let suite="AscendQA.process."+CommandLine.arguments[2]
            let store=UserDefaults(suiteName:suite)!
            switch CommandLine.arguments[1] {
            case "seed":
                store.set(legacy,forKey:key)
                let app=Academy(defaults:store)
                precondition(app.mutate{$0.book.profile="Test 2"})
            case "verify":
                let app=Academy(defaults:store)
                precondition(app.journal.book.profile=="Test 2")
                precondition(app.journal.records["sales1"]?.attempts==[1,3])
                precondition(app.journal.records["sales3"]?.location.block=="sales3-2eab8a00f27b")
                precondition(app.journal.saved.contains("retired") && app.journal.book.entries["practice-sales3"]?.notes=="B")
                store.set(bad[2],forKey:key)
            case "try-write":
                let app=Academy(defaults:store)
                app.migrateExercises(Date())
                precondition(app.warning && !app.commit(Journal()))
            case "check":
                defer {store.removePersistentDomain(forName:suite)}
                precondition(Academy(defaults:store).warning && store.data(forKey:key)==bad[2])
                print("PASS legacy + corrupt bytes across process restarts")
            default: fatalError()
            }
            return
        }
        let suite = "AscendQA." + UUID().uuidString
        let store = UserDefaults(suiteName:suite)!
        defer { store.removePersistentDomain(forName:suite) }
        let empty = Academy(defaults:store)
        precondition(!empty.warning && empty.journal.records.isEmpty && empty.journal.book.entries.isEmpty)
        let now = LocalDay.date(day), tomorrow = LocalDay.add(1,day)
        let atlas = Atlas.live
        var p = try JSONDecoder().decode(ProgressData.self,from:progress)
        precondition(p.route(atlas).isEmpty && p.notes["old"]=="A")
        for value in [true,true,false,true] {
            p.mark("1-0",value,atlas,now)
            p = try JSONDecoder().decode(ProgressData.self,from:JSONEncoder().encode(p))
            precondition(p.xp == (value ? 10:0))
        }
        store.set(legacy,forKey:key)
        let a = Academy(defaults:store)
        let course = a.catalog.courses.first{$0.id=="sales3"}!
        let start = a.journal.records["sales3"]!
        precondition(start.location.block=="sales3-2eab8a00f27b" && start.readingProgress==0.4 && !start.courseCompleted)
        let rows = a.journal.rows(day,p,atlas)
        precondition(rows.count==3 && rows.filter(\.done).count==2 && rows.allSatisfy{$0.skillID==nil})
        precondition(a.journal.rows(tomorrow,p,atlas).filter(\.exercise).count==1)
        a.update(course){$0.notes="Zapis"}
        let j = Academy(defaults:store).journal
        precondition(j.records["sales3"]?.notes=="Zapis" && j.records["sales3"]?.location==start.location)
        precondition(j.records["sales1"]?.attempts==[1,3] && j.records["sales1"]?.courseCompleted==true && j.exerciseStatus("sales1") == .done)
        precondition(j.records["retired"]?.notes=="Archiwum" && j.saved.contains("retired") && j.book.entries["practice-sales3"]?.notes=="B")
        for data in bad {
            store.set(data,forKey:key)
            let broken=Academy(defaults:store)
            precondition(broken.warning)
            broken.update(course){$0.finished=now}
            broken.migrateExercises(now)
            broken.prepare(day,p,now)
            broken.scheduleCourse(course,day:day,from:day)
            broken.journal.saved.insert("x")
            precondition(!broken.update(course){$0.notes="x"})
            precondition(broken.journal.records.isEmpty && broken.journal.book.entries.isEmpty && broken.journal.saved.isEmpty)
            precondition(store.data(forKey:key)==data)
        }
        store.set("tekst",forKey:key)
        let wrong=Academy(defaults:store)
        precondition(wrong.storage == .unreadable && !wrong.commit(Journal()) && store.string(forKey:key)=="tekst")
        store.set(legacy,forKey:key)
        wrong.reload()
        precondition(wrong.storage == .loaded)
        let offline=Academy(defaults:store,read:{_ in throw CocoaError(.fileReadNoPermission)})
        precondition(offline.storage == .unavailable && !offline.commit(Journal()))
        var fail=true
        let retry=Academy(defaults:store,encode:{ value in
            if fail { throw CocoaError(.coderInvalidValue) }
            return try JSONEncoder().encode(value)
        })
        precondition(!retry.update(course){$0.finished=now})
        precondition(!retry.journal.complete(course) && retry.storage == .encodingFailed && store.data(forKey:key)==legacy)
        let refusal=Academy(defaults:store,write:{_,_ in throw CocoaError(.fileWriteNoPermission)})
        precondition(!refusal.update(course){$0.finished=now})
        precondition(refusal.storage == .writeFailed && !refusal.journal.complete(course) && store.data(forKey:key)==legacy)
        fail=false
        precondition(retry.update(course){$0.finished=now})
        precondition(Academy(defaults:store).journal.complete(course))
        precondition(!wrong.commit(Journal()) && wrong.storage == .unavailable)
        print("PASS read, write, encode, retry, stale journal")
        store.set(legacy,forKey:key)
        var writes=0
        let planner=Academy(defaults:store,write:{data,key in
            writes+=1
            store.set(data,forKey:key)
        })
        precondition(planner.commit(planner.journal) && writes==0)
        planner.update(course){$0.read=true}
        for d in [day,day,tomorrow,day] {
            planner.scheduleCourse(course,day:d,from:d)
            let saved=Academy(defaults:store).journal
            precondition(saved.book.entries["practice-sales3"]?.notes=="B")
            precondition(saved.rows(d,p,atlas).filter(\.exercise).count==1)
            precondition(saved.book.items(d==day ? tomorrow:day).allSatisfy{!$0.exercise})
        }
        precondition(writes==4) // read flag, first move and two changes of day
        let mixed=planner.journal.rows(day,p,atlas)
        precondition(mixed.count==4 && mixed.filter(\.done).count==2 && mixed.filter(\.exercise).count==1)
        var plan=planner.journal
        let exercise=plan.book.entries["practice-sales3"]!
        var alias=exercise
        alias.id="old-practice";alias.day=tomorrow
        plan.book.entries[alias.id]=alias
        precondition(plan.book.items(tomorrow).allSatisfy{!$0.exercise})
        let routine=plan.book.items(day).first{$0.series != nil}!
        var moved=routine; moved.day=tomorrow; plan.book.put(moved)
        precondition(plan.book.items(tomorrow).filter{$0.series=="run"}.count==2)
        precondition(plan.book.items(day).filter{$0.title=="Test"}.count==2)
        for value in [true,true,false,true] {
            plan.setCompleted(exercise,value:value,now:now)
            precondition(plan.records["sales3"]?.practiced==value && p.xp==10)
        }
        plan.setCompleted(exercise,value:true,now:LocalDay.date(tomorrow))
        precondition(plan.records["sales3"]?.practiceDate==now)
        precondition(planner.commit(plan))
        precondition(Academy(defaults:store).journal.exerciseStatus("sales3") == .done)
        let prior=writes
        precondition(!planner.setPractice(true,for:course,now:LocalDay.date(tomorrow)))
        precondition(writes==prior && planner.journal.records["sales3"]?.practiceDate==now)
        precondition(planner.setPractice(false,for:course,now:now))
        precondition(planner.setPractice(true,for:course,now:now))
        precondition(Academy(defaults:store).journal.records["sales3"]?.practiceDate==now)
        for date in ["2026-03-29","2026-10-25"] {
            let start=LocalDay.calendar.startOfDay(for:LocalDay.date(date))
            precondition(LocalDay.key(start.addingTimeInterval(-1))==LocalDay.add(-1,date))
            precondition(LocalDay.key(start)==date && LocalDay.add(-1,LocalDay.add(1,date))==date)
        }
        print("PASS moves, aliases, independent routines, midnight, DST")
        func parse(_ raw:String) -> AppRoute? { URL(string:raw).flatMap(AppRoute.init) }
        precondition(parse("ascend://today") == .today)
        precondition(parse("ascend://topic/1") == .topic(1))
        precondition(parse("ascend://course/sales%33") == .course("sales3"))
        for raw in ["https://today","ascend://bad","ascend://topic/","ascend://topic/-1","ascend://today/1",
                    "ascend://topic/999999999999999999999","ascend://course/a/b","ascend://course/%2F",
                    "ascend://practice/%00","ascend://user@today","ascend://today:1","ascend://today?x","ascend://today#x"] {
            precondition(parse(raw)==nil,raw)
        }
        let route=parse("ascend://practice/practice-sales3")!
        for d in [day,tomorrow] {
            plan.book.entries[exercise.id]?.day=d
            guard case .practice(let row)=route.resolve(atlas:atlas,catalog:a.catalog,journal:plan), row.day==d else {fatalError()}
        }
        for r in [AppRoute.topic(99999),.course("retired"),.practice("manual"),.practice("absent")] {
            guard case .unavailable = r.resolve(atlas:atlas,catalog:a.catalog,journal:plan) else {fatalError()}
        }
        print("PASS routes, fallback, moved practice")
        var widget = ProgressData()
        widget.agenda[day]=[]
        func summary() -> MissionSummary { MissionSummary(widget,atlas,now) }
        precondition(summary().state == .empty && summary().title == "Brak misji na dziś")
        precondition(summary().goalAction == "Otwórz Dzisiaj")
        precondition(summary().destination(goalPanel:true,rectangular:false)=="ascend://today")
        precondition(plan.book.items(tomorrow).contains{$0.series != nil})
        precondition(plan.book.items(tomorrow).contains{$0.exercise})
        widget.agenda[tomorrow]=[]
        precondition(MissionSummary(widget,atlas,LocalDay.date(tomorrow)).state == .empty)
        widget.agenda[day]=["1-0","1-0"]
        precondition(summary().rows.count==1 && summary().state == .active)
        precondition(parse(summary().destination(goalPanel:false,rectangular:true)) == .topic(1))
        precondition(parse(summary().destination(goalPanel:true,rectangular:false)) == .topic(1))
        precondition(parse(summary().destination(goalPanel:false,rectangular:false)) == .today)
        for value in [true,true,false,false,true] {
            precondition(widget.checkFromWidget("1-0",value:value,day:day,atlas:atlas,now:now))
            precondition(widget.xp == (value ? 10:0))
            precondition(summary().state == (value ? .complete:.active))
        }
        precondition(summary().title == "Misje na dziś wykonane")
        precondition(!widget.checkFromWidget("1-0",value:false,day:day,atlas:atlas,now:LocalDay.date(tomorrow)))
        precondition(!widget.checkFromWidget("1-1",value:true,day:day,atlas:atlas,now:now))
        precondition(widget.xp==10)
        widget.agenda[day]=["1-0","1-1"]
        precondition(summary().state == .active && summary().next?.id=="1-1")
        let failed = MissionSummary(widget,atlas,now,error:true)
        precondition(failed.state == .unavailable && failed.destination(goalPanel:true,rectangular:false)=="ascend://today")
        widget.agenda[day]=["1-0","retired"]
        precondition(summary().state == .unavailable)
        let partial=empty.snapshot(day,widget,now)
        precondition(!partial.allDone && partial.summary=="Plan może być niepełny")
        var attempts=0
        var latest=ProgressData()
        latest.agenda[day]=["1-0","2-0"]
        let merged=try Disk.retryRevision {
            var candidate=latest
            precondition(candidate.checkFromWidget("1-0",value:true,day:day,atlas:atlas,now:now))
            attempts+=1
            if attempts==1 {
                latest.mark("2-0",true,atlas,now)
                return nil
            }
            return candidate
        }
        precondition(attempts==2 && merged.xp==20 && merged.done.count==2)
        attempts=0
        do {
            _=try Disk.retryRevision { attempts+=1; return nil }
            fatalError("Conflict was reported as success")
        } catch {precondition(attempts==4)}
        print("PASS shared revision retry, merged XP, exhausted conflict")
        print("PASS widget states, dates, URLs, repeat and stale intents")
        print("PASS legacy, XP, references, corruption")
    }
}
