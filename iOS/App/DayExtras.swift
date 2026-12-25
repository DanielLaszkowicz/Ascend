import SwiftUI

struct DayTools:View {
    @EnvironmentObject var school:Academy
    @EnvironmentObject var player:Player
    @Environment(\.dismiss) var dismiss
    let target:DaySheet
    let s:DaySnapshot
    @State var budget=5
    @State var editor:DayItem?
    @State var backlog=[DayItem]()
    @State var depth=30
    func loadBacklog(){
        let now=LocalDay.key(Date())
        var seen=Set<String>()
        backlog=(1...depth).flatMap{n in
            school.journal.rows(LocalDay.add(-n,now),player.data,.live).filter{t in
                guard !t.done else{return false}
                if let m=t.mission {return seen.insert(m).inserted}
                return true
            }
        }
    }
    var mode:Binding<DayStyle>{
        Binding(get:{school.journal.book.days[s.day]?.mode ?? .standard},set:{v in school.journal.book.days[s.day,default:DayState()].mode=v})
    }
    var body:some View {
        NavigationStack{
            Group {
                switch target {
                case .settings:DaySettings()
                case .review:ReviewForm(s:s)
                case .mode:modeView
                case .time:timeView
                case .focus:focusView
                case .backlog:
                    List{
                        Section("Ostatnie \(depth) dni"){
                            if backlog.isEmpty {Text("Nie ma zaległych zadań.")}
                            ForEach(backlog){t in
                                Button{editor=t}label:{
                                    VStack(alignment:.leading){Text(t.displayName);Text(LocalDay.label(t.day)).font(.caption).foregroundStyle(DS.detail)}
                                }
                            }
                            Button("Pokaż wcześniejsze"){depth+=30;loadBacklog()}
                        }
                    }.navigationTitle("Do przeglądu").onAppear{loadBacklog()}
                }
            }.safeAreaInset(edge:.top){JournalNotice()}.navigationBarTitleDisplayMode(.inline).toolbar{
                if target != .review && target != .settings { ToolbarItem(placement:.cancellationAction){Button("Zamknij"){dismiss()}} }
            }
        }.routedSheet(item:$editor,onDismiss:{if target == .backlog {loadBacklog()}else{dismiss()}}){TaskEditor(item:$0,existing:true)}
    }
    private var modeView:some View {
        Form{
            Section("Tryb dnia"){
                Picker("Tryb",selection:mode){ForEach(DayStyle.allCases,id:\.self){Text($0.rawValue)}}.pickerStyle(.inline).labelsHidden()
                if mode.wrappedValue == .focus {
                    Picker("Obszar",selection:Binding(get:{school.journal.book.days[s.day]?.skill ?? ""},set:{v in school.journal.book.days[s.day,default:DayState()].skill=v})){
                        Text("Według celów").tag("")
                        ForEach(school.catalog.tracks){t in Text(t.category).tag(t.category)}
                    }
                }
                Text(mode.wrappedValue == .light ? "Na pierwszym planie zobaczysz do trzech zadań. Pozostałe zostaną w planie.":mode.wrappedValue == .focus ? "Dobierzemy dłuższą lekcję i ćwiczenie.":"Pełny plan, nauka i krótkie lektury.").font(.subheadline).foregroundStyle(DS.detail)
            }
            Section{
                Picker("Rodzaj dnia",selection:Binding(get:{school.journal.book.days[s.day]?.work},set:{v in school.journal.book.days[s.day,default:DayState()].work=v;school.rescheduleAlerts()})){
                    Text("Według tygodnia").tag(nil as Bool?)
                    Text("Praca").tag(true as Bool?)
                    Text("Wolne").tag(false as Bool?)
                }
                NavigationLink("Godziny i dni pracy"){DaySettings()}
                NavigationLink("Cele i preferencje nauki"){StudyHistory(preferences:true)}
            }
        }.navigationTitle("Dostosuj dzień")
    }
    private var timeView:some View {
        List {
            Picker("Minuty",selection:$budget){ForEach([5,15,30,60],id:\.self){Text("\($0) min").tag($0)}}.pickerStyle(.segmented)
                .onChange(of:budget,initial:true){_,v in if school.journal.book.days[s.day]?.budget != v {school.journal.book.days[s.day,default:DayState()].budget=v}}
            let options=school.suggestions(s,budget:budget)
            ForEach(options){t in
                if t.id.hasPrefix("study-"),let c=school.catalog.courses.first(where:{$0.id==t.course}) {
                    NavigationLink{CourseReader(c:c,resume:true)}label:{option(t)}
                }else{Button{editor=t}label:{option(t)}}
            }
            if options.isEmpty {Text("Na ten czas nie ma zaplanowanych aktywności.")}
        }.navigationTitle("Ile masz teraz czasu?")
    }
    private func option(_ t:DayItem)->some View {
        HStack{
            Plate(name:school.catalog.courses.first{$0.id==t.course}?.art ?? t.art,size:70)
            VStack(alignment:.leading,spacing:6){
                Text(t.displayName).font(.headline).foregroundStyle(DS.text)
                Text("\(t.category) · \(t.minutes) min").font(.subheadline).foregroundStyle(DS.detail)
                if target == .time,budget>=15,t.id.hasPrefix("study-"),let c=school.catalog.courses.first(where:{$0.id==t.course}),school.journal.records[c.id]==nil,t.minutes+c.practice<=budget {
                    Text("Z ćwiczeniem · \(t.minutes+c.practice) min").font(.caption).foregroundStyle(DS.accent)
                }
            }
        }
    }
    private var focusView:some View {
        List {
            if !s.pending.isEmpty {
                Section("Wybierz z planu"){
                    ForEach(s.pending){t in Button{if school.mutate({$0.book.pin(t.id,s.day)}) {dismiss()}}label:{option(t)}}
                }
            }
            Section("Wybierz z kursów"){
                ForEach(school.catalog.courses.filter{!school.journal.complete($0)}){c in
                    Button{if school.mutate({$0.book.pin("study-"+c.id,s.day)}) {dismiss()}}label:{Text(c.title)}
                }
            }
        }.navigationTitle("Wybierz priorytet")
    }
}
struct DaySettings:View {
    @Environment(\.dismiss) private var dismiss
    @State private var draft:String?
    @State private var discard=false
    private func saveName(_ name:String) {
        draft = school.mutate({$0.book.profile=name}) ? nil:name
    }
    @EnvironmentObject var school:Academy
    var body:some View {
        Form{
            Section("Profil"){
                TextField("Imię",text:Binding(get:{draft ?? school.journal.book.profile},set:saveName))
                if let draft { Button("Ponów zapis"){saveName(draft)} }
            }
            Section("Początek pory dnia"){
                hour("Rano",$school.journal.book.schedule.morning)
                hour("W ciągu dnia",$school.journal.book.schedule.day)
                hour("Wieczorem",$school.journal.book.schedule.evening)
                hour("Noc",$school.journal.book.schedule.night)
                let schedule=school.journal.book.schedule
                if !schedule.valid {
                    Text("Ustaw kolejno poranek, dzień, wieczór i noc. Godziny mogą przechodzić przez północ.").foregroundStyle(DS.warning)
                    Button("Przywróć domyślne godziny"){
                        var restored=schedule
                        restored.morning=5;restored.day=12;restored.evening=18;restored.night=23
                        school.journal.book.schedule=restored
                    }
                }
            }
            Section("Zwykłe dni pracy"){WeekChoice(days:$school.journal.book.schedule.work)}
            Section{Toggle("Podpowiedzi na podstawie refleksji",isOn:$school.journal.book.schedule.suggestions)}
        }.navigationTitle("Harmonogram").onDisappear{school.rescheduleAlerts()}
        .interactiveDismissDisabled(draft != nil)
        .toolbar {
            ToolbarItem(placement:.cancellationAction) {
                Button("Zamknij"){if draft != nil {discard=true} else {dismiss()}}
            }
        }
        .alert("Odrzucić zmiany?",isPresented:$discard) {
            Button("Odrzuć zmiany",role:.destructive){dismiss()}
            Button("Wróć do edycji",role:.cancel){}
        }
    }
    func hour(_ label:String,_ value:Binding<Int>)->some View {
        Picker(label,selection:value){ForEach(0..<24,id:\.self){i in Text(LocalDay.time(i*60)).tag(i)}}
    }
}
struct FocusStudy:View {
    @EnvironmentObject var school:Academy
    let s:DaySnapshot
    var body:some View {
        if let c=school.journal.rank(school.catalog,seed:0).first(where:{c in
            c.deep && c.id != s.focus?.course && c.id != s.continuation?.id && (s.state.skill.isEmpty || school.catalog.path(c)?.category==s.state.skill)
        }){
            VStack(alignment:.leading,spacing:12){
                Text("Pogłęb temat").font(DS.section)
                CourseTile(c:c)
                Text("W kursie znajdziesz też ćwiczenie na \(c.practice) min.").font(.footnote).foregroundStyle(DS.detail)
            }
        }
    }
}
struct ReviewForm:View {
    let s:DaySnapshot
    @EnvironmentObject var school:Academy
    @Environment(\.dismiss) var dismiss
    @State var entry=DayReview()
    @State private var discard=false
    @State var task:DayItem?
    @State var saved=false
    var body:some View {
        let records=school.journal.records.values
        let lessons=records.filter{$0.finished.map(LocalDay.key)==s.day}.count
        let practice=records.filter{$0.practiceDate.map(LocalDay.key)==s.day}.count
        Form {
            Section(LocalDay.label(s.day)){
                LabeledContent("Wykonane zadania",value:"\(s.completed.count) / \(s.list.count)")
                LabeledContent("Ukończone kursy",value:String(lessons))
                LabeledContent("Ćwiczenia",value:String(practice))
            }
            Section("Co dzisiaj poszło dobrze?"){TextField("Twój sukces",text:$entry.good,axis:.vertical)}
            Section("Co sprawiło Ci największą trudność?"){TextField("Co się wydarzyło?",text:$entry.hard,axis:.vertical)}
            Section("Co chcesz jutro zrobić inaczej?"){
                TextField("Wniosek",text:$entry.next,axis:.vertical)
                TextField("Powiązany cel",text:$entry.goal)
                CoursePicker(id:$entry.course)
            }
            Button("Zapisz refleksję"){
                entry.edited=Date()
                if school.mutate({$0.book.days[s.day,default:DayState()].review=entry}) {dismiss()}
            }
            Section{
                Toggle("Lokalne podpowiedzi",isOn:$school.journal.book.schedule.suggestions)
                let c=school.journal.book.schedule.suggestions ? school.journal.match(entry,school.catalog):nil
                if let c {NavigationLink(c.title){CourseReader(c:c)}}
                Button("Utwórz zadanie na jutro"){
                    task=DayItem(title:entry.next.isEmpty ? c?.title ?? "":entry.next,day:LocalDay.add(1,LocalDay.key(Date())),category:c.flatMap{school.catalog.path($0)?.category} ?? "Osobiste",minutes:c?.minutes ?? 5,goal:entry.goal,course:c?.id ?? entry.course)
                }
            }
        }.navigationTitle("Jak minął Twój dzień?").onAppear{if !saved {entry=s.state.review;saved=true}}
        .interactiveDismissDisabled(entry != s.state.review)
        .toolbar {
            ToolbarItem(placement:.cancellationAction) {
                Button("Zamknij"){
                    if entry != s.state.review {discard=true} else {dismiss()}
                }
            }
        }
        .alert("Odrzucić refleksję?",isPresented:$discard) {
            Button("Odrzuć zmiany",role:.destructive){dismiss()}
            Button("Wróć do edycji",role:.cancel){}
        }
        .routedSheet(item:$task){TaskEditor(item:$0)}
    }
}
