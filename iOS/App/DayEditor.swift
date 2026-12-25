import SwiftUI
import UserNotifications

extension Academy {
    func rescheduleAlerts(request:Bool=false){
        guard message == nil else { return }
        #if DEBUG && targetEnvironment(simulator)
        if ProcessInfo.processInfo.environment["ASCEND_DAY_PREVIEW"] != nil || ProcessInfo.processInfo.environment["ASCEND_TEST_SESSION"] != nil {return}
        #endif
        let center=UNUserNotificationCenter.current()
        let book=journal.book
        let now=Date()
        let reminders=(book.entries.values.filter{$0.reminder && !$0.skipped && !rowIsDone($0)})
        let recurring=book.routines.values.filter(\.reminder)
        var requests=[UNNotificationRequest]()
        func append(_ item:DayItem){
            guard let m=item.clock else{return}
            var components=LocalDay.calendar.dateComponents([.year,.month,.day],from:LocalDay.date(item.day))
            components.hour=m/60;components.minute=m%60
            guard let fire=LocalDay.calendar.date(from:components),fire>now else{return}
            let content=UNMutableNotificationContent()
            content.title="Ascend";content.body="Czas na zaplanowane zadanie."
            requests.append(UNNotificationRequest(identifier:"day."+item.id,content:content,trigger:UNCalendarNotificationTrigger(dateMatching:components,repeats:false)))
        }
        reminders.forEach(append)
        if !recurring.isEmpty {
            for i in 0..<32 {
                let key=LocalDay.add(i,LocalDay.key(now))
                for r in recurring where book.occurs(r,key){
                    let t=book.occurrence(r,key)
                    if book.entries[t.id]==nil {append(t)}
                }
            }
        }
        Task {
            let previous=await center.pendingNotificationRequests().map(\.identifier).filter{$0.hasPrefix("day.")}
            center.removePendingNotificationRequests(withIdentifiers:previous)
            if request {_ = try? await center.requestAuthorization(options:[.alert,.sound])}
            for r in requests.sorted(by:{($0.trigger?.nextDate ?? .distantFuture)<($1.trigger?.nextDate ?? .distantFuture)}).prefix(60){
                try? await center.add(r)
            }
        }
    }
    private func rowIsDone(_ t:DayItem)->Bool {
        journal.row(t,ProgressData()).done
    }
}
private extension UNNotificationTrigger {
    var nextDate:Date? {(self as? UNCalendarNotificationTrigger)?.nextTriggerDate()}
}

struct TaskEditor:View {
    @EnvironmentObject var school:Academy
    @EnvironmentObject var player:Player
    @Environment(\.dismiss) var dismiss
    @State var t:DayItem
    @State private var range=EditRange.one
    @State private var advanced=false
    @State private var confirmDiscard=false
    let existing:Bool
    let removed:(DayItem)->Void
    let original:DayItem
    init(item:DayItem,existing:Bool=false,removed:@escaping(DayItem)->Void={_ in}){
        _t=State(initialValue:item)
        original=item;self.existing=existing;self.removed=removed
        _advanced=State(initialValue:item.rule != .once)
    }
    var dayBinding:Binding<Date> {
        Binding(get:{LocalDay.date(t.day)},set:{t.day=LocalDay.key($0)})
    }
    var clockBinding:Binding<Date> {
        Binding(get:{LocalDay.calendar.date(bySettingHour:(t.clock ?? 540)/60,minute:(t.clock ?? 540)%60,second:0,of:LocalDay.date(t.day)) ?? Date()},set:{date in
            let cal=LocalDay.calendar
            t.clock=cal.component(.hour,from:date)*60+cal.component(.minute,from:date)
            t.part=school.journal.book.schedule.part((t.clock ?? 0)/60)
        })
    }
    var valid:Bool {
        !t.title.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && (t.rule != .weekdays || !t.weekdays.isEmpty)
    }
    func save(){
        var j=school.journal
        if t.exercise {j.records[t.course,default:Record()].assigned=true}
        if original.priority && !t.priority {j.book.dismiss(t.id,original.day)}
        if t.id.hasPrefix("mission-"),let old=j.book.entries.values.first(where:{$0.mission==t.mission && $0.day==t.day && $0.id != t.id && !$0.skipped}){
            j.book.skip(old)
        }
        if t.courseStep != nil {t.minutes=j.book.entries[t.id]?.minutes ?? t.minutes}
        j.book.put(t,scope:range)
        guard school.commit(j) else { return }
        school.rescheduleAlerts(request:t.reminder)
        dismiss()
    }
    var body:some View {
        NavigationStack {
            Form{
                Section{
                    TextField("Nazwa zadania",text:$t.title,axis:.vertical).font(.headline).accessibilityIdentifier("task-title")
                    if range == .one {
                        DatePicker("Data",selection:dayBinding,displayedComponents:.date)
                        HStack{
                            Button("Dzisiaj"){t.day=LocalDay.key(Date())}
                            Spacer()
                            Button("Jutro"){t.day=LocalDay.add(1,LocalDay.key(Date()))}
                            if existing {Spacer();Button("Później"){t.part = .evening;t.clock=nil;t.reminder=false}}
                        }.buttonStyle(.borderless)
                    }
                    Picker("Pora",selection:$t.part){ForEach(DayPart.allCases,id:\.self){Text($0.rawValue)}}
                    Picker("Kategoria",selection:$t.category){ForEach(DS.categories,id:\.self){Text($0)}}
                }
                if existing || t.exercise {
                    Section {
                        LabeledContent("Źródło",value:t.source)
                        if let n=SkillGraph.shared.byID[t.skillID ?? ""] ?? SkillGraph.shared.nodes.first(where:{$0.leaf && $0.courses.contains(t.course)}) {
                            Button("Pokaż na mapie · "+n.title){dismiss();player.showSkill(n.id)}.accessibilityIdentifier("task-map")
                        }
                        if !t.notes.isEmpty {Text(t.notes).lineSpacing(4)}
                        if let c=school.catalog.courses.first(where:{$0.id==t.course}) {
                            NavigationLink{CourseReader(c:c,resume:true)}label:{Label(c.title,systemImage:"book")}
                        }
                        if let id=t.mission,let topic=Atlas.live.parent(id){
                            Button("Otwórz temat w Ascend"){dismiss();player.show(topic.id)}
                            Text("Zmiana terminu dotyczy planera. Widżet nadal pokazuje kroki programu Ascend.").font(.footnote).foregroundStyle(DS.detail)
                        }
                        if existing {
                            if t.courseStep==nil {Button(t.done ? "Cofnij wykonanie":"Oznacz jako wykonane"){
                                if let m=t.mission {
                                    player.change{$0.mark(m,!original.done,.live,Date())}
                                    guard player.progressAvailable, (player.data.done[m] != nil) != original.done else {return}
                                }
                                else if !school.mutate({$0.toggle(original,now:Date())}) {return}
                                school.rescheduleAlerts();dismiss()
                            }}
                            Button("Ustaw jako priorytet"){if school.mutate({$0.book.pin(t.id,original.day)}) {dismiss()}}
                        }
                    }.disabled(t != original)
                }
                if t.series != nil {
                    Picker("Zakres zmian",selection:$range){ForEach(EditRange.allCases,id:\.self){Text($0.rawValue)}}
                }
                Section {
                    DisclosureGroup("Więcej opcji",isExpanded:$advanced) {
                        if t.courseStep==nil {Stepper("\(t.minutes) min",value:$t.minutes,in:1...480)}
                        Toggle("Priorytet",isOn:$t.priority)
                        Toggle("Ustal godzinę",isOn:Binding(get:{t.clock != nil},set:{v in t.clock=v ? 540:nil;if !v {t.reminder=false}}))
                        if t.clock != nil {
                            DatePicker("Godzina",selection:clockBinding,displayedComponents:.hourAndMinute)
                            if t.mission==nil {Toggle("Przypomnienie",isOn:$t.reminder)}
                        }
                        if t.courseStep==nil && !t.exercise && t.mission==nil && (t.series==nil || range != .one) {
                            Picker("Powtarzaj",selection:$t.rule){
                                ForEach(Frequency.allCases.filter{t.series==nil || $0 != .once},id:\.self){Text($0.rawValue)}
                            }
                            if t.rule == .weekdays {WeekChoice(days:$t.weekdays)}
                            if t.rule == .interval {Stepper("Co \(t.interval) dni",value:$t.interval,in:1...365)}
                            if t.rule == .weekly {Stepper("\(min(7,t.interval)) razy w tygodniu",value:$t.interval,in:1...7)}
                        }
                        TextField("Powiązany cel",text:$t.goal)
                        if t.courseStep==nil && !t.exercise && t.mission==nil {CoursePicker(id:$t.course)}
                        TextField("Notatka",text:$t.notes,axis:.vertical)
                    }
                }
                if existing {
                    Section {
                        Button(t.series==nil && t.mission==nil ? "Usuń z planu":"Pomiń to wystąpienie",role:.destructive){
                            var j=school.journal
                            if original.series==nil && original.mission==nil {
                                j.book.entries[original.id]=nil
                                j.book.dismiss(original.id,original.day)
                            } else {j.book.skip(original)}
                            if t.exercise {j.records[t.course]?.assigned=false}
                            guard school.commit(j) else { return }
                            removed(original);school.rescheduleAlerts();dismiss()
                        }
                        if let series=t.series {
                            Button("Zakończ rutynę po tym dniu"){
                                guard school.mutate({$0.book.routines[series]?.until=LocalDay.add(1,original.original ?? original.day)}) else {return}
                                school.rescheduleAlerts();dismiss()
                            }
                        }
                    }.disabled(t != original)
                }
            }.safeAreaInset(edge:.top){JournalNotice()}.navigationTitle(existing ? "Szczegóły":t.exercise ? "Zaplanuj ćwiczenie":"Nowe zadanie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar{
                ToolbarItem(placement:.cancellationAction){Button("Anuluj"){if t != original {confirmDiscard=true} else {dismiss()}}}
                ToolbarItem(placement:.confirmationAction){Button("Zapisz",action:save).disabled(!valid).accessibilityIdentifier("save-task")}
            }
        }.environment(\.locale,Locale(identifier:"pl_PL"))
        .interactiveDismissDisabled(t != original)
        .alert("Odrzucić zmiany?",isPresented:$confirmDiscard) {
            Button("Odrzuć zmiany",role:.destructive){dismiss()}
            Button("Wróć do edycji",role:.cancel){}
        }
        .safeAreaInset(edge:.bottom){
            if player.pending != nil { Text("Link otworzy się po zamknięciu formularza.").font(.footnote) }
        }
    }
}
struct CoursePicker:View {
    @EnvironmentObject var school:Academy
    @Binding var id:String
    var body:some View {
        Picker("Kurs",selection:$id){
            Text("Brak").tag("")
            ForEach(school.catalog.courses){c in Text(c.title).tag(c.id)}
        }
    }
}
struct WeekChoice:View {
    @Binding var days:Set<Int>
    var body:some View {
        ForEach(0..<7,id:\.self){i in
            Toggle(LocalDay.names[i],isOn:Binding(get:{days.contains(i)},set:{on in
                if on {days.insert(i)}else{days.remove(i)}
            }))
        }
    }
}
